#!/usr/bin/env bash
# Offline integration test. All Git, GitHub, certificate and download commands
# in the two maintainer scripts are fixtures. Never use a real signing profile.
set -euo pipefail
cd "$(dirname "$0")/.."
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
export PATH="$work/bin:$PATH" LOG="$work/log" SUBWAVE_SIGNING_DIR="$work/keys"
export GH_HOST=wrong.invalid GH_REPO=other/player
unset GH_TOKEN GITHUB_TOKEN
mkdir -p "$work/bin" "$work/scripts" "$work/src"
cp scripts/{make-release,setup-macos-signing,release-target}.sh "$work/scripts/"
cp src/update.zig "$work/src/"
cp app.zon "$work/"
mkdir "$work/aur"
cp packaging/aur/{bump.sh,PKGBUILD.in,*.desktop} "$work/aur/"
grep -Fq 'release_repo = "AnthonyFloyd/subwave-desktop"' src/links.zig
grep -Fq 'homepage: https://github.com/AnthonyFloyd/subwave-desktop' packaging/nfpm/nfpm.yaml
for file in .github/workflows/release-*.yml; do
    grep -Fq 'GH_REPO: ${{ github.repository }}' "$file"
done
(
    source packaging/aur/PKGBUILD.in
    [[ "$url" == https://github.com/AnthonyFloyd/subwave-desktop ]]
    [[ "${source[0]}" == *"::$url/releases/download/v$pkgver/"* ]]
    [[ "${source[1]}" == *"::https://raw.githubusercontent.com/AnthonyFloyd/subwave-desktop/v$pkgver/LICENSE" ]]
)

cd "$work"
cat >bin/git <<'EOF'
#!/usr/bin/env bash
case "$*" in
    remote) printf 'origin\nmirror\n' ;;
    'remote get-url origin') echo 'https://github.com/other/player.git' ;;
    'remote get-url mirror') echo "${REMOTE:-git@github.com:AnthonyFloyd/subwave-desktop.git}" ;;
    'rev-parse --abbrev-ref HEAD') echo main ;;
    'rev-parse HEAD') echo abc1234 ;;
    diff*) ;;
    'ls-remote --refs mirror refs/heads/main refs/tags/'*)
        printf '%s\trefs/heads/main\n' "${TIP:-abc1234}"
        if [[ -n "${TAG_EXISTS:-}" ]]; then printf 'def5678\t%s\n' "$5"; fi ;;
    *) echo "Unexpected git $*" >&2; exit 1 ;;
esac
EOF
cat >bin/gh <<'EOF'
#!/usr/bin/env bash
[[ "$GH_HOST" == github.com && "$GH_REPO" == AnthonyFloyd/subwave-desktop ]] || exit 1
echo "$*" >>"$LOG"
case "$*" in
    'auth status'*) ;;
    'api repos/AnthonyFloyd/subwave-desktop --jq .permissions.admin') echo "${ADMIN:-true}" ;;
    'run list --workflow ci.yml --branch main --event push --commit abc1234 '*) echo "completed ${RESULT:-success} url" ;;
    'run list --workflow release-'*'--event release --commit abc1234 '*) echo completed:success ;;
    'release view '*'.assets | length') echo 7 ;;
    'release view '*'--json '*) ;;
    'release view '*) exit 1 ;;
    'release create '*' --target abc1234') ;;
    'secret set '*' --repo AnthonyFloyd/subwave-desktop') cat >/dev/null ;;
    *) echo "Unexpected gh $*" >&2; exit 1 ;;
esac
EOF
cat >bin/openssl <<'EOF'
#!/usr/bin/env bash
if [[ "$*" == *-subject ]]; then echo 'Developer ID Application'; fi
EOF
printf '#!/usr/bin/env bash\nexit 0\n' >bin/curl
printf '#!/usr/bin/env bash\n[[ "$1" == 20 ]]\n' >bin/sleep
cat >bin/makepkg <<'EOF'
#!/usr/bin/env bash
set -eu
source ./PKGBUILD
if [[ "$1" == -g ]]; then
    [[ "$pkgver" == 1.2.3 ]] || exit 1
    printf 'sha256sums=(%064d %064d %064d)\n' 1 2 3
else
    [[ "$1" == --printsrcinfo ]]
    printf 'source = %s\n' "${source[@]}"
    printf 'sha256sums = %s\n' "${sha256sums[@]}"
fi
EOF
chmod +x bin/*
for tool in git gh openssl curl sleep makepkg; do
    [[ "$(command -v "$tool")" == "$work/bin/$tool" ]] || exit 1
done

reject() {
    if "$@" >output 2>&1; then echo "Unexpected success: $*" >&2; exit 1; fi
}
reject env REMOTE=https://github.com/other/player bash scripts/make-release.sh --publish
reject env REMOTE=https://github.com/other/player bash scripts/setup-macos-signing.sh
[[ ! -e "$LOG" ]]
reject env TIP=def5678 bash scripts/make-release.sh --publish
reject env TAG_EXISTS=1 bash scripts/make-release.sh --publish
reject env RESULT=failure bash scripts/make-release.sh --publish
reject env ADMIN=false bash scripts/setup-macos-signing.sh
[[ ! -e "$SUBWAVE_SIGNING_DIR" ]]
REMOTE=https://github.com/AnthonyFloyd/subwave-desktop.git bash scripts/make-release.sh >output
if grep -Eq '^(release create|secret set)' "$LOG"; then exit 1; fi
bash scripts/make-release.sh --publish >output
[[ "$(grep -c '^release create .* --target abc1234$' "$LOG")" == 1 ]]

mkdir keys
touch keys/developer-id.{key.pem,csr,cert.pem,p12} keys/notary-api-key.p8
printf 'P12_PASSWORD=test\nAPPLE_API_ISSUER_ID=00000000-0000-0000-0000-000000000000\nAPPLE_API_KEY_ID=TEST000000\n' >keys/values.env
bash scripts/setup-macos-signing.sh </dev/null >output
[[ "$(grep -c '^secret set ' "$LOG")" == 5 ]]
if grep -q '^workflow run' "$LOG"; then exit 1; fi
bash aur/bump.sh 1.2.3 >output
grep -Fq 'AnthonyFloyd/subwave-desktop/releases/download/v1.2.3/' aur/.SRCINFO
grep -Fq 'AnthonyFloyd/subwave-desktop/v1.2.3/LICENSE' aur/.SRCINFO
reject bash aur/bump.sh 1.2.4
grep -Fxq 'pkgver=1.2.3' aur/PKGBUILD
echo "ok: fork release, signing and package targets"
