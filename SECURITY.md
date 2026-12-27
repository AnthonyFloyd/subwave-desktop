# Player security

Treat directory listings, user-entered addresses, station JSON, artwork
and release metadata as untrusted. Protect station passwords, pairing codes,
operator tokens and the listener's choice of stations. A compromised station
must have no way to act as another station or choose a local command.

## Station connections

- Use [station_access.zig](src/station_access.zig) to normalize a base before
  keying state or credentials. Accept HTTP(S), reject embedded credentials,
  queries and fragments. Keep path prefixes. Build endpoints in
  [api.zig](src/api.zig).
- A bare host starts with HTTPS. Onboarding may retry HTTP after failure,
  except for 401/407. A public HTTP station needs a warning. Local network
  exceptions do not add encryption. Prefer HTTPS even on the LAN.
- Keep validation in the [typed decoders](src/json.zig) and the model.
  Bound response data and copy strings into owned buffers. Cancel operations
  and check response keys on station changes.

## Two separate kinds of access

| | Private listening | Never play again |
| --- | --- | --- |
| Grant | Shared password checked by `POST /api/station-auth`. Keep the gate closed after rejection. | [Operator pairing](src/operator.zig) requires HTTPS, a six-digit code and an `admin` scope in the `/api/pair` result. |
| Exposure | Icecast can carry `?auth=` in the URL. Private lyrics can send `x-station-auth`. Redact both. | Keep bearer tokens out of URLs, snapshots and logs. Never replay an uncertain block or skip automatically. |
| Storage | Prefer the OS vault on Windows and macOS. Linux and vault failures can leave plaintext passwords in [settings.json](DATA.md). | Per-station OS vault where available, otherwise memory only. Never use the listener fallback. |

Block a track, album or artist only after confirmation of the captured
target. The change affects everyone. For **Block and Skip**, verify the
block response, check the track is still current and pass `expectId` to
the skip endpoint. Forgetting a device locally does not revoke server
access. Ask the station owner to revoke an exposed token or replace a
compromised shared password.

## Other trust boundaries

- [links.zig](src/links.zig) supplies fixed browser targets and argument
  lists. [Updates](src/update.zig) compare tags and point to the fork.
  Never execute a URL or installer supplied by release JSON.
- Discord presence and track notifications can disclose listening activity.
  Keep both opt-in. Redact station URLs, song details, file paths and
  credentials before sharing logs, screenshots, automation output or crashes.
- Review the SDK version, [patch](patches/native-sdk-local.patch), manifest
  permissions and workflow changes together. Keep automation out of shipping
  binaries. Check the [fork release caveats](OPERATIONS.md) before touching
  signing material. Never commit credentials or real profiles.

## Reporting

Report sensitive findings privately to the fork maintainer through an
available private channel. The repository specifies no dedicated inbox.
Include the affected build, OS, impact and a minimal synthetic reproduction.
Keep secrets and exploitable details out of public issues.
