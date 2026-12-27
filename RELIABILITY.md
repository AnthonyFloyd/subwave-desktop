# Playback reliability

The useful signal is whether the listener can hear the intended station.
A healthy API, fresh metadata and a working audio decoder can fail
independently. Keep their status and recovery paths separate.

## Expected traffic

[Polling policy](src/polling.zig) sets these intervals. The feed joins
`/api/now-playing` and `/api/state`. Times are timer intervals in seconds,
not guarantees of network response time.

| State | Feed | Session | Themes | Signal probe |
| --- | --- | --- | --- | --- |
| Active main, playing | 5 | 5 | 30 | 5, slowing to 15 on failure |
| Active main, paused or tuned out | 5 | 5 | 30 | Off |
| Background, occluded or mini with stream loaded | 10 | 30 | Off | Off |
| Setup or background with no stream | Off | Off | Off | Off |

[Directory status](src/directory_status.zig) separately refreshes station
lists at 30-second intervals with up to 17 rows and three concurrent
probes. A GitHub build also checks for a release at startup and daily.
An absent release should never interrupt listening.

## Failure and recovery

| Symptom | Behavior and regression check |
| --- | --- |
| Audio stops unexpectedly | [Reconnect](src/model.zig) backs off from 500 ms to 60 s. Check fallback to MP3 when an optional mount fails. A manual start or tune-out must cancel a scheduled retry. |
| Private station keeps reconnecting | Check [access revalidation](src/station_access.zig) after 15 s, throttled to once per two minutes. A rejected password must return to the gate. |
| Track appears early or reverts | Inspect [listener timing](docs/design-docs/listener-time.md), both response generations and the stream buffer. Verify late replies cannot restore the previous station. |
| Lyrics are pending or unavailable | [Lyrics](src/lyrics.zig) allow ten pending retries at 4 s and back off on outages from 5 to 60 s. Check server retry hints and cancellation on track changes. |
| Request status is unclear | Trace the POST and follow-up `/api/request/<id>` polling. Avoid submitting twice. See [known gaps](docs/exec-plans/tech-debt-tracker.md). |
| Preferences revert | Check [storage limits and save ordering](DATA.md), filesystem grants and vault status. Never overwrite an unreadable vault. |

## Investigating a report

1. Record OS, build, station type, selected format, window state, playback
   intent and the time of failure. Compare MP3 with the selected mount.
   Check whether the station is reachable and whether another audio app works.
2. Find **Diagnostic log** under Back panel → Service. Preserve a redacted
   excerpt before relaunching repeatedly. [diag.zig](src/diag.zig) wraps
   `subwave.log` at 256 KiB and keeps `subwave.prev.log` across one launch.
   Check `last-panic.txt` after a crash. Startup can reclaim oversized
   `native-sdk.jsonl` above 8 MiB.
3. Correlate reconnect delays with feed ticks and window changes. Keep
   diagnostic writes bounded and off per-frame paths. Follow [redaction
   guidance](SECURITY.md) before sharing anything.
4. Reproduce with fake effects, add a regression case and verify on the
   affected host. Use [operations](OPERATIONS.md) for rollback.
