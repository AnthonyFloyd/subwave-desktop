# Native player UI

[views.zig](src/views.zig) composes compiled `.native` markup on the
Native SDK canvas. [main.zig](src/main.zig) wires window, keyboard, menu and
tray events. [model.zig](src/model.zig) supplies shared fields and receives
`Msg` values. Keep networking, timers and state changes in the update path.

## Find the surface

| Surface | Markup and responsibilities |
| --- | --- |
| First run | [onboarding](src/views/onboarding.native) handles station discovery, URL entry, validation and retry. |
| Private station | [lock](src/views/lock.native) replaces the main player until listener access succeeds. |
| Main window | [top](src/views/player-top.native) and [sidebar](src/views/player-sidebar.native) handle navigation and stations. [stage](src/views/player-stage.native) shows LIVE. [panel](src/views/player-panel.native) handles other sections. [deck](src/views/player-deck.native) holds playback controls and [sheets](src/views/player-sheets.native) holds overlays. [Focus](src/views/player-focus.native) replaces the player chrome during playback. |
| Compact window | [mini](src/views/mini.native) shares playback state and provides direct controls. |

## Adding a control

1. Give the intent a message and exercise it with fake effects. Derive
   display fields once in the model. Reserve `view_unbound` for intentional
   runtime-only fields. Investigate binding warnings before suppressing them.
2. Use SDK icons or the [app icons](src/icons/) registered in `main.zig`.
   Follow `icon="x" label="Close SUB/WAVE" on-press="quit_app"`. Keep the
   compact `expand_mini` label “Open full player” and omit visible text.
   Minimize uses `icon="app:minimize" label="Minimize" on-press="minimize_window"`
   and sends the visible window to the taskbar.
3. Use the [theme tokens](src/theme.zig) and [color parser](src/color.zig).
   The station can override seven colors. Check legibility under light and
   dark themes. Pair color changes with an icon, label or status message.
4. Test pointer and keyboard paths with an input focused and an overlay
   open. Preserve text editing and Escape behavior. Check the shortcut
   bindings in `onKey` before adding a new one.

## Layout and platform checks

- Check the main window at 980×660 and its 880×560 minimum, plus the
  420×168 mini player. Keep `chrome_leading` and `chrome_trailing` clear
  for host controls. Check dragging, pinning and native caption buttons
  with Windows title bars on and off, and macOS title bar insets. Check
  Focus at the same sizes, including missing cover or lyrics.
- Let long metadata shrink using `min-width="0"` and single-line ellipsis.
  Keep controls reachable with long station names, no cover, no lyrics
  and an offline station. Supply square artwork or the initials fallback.
- Use [UTF-8 helpers](src/utf8.zig) for bounded text and [station
  time](src/station_time.zig) for schedules. Check 12/24-hour display,
  accented names and non-Latin lyrics. [Lyrics](src/lyrics.zig) account for
  different font coverage across hosts. Verify actual rendering on each.
- Run [markup and host checks](TESTING.md). A successful compile alone
  cannot establish keyboard usability, scaling or screen-reader behavior.
