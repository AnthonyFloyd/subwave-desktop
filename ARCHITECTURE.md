# Player architecture

The application is a native client of an existing SUB/WAVE station. The
station chooses the broadcast. The player owns playback, the listener's
preferences and what appears on screen. It has no server or database to run.

```mermaid
flowchart LR
    UI["Player, mini, keys and tray"] -->|Msg| Update["model.update"]
    Update -->|mutates| Model["Shared Model"]
    Model -->|views.zig and theme.zig| UI
    Update -->|effects| SDK["Native SDK"]
    SDK -->|results and timers| Update
    SDK <-->|HTTP and audio| Station["Station API and Icecast"]
    SDK <-->|file and credential effects| Local["Settings and OS vault"]
    SDK -->|read only| External["Station directory and fork releases"]
```

## Follow a change through the code

| Task | Start here | Boundary to preserve |
| --- | --- | --- |
| Startup and window lifecycle | [main.zig](src/main.zig) · `main`, `AppEvents`, `windowsFn` | Load settings before creating the window. The mini player shares the model and stream. |
| State and side effects | [model.zig](src/model.zig) · `Model`, `Msg`, `boot`, `update` | Named keys route asynchronous responses. Views send messages and read derived fields. |
| UI and appearance | [views.zig](src/views.zig), [markup](src/views/), [theme.zig](src/theme.zig), [color.zig](src/color.zig) | The station palette affects tokens. The app owns layout and interaction. |
| Station protocol | [api.zig](src/api.zig), [json.zig](src/json.zig), [station_access.zig](src/station_access.zig) | Normalize the base, build URLs, decode into typed responses, copy retained values. |
| Timing and metadata | [listener_time.zig](src/listener_time.zig), [station_time.zig](src/station_time.zig), [station_schedule.zig](src/station_schedule.zig) | The audible track and station clock answer different questions. See [timing](docs/design-docs/listener-time.md). |
| Audio and lyrics | [stream_format.zig](src/stream_format.zig), [spectrum.zig](src/spectrum.zig), [lyrics.zig](src/lyrics.zig) | The SDK streams and decodes. Player logic selects a mount, smooths FFT data and aligns lyrics. |
| Persistence and pairing | [settings.zig](src/settings.zig), [operator.zig](src/operator.zig), [DATA.md](DATA.md) | Listener passwords and optional operator tokens have different lifetimes and storage rules. |
| Desktop services | [links.zig](src/links.zig), [update.zig](src/update.zig), [distribution.zig](src/distribution.zig), [discord_rpc.zig](src/discord_rpc.zig) | Fixed opener URLs, channel-specific updates and an opt-in helper process for Discord IPC. |

## Startup and station changes

1. `main` registers the icon table and wires the SDK callbacks. It reads
   `settings.json` synchronously, then applies a valid `SUBWAVE_STATION_URL`
   override. `--discord-rpc-helper` selects the separate IPC path.
2. `boot` starts directory discovery, credential loading when supported and
   channel-dependent release checks. A saved station starts audio and feed
   requests. Otherwise [onboarding](src/views/onboarding.native) runs first.
3. `rootView` chooses setup, the private station gate or the composed player.
   `windowView` renders the mini window. `onKey`, `onCommand` and markup all
   reach the same update function.
4. `retune` resets station-specific state. Check cancellation, stale replies,
   the listener clock and credential isolation whenever adding a new request.
   [Polling](src/polling.zig) and [directory status](src/directory_status.zig)
   determine which requests remain useful.

Runtime I/O normally flows through effects. Startup settings, the Discord
helper, the Windows host hooks and the bounded synchronous [diagnostic log](src/diag.zig)
are specific exceptions. See [SDK notes](docs/sdk-notes.md) before modifying
the host or the [local patch](patches/native-sdk-local.patch).
