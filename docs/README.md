# Desktop player documentation

Start with the [project README](../README.md) and [agent instructions](../AGENTS.md).
For a first listening session see [Tune in](product-specs/new-user-onboarding.md).

| Question | Guides |
| --- | --- |
| What belongs in this fork? | [Requirements](product-specs/requirements.md) · [Focus and media](product-specs/focus-and-media.md) · [Design principles](../DESIGN.md) · [Feature parity](feature-parity.md) |
| Where does a change belong? | [Architecture](../ARCHITECTURE.md) · [Native UI](../FRONTEND.md) · [Listener timing](design-docs/listener-time.md) |
| What survives a restart? | [Player data](../DATA.md) · [Storage snapshot](generated/db-schema.md) · [Security](../SECURITY.md) |
| How do I reproduce a bug or ship a build? | [Reliability](../RELIABILITY.md) · [Testing](../TESTING.md) · [Operations](../OPERATIONS.md) |
| What is in progress? | [Plans](../PLANS.md) · [Active](exec-plans/active/) · [Completed](exec-plans/completed/) · [Technical debt](exec-plans/tech-debt-tracker.md) |

## Where to put new work

Use [product specs](product-specs/) for listener requirements,
[design docs](design-docs/) for technical decisions and [execution plans](exec-plans/)
for implementation steps and results. Record the source and date for
[external references](references/). Refresh [snapshots](generated/README.md)
when their owning code changes.

## SDK and project history

- [SDK integration notes](sdk-notes.md) and [station access](station-access-sdk-0.10.1.md)
  explain the patch and credential decisions.
- [Audio devices](sdk-audio-device-request.md) and [trace logging](sdk-trace-log-request.md)
  describe requests made of the runtime. Check the installed version for support.
- [Dependency audit](dependency-audit-2026-10-07.md) records the October review.
- [Original player plan](2026-07-12-native-desktop-player-plan.md),
  [earlier plans](superpowers/plans/) and [specs](superpowers/specs/)
  preserve the implementation history. [CLAUDE.md](../CLAUDE.md) contains
  additional SDK and host-specific development notes.
