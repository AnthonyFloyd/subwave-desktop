# Verifying changes

Start in the project root with the [patched SDK](OPERATIONS.md).

```bash
native test
native check
bash scripts/check-release-flags.sh
bash scripts/test-release-targets.sh
```

Running tests first emits the model contract for the markup checker.
Investigate new warnings. Existing warnings are tracked [here](docs/exec-plans/tech-debt-tracker.md).
For SDK patch changes also run `bash scripts/test-sdk-patches.sh` against
the pinned npm installation. It exercises disposable copies.

The offline target tests simulate Git, GitHub, signing tools and a private
profile. They cover unrelated remotes, existing tags, branch drift,
failed CI, admin access and the destinations of releases and secrets.
Use them instead of running the real signing wizard for a test.

## Choose the smallest useful regression

| Change | Where and what to test |
| --- | --- |
| Protocol, URLs, storage | Place Zig `test` blocks next to the parser or helper. Include malformed, missing, unknown, oversized and UTF-8 input. Round-trip old and new settings with synthetic credentials. |
| Playback, polling, private access | Use fake effects in [model.zig](src/model.zig). Dispatch messages, inspect queued keys and requests, then deliver success, failure, cancellation and out-of-order replies. Test pause, tune-out and retune mid-retry. |
| Timing | Exercise both feed arrival orders, a buffered transition, lyric offsets and a station change before promotion. See [listener time](docs/design-docs/listener-time.md). |
| Operator actions | Use fake replies only. Verify cancellation, denied scope, token isolation, changed track and refused block. Assert a failed block cannot trigger a skip. |
| UI | Check [tests.zig](src/tests.zig), both windows and the [layout checklist](FRONTEND.md). Make sure icon-only buttons retain labels. |
| Documentation | Run `git diff --check` and include new files in a separate link and placeholder scan. Compare commands with CI and field names with the source. |

## Windows smoke test

Use a disposable OS account and a separate build tree. A fresh checkout
alone shares the normal profile and credential vault. The loopback override
can persist and does not prevent directory or release checks. In Git Bash,
follow the [CI smoke job](.github/workflows/ci.yml).

```bash
native build -Dautomation=true -Dcpu=baseline -Dtrace=off
SUBWAVE_STATION_URL=http://127.0.0.1:9 ./zig-out/bin/subwave-desktop.exe &
native automate wait
native automate assert --timeout-ms 30000 'gpu_nonblank=true'
native automate assert --timeout-ms 30000 'gpu_frame=[1-9]'
native automate screenshot main-canvas
```

Quit the test player via the toolbar ×. Keep the automation binary out of
packages. This checks responsiveness and frame presentation. Verify audio,
font fallback, real GPU rendering and interaction separately on the host.

## Manual checks before shipping

- Use a controlled test station for onboarding, private access, loss of
  network and recovery. Never submit real requests, pair, block or skip
  as a side effect of a smoke test.
- Check keyboard focus, sleep cancellation, mini → full, pinning on Windows,
  the system close behavior for that build and toolbar exit from each window.
  Verify exit stops audio and removes the process.
- Reopen to check saved preferences. Compare available formats with
  [stream_format.zig](src/stream_format.zig) on each target.
- CI covers Windows, Linux and both macOS architectures on main pushes and
  pull requests. Cross-compilation cannot exercise another OS's decoder,
  host window or vault. Record which checks actually ran.
