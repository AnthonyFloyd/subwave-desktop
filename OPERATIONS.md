# Building and maintaining the fork

The deliverable is a desktop application. Hosts run their own audio stack.
No station service needs to be deployed to build or test it.

## Toolchain

Use Zig **0.16.0**, Node **24.21.0** and Native SDK CLI **0.11.1**.
[CI setup](.github/actions/setup-native/action.yml) pins all three and
[mise.toml](mise.toml) selects Node. See the [build instructions](README.md#build--run)
for platform dependencies. On Windows use Git Bash for the shell scripts
with LF line endings for the scripts and patch.

Run these from the project root in an environment dedicated to this SDK.
Installation and patching change the global npm package for the active Node.

```bash
zig version
node --version
npm install -g @native-sdk/cli@0.11.1
npm root -g
bash scripts/apply-sdk-patches.sh
native test
native check
native build -Dcpu=baseline -Dtrace=off
```

Ensure `native` resolves to the same installation. Reapply the
[patch](patches/native-sdk-local.patch) after a reinstall. If a hunk fails,
check `patch_sdk_version` in [the installer](scripts/apply-sdk-patches.sh)
and start with a clean pinned SDK. Never force a partial patch.
[SDK notes](docs/sdk-notes.md) explain the affected hosts.

## Run and troubleshoot

- Launch `zig-out/bin/subwave-desktop` (`.exe` on Windows) or use
  `native dev` for development. Use an isolated profile for experiments.
  `SUBWAVE_STATION_URL` can replace the saved station on the next write.
  `NATIVE_SDK_LOG_DIR` overrides the diagnostic location.
- For a blank window check the SDK patch, artwork resources and the
  [Windows smoke test](TESTING.md). Keep `-Dtrace=off` on builds to avoid
  large SDK logs and startup stalls.
- If a station connects without sound, try MP3 and check the OS output
  device. Linux optional formats depend on installed GStreamer plugins.
  See [playback recovery](RELIABILITY.md).
- [app.zon](app.zon) defaults to `close_policy = "quit"` for Linux.
  Windows and macOS jobs run `bash scripts/set-close-policy.sh hide` in
  a disposable checkout to enable main-window close to tray. This edits the
  manifest. Leave the committed default intact. Toolbar × always quits.

## Packaging and release targets

**Check the destination before publishing.** In the maintainer's checkout
`fork` points to [AnthonyFloyd/subwave-desktop](https://github.com/AnthonyFloyd/subwave-desktop).
Check `git remote -v` and `git branch -vv` in each clone.
[release-target.sh](scripts/release-target.sh) pins the GitHub CLI to
`github.com/AnthonyFloyd/subwave-desktop` and finds the matching HTTPS
or SSH remote by URL. The tools stop if no remote matches. The remote can
be named `fork`, `origin` or anything else. Use a fresh clone of the fork
if local `main` tracks a different repository.

Run `bash scripts/make-release.sh` from a clean `main` with GitHub CLI
authenticated. The [preflight](scripts/make-release.sh) compares HEAD with
the live fork branch, checks for an existing tag or release and looks for
successful push CI on that commit. Only `--publish` creates the release.
It targets the verified SHA. Each workflow uploads to its triggering
repository using the workflow token.

1. Check the intended fork commit, green [CI](.github/workflows/ci.yml),
   version in `app.zon` and [update.zig](src/update.zig), and corresponding
   `vX.Y.Z` tag. Run `bash scripts/check-release-flags.sh`. Keep the GitHub
   [distribution channel](src/distribution.zig) and baseline CPU flags.
2. Review the [Windows](.github/workflows/release-windows.yml),
   [macOS](.github/workflows/release-macos.yml) and
   [Linux](.github/workflows/release-linux.yml) workflows before publishing
   a GitHub release. Publishing triggers builds and uploads. Check runner
   permissions, package metadata and signing. macOS currently uses ad hoc signing.
3. For a Windows package rehearsal use
   `native package --target windows --binary zig-out/bin/subwave-desktop.exe`
   after the release build. Keep the entire
   `zig-out/package/subwave-desktop-windows` directory together. Verify the
   packaged executable, icon and assets before distributing. Keep automation
   builds separate.

### macOS signing

The optional [signing wizard](scripts/setup-macos-signing.sh) checks fork
admin access before creating files. Running it interactively provisions
five Actions secrets and keeps key material under `SUBWAVE_SIGNING_DIR`
or `~/.local/share/subwave-signing`. Protect the directory and back it up
securely. The current macOS workflow has no Developer ID integration or
dry-run input. The wizard does not dispatch it.

For a safe rehearsal use `bash scripts/test-release-targets.sh`. It uses
fake credentials, remotes and GitHub commands.

## Rollback

Quit the app, protect a copy of [settings](DATA.md) and retain the last
working package. Restore the complete previous package. If needed, restore
its matching settings with the player closed. Reopen and check station,
audio and private access. Re-enter missing credentials through the UI.
Changing the client version cannot undo a station-side block or skip.
