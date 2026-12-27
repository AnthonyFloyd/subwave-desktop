# Technical debt

Open items from the 2026-12-27 review. Update the evidence when behavior
changes and link the resolving plan or commit when closing an item. Keep
feature proposals in [feature parity](../feature-parity.md).

| ID | Impact and evidence | Completion check |
| --- | --- | --- |
| TD-02 | **First Arch release.** The [recipe](../../packaging/aur/PKGBUILD.in) and [nFPM](../../packaging/nfpm/nfpm.yaml) now target the fork. No published fork tarball was available for checksum verification. | After the first Linux release, run [bump.sh](../../packaging/aur/bump.sh) with its version. Verify the generated sources and checksums, then build and install in an isolated Arch environment. |
| TD-03 | **Credential exposure.** [Station access](../../src/station_access.zig) disables the Linux vault. [SDK history](../station-access-sdk-0.10.1.md) records the libsecret failure. Linux and vault failures can leave listener passwords in plain text. | Verify SDK support in a disposable Linux profile with working, locked and missing keyrings. Test migration and preservation on failed writes. Keep operator tokens out of JSON. |
| TD-04 | **Validation noise.** `native check` flags `copied` and `copied_row` in [model.zig](../../src/model.zig). Derived live and history feedback reads both fields. | Test live and history copy feedback and timeout. Confirm indirect use, document intentional unbound fields and rerun the checker. |
| TD-05 | **Request feedback.** [Request handlers](../../src/model.zig) can give a generic refusal or leave a pending status after a polling transport error. See backlog P4. | Exercise immediate refusal, delayed success, empty failure and interrupted polling with fake effects. Show a useful outcome without duplicate submissions. |

## Resolved

- TD-01 · 2026-12-27 · [Fork release and signing targets](completed/2026-12-27-fork-targets.md)
  use a shared destination and offline regression tests.
