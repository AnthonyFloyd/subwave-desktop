# Storage reference maintenance

[db-schema.md](db-schema.md) is a reviewed snapshot. No build step updates
it. Refresh it when changing [profile storage](../../DATA.md).

From the repository root, locate the definitions and both directions of
serialization with ripgrep.

```sh
rg -n 'const Settings|SettingsRecent|SettingsStation' src/json.zig
rg -n 'applySettingsJson|settingsSnapshot|passwordsInSettingsFile|saveSettings' src/model.zig
rg -n 'max_stations|_bytes|vault|operator-v1-' src/station_access.zig src/operator.zig
```

Compare the field names, defaults, limits, compatibility rules and credential
paths against the snapshot. Update the review date after checking the
[round-trip tests](../../TESTING.md). Use synthetic data throughout. A
listener's actual profile must never be used as a schema export.
