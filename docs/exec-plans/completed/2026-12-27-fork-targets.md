# Fork release and signing targets

- [x] Audit repository URLs, implicit GitHub CLI targets, packaging and in-app links.
- [x] Pin maintainer tools to the fork and scope workflow uploads.
- [x] Align the player project link and package metadata with the fork.
- [x] Exercise mock release and signing paths and run the player checks.

## Results

[Offline tests](../../../scripts/test-release-targets.sh) verified the
selected repository, release commit, five mock secret writes and Arch
metadata generation. Both GitHub and store configurations passed 262
Windows tests each, with one Linux-only skip each. Markup checks passed
with the two existing [TD-04 warnings](../tech-debt-tracker.md).

Upstream comparisons, historical designs, station service endpoints and
license attribution remain intentional. The fork had no releases or CI
runs at review time. Live release, signing and first-tarball checks remain
outside this rehearsal. No credentials or remote settings were changed.
