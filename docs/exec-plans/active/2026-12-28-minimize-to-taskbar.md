# Minimize the player to the taskbar

Date: 2026-12-28

## Goal

The listener can send the full player or the mini player to the taskbar
without quitting. Hidden Windows title bars currently leave no OS minimize
control.

Track notifications already post while another app is in front. A minimize
control makes that background state reachable.

## Scope

- Add an icon-only Minimize button to the full player, Focus, setup, the
  private-station gate and the mini player.
- Minimize the visible window: `main`, or `mini` while the compact player
  is open.
- Keep Close as quit. Keep Expand as the way back from mini mode.

## Steps

1. Register a minimize icon and a `minimize_window` message.
2. Place the button on each window chrome row, before Close where Close
   already exists.
3. Cover the fake-effect minimize labels and the masthead/mini layout.
4. Run `native test` and `native check`, then rebuild and check both
   windows on Windows.

## Verification

`native test` and `native check` passed on 2026-12-28. Windows host check
the same day: the full player Minimize button sent the chromeless window
to the taskbar, and the SUB WAVE taskbar button restored it. The mini
player Minimize button did the same. With the mini player minimized, a
track change posted a SUB/WAVE notification for Piece Of My Heart /
INTERMISSION at 1:25 PM.

Still unverified: Focus, setup and the private-station gate Minimize
buttons, and macOS or Linux minimize.
