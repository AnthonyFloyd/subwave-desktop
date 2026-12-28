# Desktop player requirements

Maintained by the fork maintainer. Reviewed 2026-12-27 for version 0.12.0.
This baseline combines the fork's product decisions with behavior observed
in the source. Priorities guide regression testing. Proposed additions live
in the [listener backlog](../feature-parity.md).

Listeners need a desktop player that can stay out of the way while a
station broadcasts. Listening requires an existing SUB/WAVE station, a
working network and a compatible audio device. Private stations may require
a shared password. Leave Studio, hosting, queue administration, analytics
and library management to station tools.

## Functional checks

| ID | Priority | Expected outcome |
| --- | --- | --- |
| FR-01 | Must | A new listener can select a directory entry or check a station address, recover from an invalid address and tune in without operator credentials. |
| FR-02 | Must | A private station requires successful listener authentication. Switching stations isolates passwords, format preferences and pending responses. |
| FR-03 | Must | Play, pause, mute, change volume and tune out. An explicit stop cancels reconnects. MP3 provides the baseline stream. |
| FR-04 | Must | Switching between full and compact windows keeps one listening session. The compact expand icon restores the full player. Either toolbar × exits entirely. Minimize sends the visible window to the taskbar. These actions have labels and no visible word beside the icon. |
| FR-05 | Must | Track identity, artwork, lyrics and likes follow the audible song. A late response cannot replace a newer station's state. |
| FR-06 | Should | Browse shows, timeline and booth, submit a listener request when supported and see its status. Preserve playback when a secondary feed fails. |
| FR-07 | Must | Preserve the existing optional **Never play again** exception. Require pairing and confirmation of station-wide scope. A skip requires a successful block and matching track. |
| FR-08 | Must | GitHub builds check this fork's releases and open its release page. Store builds skip the check. No automatic installation. |
| FR-09 | Should | Reopen the last saved station with personal settings. Keep notifications, global shortcuts and Discord presence opt-in. |
| FR-10 | Should | Open a still Focus view during playback with cover, lyrics and nearby sleeves. Leave without retuning. See [Focus and media](focus-and-media.md). |
| FR-11 | Should | On Windows, publish the audible track to the system media flyout and honor headset or keyboard play/pause. Clear the flyout on tune-out. |

## Quality checks

| ID | Expected outcome | Evidence |
| --- | --- | --- |
| NFR-01 | Keep work bounded during long sessions, background playback and outages. | [Polling, retries and log limits](../../RELIABILITY.md) |
| NFR-02 | Keep secrets out of diagnostics and operator tokens out of settings. | [Security review](../../SECURITY.md) and fake vault tests |
| NFR-03 | Keep essential controls reachable at minimum size and while editing text. | [UI checklist](../../FRONTEND.md) on Windows, macOS and Linux |
| NFR-04 | Preserve host-specific playback and package behavior. | [Tests and host checks](../../TESTING.md) |

For the first-run path see [onboarding](new-user-onboarding.md). Open
questions about retry limits, device changes and update preferences belong
in the backlog until the maintainer selects them.
