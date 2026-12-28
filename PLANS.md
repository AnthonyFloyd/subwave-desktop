# Planning the desktop player

## Active work

See [active execution plans](docs/exec-plans/active/). The
[feature parity backlog](docs/feature-parity.md) tracks listener features
from upstream 0.13 onward. An unchecked item is a candidate for review.

- [2026-12-27 · P7–P9 media, layout, Focus](docs/exec-plans/active/2026-12-27-p7-p8-p9.md)
  covers Windows media controls, listener settings and still Focus mode.
- [2026-12-28 · Minimize to the taskbar](docs/exec-plans/active/2026-12-28-minimize-to-taskbar.md)
  adds a Minimize control on the full and mini players.

## Suggested priorities

1. Exercise playback recovery, private station switching and request
   feedback against the [requirements](docs/product-specs/requirements.md).
2. Verify the [Arch packaging step](docs/exec-plans/tech-debt-tracker.md)
   against the first published fork tarball.
3. Evaluate compact controls, keyboard navigation and visual changes
   against the [design principles](DESIGN.md). Keep station management out
   of the player.

## Working on a multi-step feature

- Create a dated Markdown plan in the active directory. Record the
  listener's goal, scope, relevant source files, steps and verification.
  Link any [design notes](docs/design-docs/) and backlog IDs.
- Update the plan as work proceeds. Record decisions, unfinished host
  checks and any [deferred fixes](docs/exec-plans/tech-debt-tracker.md).
- Move the finished plan to [completed](docs/exec-plans/completed/) and
  update links here. Keep user-facing changes in [product specs](docs/product-specs/).

## Completed work

- [2026-12-27 · Fork release targets](docs/exec-plans/completed/2026-12-27-fork-targets.md)
  covers maintainer scripts, workflow uploads, packaging and the player project link.
- [2026-12-27 · Agent scaffolding](docs/exec-plans/completed/2026-12-27-agent-scaffolding.md)
  links product decisions to source, tests and maintenance procedures.

The [original desktop plan](docs/2026-07-12-native-desktop-player-plan.md)
and earlier [plans](docs/superpowers/plans/) and [specifications](docs/superpowers/specs/)
record historical decisions. Check current code before reusing them.
