# Which track is playing?

The controller can publish the next song before the listener hears it.
The UI needs two clocks. Use station time for schedules and history. Use
listener time for the title, cover, heart, lyrics and track-specific actions.

## Example

Suppose the station announces B while the audio buffer still contains A.
Replacing the title immediately would let a listener hear A, press Like
and accidentally like B. Keep A on screen until the buffered transition.
If the station changes during that interval, discard the pending transition.

## Trace the implementation

1. [Feed requests](../../src/model.zig) join `/api/now-playing` and
   `/api/state`. Inspect `fetchTrack`, the response handlers and the listener
   tick together. Keep both halves on the same generation.
2. [Controller](../../src/listener_time.zig) uses stream buffering and
   timing evidence to decide when to publish. It bounds holds and tracks
   outstanding fetch slots so late replies are identifiable.
3. Check `heard_song` when binding track actions. `syncLyrics` fetches a
   new answer only for a valid listener target. Clock corrections and device
   offsets affect the lyric display, not station scheduling.
4. [Station time](../../src/station_time.zig) derives the station offset from
   context and formats the guide independently of the listener's machine.

## Regression cases

Exercise both response orders, a missing or implausible timestamp, a rapid
station change and a late like result. Check the model tests for buffered
tracks, rapid promotions and station midnight. A block uses the captured
target. A subsequent skip must still match that track at the station.
