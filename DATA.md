# Player data

The player keeps a small local profile. Stations own their schedules,
broadcast history, requests and blocklists. There is no database service.
The [storage snapshot](docs/generated/db-schema.md) lists fields and bounds.

| Store | Owner and lifetime |
| --- | --- |
| `settings.json` | [settings.zig](src/settings.zig) resolves the SDK config directory for `subwave-player`. On Windows this is `%APPDATA%\subwave-player\settings.json`. Survives upgrades. Treat the file as sensitive. |
| OS credentials | [station_access.zig](src/station_access.zig) and [operator.zig](src/operator.zig) use separate keys. See the [credential rules](SECURITY.md) before changing fallback or removal. |
| Artwork | The SDK cache directory for `subwave-player` is disposable. Losing a cover costs another fetch. |
| Live state | [Model](src/model.zig) owns bounded buffers for the current station, session, audible track, lyrics and UI. Discard stale results on retune. |
| Diagnostics | [diag.zig](src/diag.zig) writes local rotating logs. See [reliability](RELIABILITY.md) for limits and redaction. |

## Read and write path

Startup reads the file synchronously. Missing, oversized or invalid input
leaves defaults in place. A station override can become the next saved
station. Normalize station URLs before looking up format or credentials.
Keep the scheme and path significant.

In [model.zig](src/model.zig), follow `applySettingsJson`, `scheduleSave`,
`saveSettings`, `settingsSnapshot` and the `.saved` result. Debounced changes
wait 800 ms. A pending credential operation delays the snapshot. Concurrent
saves set a dirty flag so the latest state can follow the in-flight write.
An immediate exit can lose a pending change. Keep the filesystem permission
in [app.zon](app.zon) and [main.zig](src/main.zig) aligned with the SDK.

## Changing the format

1. Add optional fields to [json.Settings](src/json.zig) and choose safe
   defaults in the model. Copy parsed values before `parsed.deinit()`.
2. Update the reader and writer together. Unknown fields are accepted on
   read and lost on rewrite. Keep old input fixtures and verify migration
   with and without a working vault.
3. Test a full station list, escaped strings, malformed data and a failed
   write. Update the [snapshot](docs/generated/README.md) in the same change.

Before trying an older build, close the player and make a protected copy
of the profile. A copy of the JSON alone cannot recover vault-only secrets.
See [recovery](OPERATIONS.md) for the restore sequence.
