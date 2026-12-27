# Technical debt

Open items from the 2026-12-27 review. Update the evidence when behavior
changes and link the resolving plan or commit when closing an item. Keep
feature proposals in [feature parity](../feature-parity.md).

| ID | Impact and evidence | Completion check |
| --- | --- | --- |
| TD-01 | **Release risk.** [Release helper](../../scripts/make-release.sh) compares with `origin/main`. [Signing setup](../../scripts/setup-macos-signing.sh) sets `GH_REPO` to upstream and handles secrets. | Select the fork explicitly for Git and GitHub operations. Test mismatched remotes and repository selection with mocked commands before any release or secret write. |
| TD-02 | **Packaging risk.** [PKGBUILD](../../packaging/aur/PKGBUILD) and [.SRCINFO](../../packaging/aur/.SRCINFO) reference upstream artifacts. [nFPM](../../packaging/nfpm/nfpm.yaml) advertises the upstream homepage. | Verify fork artifact URLs, license source, checksums and package metadata against an actual published fork version before distribution. |
| TD-03 | **Credential exposure.** [Station access](../../src/station_access.zig) disables the Linux vault. [SDK history](../station-access-sdk-0.10.1.md) records the libsecret failure. Linux and vault failures can leave listener passwords in plain text. | Verify SDK support in a disposable Linux profile with working, locked and missing keyrings. Test migration and preservation on failed writes. Keep operator tokens out of JSON. |
| TD-04 | **Validation noise.** `native check` flags `copied` and `copied_row` in [model.zig](../../src/model.zig). Derived live and history feedback reads both fields. | Test live and history copy feedback and timeout. Confirm indirect use, document intentional unbound fields and rerun the checker. |
| TD-05 | **Request feedback.** [Request handlers](../../src/model.zig) can give a generic refusal or leave a pending status after a polling transport error. See backlog P4. | Exercise immediate refusal, delayed success, empty failure and interrupted polling with fake effects. Show a useful outcome without duplicate submissions. |
