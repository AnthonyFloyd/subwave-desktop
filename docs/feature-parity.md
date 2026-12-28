# Player feature parity

**This fork is for listening to an existing SUB/WAVE station.** Prioritize
reliable audio, clear feedback, useful shortcuts and a compact player that
stays out of the way. Listening, browsing stations and reading the schedule
must work without operator credentials. A private station can still require
its listener password.

Station administration is out of scope. Keep broadcasting, hosting, queue
editing, library management, DJ controls, analytics and Studio licensing in
the station's own tools. The existing confirmed **Never play again** action
is the one exception. It changes the station for everyone. Keep its optional
pairing and targeted **Block and Skip** separate from ordinary playback.

## Release coverage

Reviewed 27 December 2026 against this fork's 0.12.0 player. Upstream switched
to a separately developed app at [0.13.0](https://github.com/getsubwave/subwave-desktop#legacy-code).
Its release notes describe changes to that app. Silence about a feature
doesn't establish whether the two players behave alike.

Each row links to the upstream notes. Dates are UTC. The last column records
deliberate exclusions so they don't become feature requests by accident.

| Release | Listener features and fixes | Outside this player's scope |
| --- | --- | --- |
| [0.13.0](https://github.com/getsubwave/subwave-desktop/releases/tag/v0.13.0) · Dec 19 | Update preferences, manual check, background downloads and install on quit. Windows installer and Linux AppImage. See Updates below. | Studio entitlements and microphone-dependent restarts. |
| [0.14.0](https://github.com/getsubwave/subwave-desktop/releases/tag/v0.14.0) · Dec 19 | Private stream prompts, stopping failed playback, adding stations by address and explaining repeated failures. See P1–P3. | Station controls, audience reports, history exports, set creation, queue markers, host skills and show preparation. |
| [0.14.1](https://github.com/getsubwave/subwave-desktop/releases/tag/v0.14.1) · Dec 20 | Persistent liked state, clearer Stations control and keyboard-friendly settings. See P4 and P8. | Operator permissions, re-pairing workflow and control panels. |
| [0.15.0](https://github.com/getsubwave/subwave-desktop/releases/tag/v0.15.0) · Dec 20 | Full-window Focus mode with art, lyrics and adjacent tracks. See P9. | Studio library actions and preview fixes. |
| [0.16.0](https://github.com/getsubwave/subwave-desktop/releases/tag/v0.16.0) · Dec 22 | Media keys and OS playback display, recovery after interruptions, station isolation, request feedback, private lyrics, sleep cancellation and Esc. See P1–P2 and P4–P8. | Running a station on Windows, Studio onboarding, operator sessions, mic and recording controls, desk displays and library sorting. |
| [0.17.0](https://github.com/getsubwave/subwave-desktop/releases/tag/v0.17.0) · Dec 22 | Waveform detail and retries, translucent Mac controls, short Linux windows and consistent branding. See P8 and P10. | Mixer animation, beat grids, deck playheads and Studio sign-in. |
| [0.17.1](https://github.com/getsubwave/subwave-desktop/releases/tag/v0.17.1) · Dec 22 | Follow the selected macOS output when it changes during playback. See P6. | No separate operator changes. |
| [0.18.0](https://github.com/getsubwave/subwave-desktop/releases/tag/v0.18.0) · Dec 24 | Responsive waveform height and subtle lighting behind Windows and Linux playback controls. See P10. | Mixer styling, creating sets, playlist destinations and save errors. |
| [0.19.0](https://github.com/getsubwave/subwave-desktop/releases/tag/v0.19.0) · Dec 25 | No new listener feature identified. The Linux keyring change concerns paired operator access, hosted sessions and licences. | Stem transition display, Studio credentials and upstream runtime migration. |

## Listening backlog

Suggested order, with playback issues first. **Verify** means a related
implementation exists and needs the stated check. **Partial** identifies
a known gap. **Open** means the capability is missing. Check an item off
after recording test evidence or a commit.

### Playback and feedback

- [ ] **P1 · Partial · Recover from interruptions.** [Reconnect logic](../src/model.zig)
  already backs off. Exercise sleep, a Wi-Fi change and a long outage. Resume
  a previously playing station once and leave paused or stopped audio alone.
  Let listeners opt in to tuning in when an offline station returns. Report
  the reason after repeated failures. Check that Power cancels retries in
  both windows. Upstream reports failure after 30 attempts.
- [ ] **P2 · Verify · Keep stations isolated.** Switch between public and
  password-protected stations while requests are pending. Confirm no stale
  history, credentials, lyrics or request replies cross over. Check that the
  password prompt appears and lyrics load after unlocking. See
  [station access](../src/station_access.zig) and [lyrics](../src/lyrics.zig).
- [ ] **P3 · Partial · Add a station easily.** The [station list](../src/views/player-sidebar.native)
  accepts typed addresses. Offer an explicit paste action, default to HTTPS
  for bare hosts and retain the existing HTTP confirmation.
- [ ] **P4 · Partial · Keep feedback visible.** A confirmed like already
  fills the heart. Verify it stays filled across full and mini views for the
  audible track. Show the station's request response and any refusal reason
  for both immediate and polled replies. Keep a useful fallback for empty errors.
- [ ] **P5 · Verify · Cancel sleep reliably.** Cancel from the tray and
  settings just before expiry. Playback should continue past the old deadline.
- [ ] **P6 · Open · Follow audio output changes.** Check Bluetooth disconnects
  and headphone removal. On macOS switch from AirPods to speakers mid-song.
  Confirm one audible stream, unchanged volume and no unintended resume.
  See [audio device support](sdk-audio-device-request.md).

### Controls and presentation

- [ ] **P7 · Partial · System media controls.** Windows SMTC, media keys and
  headset play/pause are in the [host patch](../patches/native-sdk-local.patch).
  The flyout follows the audible track and clears on tune-out. Global
  shortcuts stay available. Quick Settings shows the Windows flyout with
  title, station and artwork. Headset, media keys and both title-bar modes
  still need a host check. Cover macOS Control Center and Linux MPRIS
  separately.
- [ ] **P8 · Verify · Fit controls and settings.** The header and station
  list keep the Stations mark. Settings group as Sound, Appearance and App.
  Esc closes the frontmost sheet, Focus or stations list. Layout tests cover
  880×560 and 880×480, plus mini `chrome_trailing`. A short Linux tile and
  both Windows title-bar modes still need a host check.
- [ ] **P9 · Verify · Focus mode.** F or the stage button opens a still
  Focus view with the audible cover, automatic lyric highlight and nearby
  sleeves. Missing art or lyrics keep the title in place. F, Esc or a click
  returns without retuning. Visual checks on each host are still open.
- [ ] **P10 · Open · Track waveform.** Keep the [live spectrum](../src/spectrum.zig)
  as the fallback. When the station supplies track data, show progress and
  quiet passages even on loud tracks. Retry transient errors and discard
  late results after a song change. Scale height up to 2× in larger windows.
  Evaluate the glow and Mac translucency only after checking contrast.

## Updates

- [x] **Fork release notices.** GitHub builds query
  [AnthonyFloyd/subwave-desktop](https://github.com/AnthonyFloyd/subwave-desktop/releases)
  at startup and daily. The notice opens the same fork. No published release
  means no notice. Store builds skip the poll. See [links](../src/links.zig),
  [version comparison](../src/update.zig) and [update tests](../src/model.zig).
- [ ] **Optional controls.** Add a saved preference for automatic checks and
  a manual check that still works when polling is disabled. Distinguish
  unavailable releases, a current version, a newer version and network errors.
- **Deferred.** Keep installation manual for now. Review installer formats,
  signed downloads, rollback and restart behavior separately before considering
  automatic installation. Linux package-managed installs should keep the link.

## Reviewing the next release

1. Compare the [upstream releases](https://github.com/getsubwave/subwave-desktop/releases)
   against the table, including patch releases. Add the tag, date and a direct
   link even when every change is outside scope.
2. Check the fork's behavior first. Reuse an existing item or add a concrete
   listening test. Record the platform and any station version requirement.
3. Mark verified work with evidence. Keep upstream tracking in this document.
   The player only offers builds published by this fork.

To list release tags, dates and links with the GitHub CLI, run this from
any checkout. The command reads the public release feed without downloading
player binaries.

```sh
gh api --paginate 'repos/getsubwave/subwave-desktop/releases?per_page=100' --jq '.[] | [.tag_name, .published_at, .html_url] | @tsv'
```
