# Design principles

A listener should be able to pick a station, hear it and leave the player
running in the background. Returning to either window should answer
“what am I hearing?” and make the next action clear.

## Product decisions

- **Playback comes first.** Directory, update, artwork, lyric and Discord
  failures should leave a healthy stream alone. Keep recovery visible and
  respect an explicit tune-out.
- **One listening session.** The compact player and main window share
  station, audio, volume and track state. Keep Close and Expand icon-only
  with useful labels. Close exits from either toolbar. Minimize sends the
  visible window to the taskbar. Expand restores the main player without
  interrupting audio.
- **Listen without managing a station.** Keep station administration,
  hosting and broadcasting in station tools. The existing **Never play
  again** workflow requires separate pairing and explicit confirmation of
  a station-wide change. Ordinary listeners never need an operator token.
- **Review upstream selectively.** Track useful listener improvements in
  [feature parity](docs/feature-parity.md). Upstream releases inform the
  backlog. This fork controls its implementation and release channel.

## Engineering choices

| Choice | Benefit and cost |
| --- | --- |
| Use [listener time](docs/design-docs/listener-time.md) for the track | Controls target the song in the audio buffer. Metadata can trail the station's live edge. |
| Share one model with bounded storage | Both windows stay in sync. Large responses need explicit limits, UTF-8 safe truncation and lifetime tests. |
| Use native markup and SDK effects | One interaction model spans three hosts. Windows repaint and Linux fractional scaling still depend on a [local patch](docs/sdk-notes.md). |
| Slow background polling | Reduces idle requests while keeping tuned listeners reasonably current. Test the return to foreground. |
| Check fork releases and open a fixed page | The listener chooses when to install. Automatic download and installation would need a separate decision. |

## Evaluating a change

Check a fresh profile, a private station, a buffered track transition and
a switch between windows. Verify that keyboard actions still reach the
intended target and that a network failure leaves a way back to listening.
Use the [requirements](docs/product-specs/requirements.md) for concrete
checks. Open design questions include when repeated retries should stop
and how much information fits in a compact error state.
