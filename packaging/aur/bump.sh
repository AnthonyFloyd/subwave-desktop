#!/usr/bin/env bash
# Generate PKGBUILD and .SRCINFO from a published fork release. Keep the
# previous output intact if the release or its assets aren't available.
#
# Use makepkg locally on Arch or inside a disposable Arch container.
# makepkg -g downloads the sources and emits the checksum array.
#
# Usage: packaging/aur/bump.sh <MAJOR.MINOR.PATCH>
set -euo pipefail

version="${1:-}"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "usage: $0 <MAJOR.MINOR.PATCH>" >&2
    exit 2
fi
native=0
if command -v makepkg >/dev/null 2>&1; then
    native=1
elif ! command -v docker >/dev/null 2>&1; then
    echo "error: need either makepkg (Arch) or docker" >&2
    exit 1
fi

dir="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
sed "s/@VERSION@/$version/" "$dir/PKGBUILD.in" >"$work/PKGBUILD"
cp "$dir"/*.desktop "$work/"

if [ "$native" -eq 1 ]; then
    (cd "$work" && makepkg -g >>PKGBUILD && makepkg --printsrcinfo >.SRCINFO)
else
    touch "$work/.SRCINFO"
    docker run --rm -v "$work:/pkg" archlinux:latest bash -euo pipefail -c '
        useradd -m builder
        install -d -o builder /home/builder/pkg
        cp /pkg/PKGBUILD /pkg/*.desktop /home/builder/pkg/
        chown -R builder /home/builder/pkg
        cd /home/builder/pkg
        su builder -c "makepkg -g >>PKGBUILD && makepkg --printsrcinfo > .SRCINFO"
        cat PKGBUILD >/pkg/PKGBUILD
        cat .SRCINFO >/pkg/.SRCINFO
    '
fi
if [[ "$(grep -Ec '^[[:space:]]*sha256sums = [0-9a-f]{64}$' "$work/.SRCINFO")" != 3 ]]; then
    echo "error: expected SHA-256 checksums for the fork tarball, license and desktop entry" >&2
    exit 1
fi
cp "$work/PKGBUILD" "$work/.SRCINFO" "$dir/"
grep -E '^[[:space:]]*(pkgver|pkgrel|sha256sums) =' "$dir/.SRCINFO"
