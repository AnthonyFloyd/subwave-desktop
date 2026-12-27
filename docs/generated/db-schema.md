# Local storage snapshot

Reviewed 2026-12-27 against the fork's 0.12.0 sources. The template uses
this filename for persistence documentation. The player uses JSON and OS
credentials. This is a manually maintained description of the wire format.

## settings.json

Every input field in [Settings](../../src/json.zig) is optional. The
[model](../../src/model.zig) writes a replacement object of at most 32 KiB.

| Field | Shape and behavior |
| --- | --- |
| `volume` | Number clamped to 0–1. Starts at 0.8 and writes two decimals. |
| `themeOverride` | String for the local theme choice. |
| `station`, `stationName` | Normalized station base URL and its display name, both strings. |
| `discordEnabled`, `discordClientId` | Opt-in boolean and validated public application ID string. Empty ID selects the build default if available. |
| `notifyTrack`, `globalShortcuts` | Booleans for track notifications and system shortcuts. |
| `hideTitleBars`, `alwaysOnTop` | Windows window preferences. Written only when true. |
| `showLyrics`, `lyricsOffsetMs` | Boolean defaulting to true and numeric timing adjustment. Accepts fractional input and saves whole milliseconds within ±30,000. |
| `recents` | Up to eight objects with `name` and `url` strings, most recent first. |
| `stationSettings` | Map from base URL to an object with `streamFormat` and optionally `stationPassword`. Up to nine stations including the current one. [Format IDs](../../src/stream_format.zig) identify mounts. |
| `streamFormat`, `stationPassword` at the root | Legacy single-station strings imported on read. Per-station values take precedence. New snapshots omit these root keys. |

## Credentials

- [Station memory](../../src/station_access.zig) limits normalized bases
  to 224 bytes. `station-passwords-v1` holds a snapshot of at most 2,304
  bytes keyed by station digest. Encoding a password as base64 provides
  no secrecy by itself. Linux and sessions with blocked vault access can
  store plaintext listener passwords in `stationSettings`.
- [Operator access](../../src/operator.zig) uses an independent
  `operator-v1-` key derived from the station base. The token stays in the
  vault or in memory. It has no JSON representation.

See [refresh instructions](README.md) and [security](../../SECURITY.md).
