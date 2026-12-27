# Agent scaffolding for the player fork

Give a maintainer a route from a listener requirement to the owning source,
the appropriate tests and a safe way to run the desktop app.

- [x] Inventory the template, copy the new files and preserve the existing README.
- [x] Trace startup, listener state, persistence, SDK patches and packaging.
- [x] Populate the guides, merge the repository entry points and record gaps.
- [x] Verify links, template coverage, examples and repository checks.

## Outcome

All 22 template files are accounted for. The existing README now links to
the guides and the template ignore rules are merged into the repository's
active .gitignore. The storage snapshot describes the actual JSON and vault
contracts. The review left the application, workflows and release scripts
unchanged. See the [debt tracker](../tech-debt-tracker.md) for follow-up.

## Verification

- Checked local links and anchors, template coverage, placeholders, ignore
  patterns, tool versions and all 16 root settings fields. Git whitespace
  checks passed.
- Ran the release flag check and tested the Windows close policy in a
  disposable source tree. With the patched SDK on Windows, `native test`
  passed 262 tests and skipped one Linux-only diagnostic test. `native check`
  validated all nine markup files with the two existing TD-04 warnings.
- No live station actions, signing, release or other host tests were needed
  for this documentation change.
