# Working on SUB/WAVE Desktop

This fork is a player for listeners. Keep playback, discovery, lyrics, requests
and the two player windows usable without operator access. Station management,
hosting and broadcasting stay outside the app. Preserve the existing, explicitly
confirmed **Never play again** exception. It affects the entire station.

## Start here

1. Read the [README](README.md), [architecture](ARCHITECTURE.md),
   [security guide](SECURITY.md) and [product requirements](docs/product-specs/requirements.md).
2. Check `git status -sb`, `git branch -vv` and `git remote -v`. In the
   maintainer's checkout `fork` points to [AnthonyFloyd/subwave-desktop](https://github.com/AnthonyFloyd/subwave-desktop).
   `origin` and local `main` may still follow the retired upstream code.
   Check the intended base and preserve unrelated edits.
3. Find the owning module and its tests. The [feature backlog](docs/feature-parity.md)
   tracks upstream releases for comparison. Only the fork supplies updates.
   If requirements conflict, clarify the choice that affects the user.

## Making changes

- Keep changes within the requested scope. Follow [design](DESIGN.md) and [UI conventions](FRONTEND.md).
  A view emits a `Msg`. `model.update` owns state changes and SDK effects.
  Copy response strings before their parser or arena goes away.
- Read [data](DATA.md) for settings, credentials and migrations. Never put
  real secrets or profile data in fixtures, logs or commits. Use fake effects
  or an isolated station for pairing, requests, blocks and skips.
- For multi-step features, follow [PLANS.md](PLANS.md). Keep user requirements
  under [product specs](docs/product-specs/) and log deferred fixes in the
  [debt tracker](docs/exec-plans/tech-debt-tracker.md). See the
  [documentation map](docs/README.md) for designs, references and snapshots.
- Review [reliability](RELIABILITY.md) for audio, polling or timing work.
  Check that switching stations discards stale results and that stopped
  playback stays stopped.

## Verify and hand off

Use the patched Native SDK described in [operations](OPERATIONS.md).
Run `native test` then `native check` for code or view changes so the
checker sees the compiled model contract. Fix new failures before handoff.
For release builds use
`native build -Dcpu=baseline -Dtrace=off`. See [testing](TESTING.md) for
host checks, isolation and documentation checks. Report what ran, what
remains unverified and any platform-specific limitations.

## Browser access

Prefer the embedded browser. Explain why before switching to desktop
browser control through the computer-use skill. If Home Assistant asks for
sign-in, leave it in the embedded browser and request takeover there.
Resume in the same tab after sign-in.
