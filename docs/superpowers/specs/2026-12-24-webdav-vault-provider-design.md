# WebDAV vault provider

Date: 2026-12-24
Status: approved design (design approval delegated to the session by the
author; see the handoff "FlatPlan vault storage: synced folder, S3, WebDAV")

## Summary

The fourth remote vault provider, and the first that is not a git host. A
vault of kind `webdav` lives in a folder on Nextcloud, ownCloud, a Synology
NAS or any standard WebDAV server. The user gives the folder's address, a
user name and an app password. Sign-in is HTTP Basic authentication; the
password goes to the platform keychain.

The provider plugs into the existing `RemoteStore` contract. Unlike the git
providers, it writes file by file: the engine already tolerates a push that
lands only part of a batch (vault design, "Recovery after a partial,
non-atomic push"), so the engine needs no change. Versions are the server's
ETags, sent back as `If-Match` and `If-None-Match: *` so a stale write is
refused by the server, and checked against a fresh listing before any write
so a stale batch sends nothing at all.

The code is pure Dart over the existing `http` client and the existing
pinned-certificate client, so it runs unchanged on Android and iOS. The only
new package is `xml` (pure Dart, already in the lock file as a transitive
dependency) for the PROPFIND answers.

A Docker target of `tool/integration/run.sh` starts pinned Nextcloud and
Apache `mod_dav` servers over HTTPS and runs the provider against them.

## Goals

- A "WebDAV / Nextcloud" vault kind with the guarantees of the other
  providers:
  - a stale write is rejected, never silently overwritten
  - a missing, unreadable or ambiguous folder is an error, never an empty
    listing, because the engine deletes mirror files a listing omits
- Works with Nextcloud, ownCloud, Synology and plain servers such as Apache
  `mod_dav`, without per-server code paths.
- A connect form that tells a Nextcloud user where to find the address and
  how to create an app password, and that refuses a server which would not
  protect the data.
- Self-signed certificates through the existing fingerprint pin.
- Unit tests over a scripted fake server, and an opt-in Docker integration
  target against real Nextcloud and Apache.

## Non-goals

- Merging expenses (handoff: separate work).
- WebDAV locks (`LOCK`/`UNLOCK`). Conditional writes give the same
  protection for whole-file writes without lock bookkeeping, and a lock left
  behind by a crashed device would block every other device.
- Folders below the vault folder. Like every provider, a vault is the files
  directly inside one folder; subfolders are ignored.
- OAuth, Nextcloud Login Flow v2, or any server-specific API (OCS, Nextcloud
  file ids). The provider speaks RFC 4918 WebDAV and RFC 9110 conditional
  requests only.
- Testing on Synology, ownCloud or a server behind a real CA. Synology cannot
  run here; the PR lists them as untested.

## Anti-goals

These would make the work a failure even if it ran:

- Reading a 404, an empty answer, or an answer that cannot be parsed as an
  empty folder.
- Writing without a precondition, or "repairing" a 412 by retrying without
  one.
- Following a redirect, as in the other providers.
- A "skip certificate verification" switch.
- Merging, renaming or deleting a user's file to resolve a conflict.

## Decisions

The handoff left these to the session; each takes the option that cannot
lose data.

| Question | Decision | Why |
|---|---|---|
| Version | **The ETag with a leading `W/` removed**, compared only for equality. | Apache marks a file's tag weak for about a second after it changes, then strong with the same value (appendix). Keeping `W/` would make that flip look like a remote change after every push and turn a local edit made meanwhile into a false conflict copy. |
| Weak ETags | **Accepted as versions** (without `W/`). Before a write, a file listed with a weak tag that otherwise matches is listed again after a short wait (1.2 s, at most once). | A server sends a weak tag for a file it changed in the last second, and answers `412` to every `If-Match` meanwhile (appendix). Waiting once lets a quick second push go through instead of failing three engine rounds. Nothing is ever written without a precondition. |
| Absent ETags | **An error.** A listed file, or the folder itself, without `getetag` makes the listing fail with `WebDavVersionMissing`. The connect check refuses such a server. | Without a version there is no way to see a remote change, and an `If-Match` cannot be built. Requiring the folder's own tag also catches the case in the next row. |
| Another user's Nextcloud root | **An error**, through the rule above. | Nextcloud answers a PROPFIND on another user's root (`…/dav/files/<other>/`) with 207, the folder itself and no children, which would read as an empty vault. The only sign is that the folder has no `getetag` (appendix). |
| Upload without an ETag | **Ask with a GET and take its tag only when the body equals what was written**; otherwise return no version for that file. | The handoff asks to fetch the tag afterwards. A PROPFIND would not bind the tag to the content: a write by another device between the PUT and the PROPFIND would be adopted as ours and later overwritten. With no version back the engine keeps the file dirty, and its next pull compares content (vault design, pull step 3), so nothing is lost. |
| Server ignores preconditions | **Refused at connect.** A write probe in a hidden subfolder checks that `If-None-Match: *` and a wrong `If-Match` are both refused with 412 on PUT, and a wrong `If-Match` on DELETE. | A server that ignores them would let a device overwrite another's change whenever two pushes cross. The probe writes only inside its own subfolder, which sync ignores, and removes it. |
| Stale-check before writing | **Yes, like the git providers.** `writeBatch` lists the folder first and throws `RemoteConflict` without sending anything when an expected version is stale. | Keeps a stale batch all-or-nothing in the common case; the server's precondition then covers only the race between the listing and the write. |
| Missing folder | **An error once the vault exists** (`WebDavFolderMissing`); the connect form offers to create it, one level only. | Handoff rule. Creating only the last level means a typo in the user part of a Nextcloud address cannot create a tree of folders. |
| Order of a batch | The engine's order, one request per change. | Every order is safe: a partial push is healed by the next pull. |
| Hidden files (names starting with `.`) | **Synced like any other file.** | Consistent with the other providers; no name the user wrote is ever skipped silently. The probe uses a subfolder, so a probe left behind is never synced. |
| Editable after creation | **Name, user name with password (together), trusted certificate.** The address is fixed. | Same rule as the other providers: the mirror and journal belong to one remote location. Changing the account does not change the location; a wrong account fails the listing checks above. |
| `http://` | **Allowed, with the Gitea form's helper text** ("http:// is allowed for internal servers."). | Handoff: follow the Gitea rule. |
| Kind label | **"WebDAV / Nextcloud"**, the same in every language. | Most people with such a server know it as Nextcloud, not as WebDAV; the label mirrors "Gitea / Forgejo". |
| Shared code with S3 | **None new.** Problems and texts are prefixed `WebDav`. | Handoff: streams 2 and 3 do not share new code; common parts are extracted after both merge. The prefix keeps the two PRs from defining the same names. |

## Approaches considered

1. **A `RemoteStore` over plain WebDAV with conditional requests (chosen).**
   PROPFIND `Depth: 1` lists, GET reads, PUT and DELETE write with
   preconditions. Works on every server tested and on phones.
2. **WebDAV with `LOCK` around each push.** Rejected: locks need timeouts,
   lock tokens and unlock on every path; a device that dies mid-push blocks
   the others until the lock times out; several servers (and proxies in
   front of them) handle locks poorly. Preconditions protect each file
   without state on the server.
3. **Nextcloud-specific APIs** (OCS for checks, `oc:fileid` for folder
   identity, chunked uploads). Rejected for this round: it would split the
   code by server and leave Apache and Synology on the generic path anyway.
   A folder-identity check like Gitea's `repo_id` can be added later for
   servers that report an id.

## 1. Vault location and secrets

`VaultLocation.remote(kind: 'webdav', settings: {...}, secretNames:
['password'])`. Settings keys, all non-secret:

| key | example | notes |
|---|---|---|
| `url` | `https://cloud.example.com/remote.php/dav/files/alice/Budget/` | the folder, normalised (below); always ends with `/` |
| `username` | `alice` | the login name sent with Basic authentication |
| `cert_fingerprint` | `AB:CD:…` | as for the git providers; absent when the system trust store is used |

`WebDavSettings` (`sync/webdav/webdav_settings.dart`) is the typed view:
`fromSettings`, `toSettings`, `copyWith`, `folderUri`, `fileUri(name)`,
`host`, `locationLine`, `suggestedName`, and the static `normalizeUrl`.

`normalizeUrl(raw)`: trim; default to `https://` when there is no scheme;
drop the query and fragment; rebuild the path from its decoded segments,
without empty ones, plus a trailing `/`. So `My Budget`, `My%20Budget` and
`My%20Budget/` all become `…/My%20Budget/`, and Cyrillic is percent-encoded
as UTF-8. A file URL is the folder URL plus the file name encoded as one
segment (`Uri.encodeComponent`).

The location line is `<host> · <path>`, the decoded path without slashes at
either end. When the path starts with Nextcloud's or ownCloud's user root,
`remote.php/dav/files/<user>/` or `remote.php/webdav/`, that part is left
out, so the line reads `cloud.example.com · Budget`. The suggested vault
name is the last decoded segment.

Secrets reuse `SecureVaultSecrets` unchanged: password written first,
registry entry second.

## 2. `WebDavApi`

`sync/webdav/webdav_api.dart`, a thin client. Every request sends
`Authorization: Basic base64(utf8(user:password))`, sets `followRedirects =
false`, and has one 30-second deadline for the whole exchange, as in
`GiteaApi`.

| method | request | answer |
|---|---|---|
| `list(folder)` | `PROPFIND` `Depth: 1`, body asking for `resourcetype` and `getetag` | `DavListing`: the folder's own entry and its direct children |
| `stat(uri)` | `PROPFIND` `Depth: 0`, same body | one `DavEntry` |
| `get(file)` | `GET` | content (UTF-8) and the `ETag` header, if any |
| `put(file, content, {ifMatch, ifNoneMatch})` | `PUT` with `Content-Type: application/octet-stream` | the `ETag` header, if any |
| `delete(uri, {ifMatch})` | `DELETE` | — |
| `mkcol(folder)` | `MKCOL` | — |

### Parsing a multistatus

Parsed with `package:xml` by namespace (`DAV:`), never by prefix: Apache
writes `lp1:getetag`, Nextcloud `d:getetag`. For each `response`:

- `href` is resolved against the request URL (absolute URLs, absolute paths
  and relative references alike), and only its path is used, decoded segment
  by segment (servers send lowercase escapes such as `%d0%be`).
- Properties are read from the `propstat` whose status is 200. A property in
  a 404 `propstat` counts as absent.
- `resourcetype` containing `collection` makes it a folder.
- `getetag` is trimmed; a value without quotes is wrapped in quotes.

`list` then requires exactly one entry whose decoded path equals the
folder's (the folder itself) and that every other entry is exactly one
segment below it. Any other shape is `RemoteUnexpectedAnswer`. A child whose
decoded name is empty, `.`, `..` or contains `/` is also unexpected.

A 207 that is not a well-formed multistatus, a 200 instead of a 207, or a
body that is not UTF-8 is `RemoteUnexpectedAnswer(provider: webdav)`.

### Status mapping

| answer | becomes |
|---|---|
| socket error, handshake failure, timeout | `RemoteUnreachable` (as Gitea) |
| handshake failure with a rejected certificate | `CertificateRejected` |
| 3xx | `RemoteRedirected(provider: webdav)` with the resolved `Location` |
| 401 | `RemoteAuthRejected(provider: webdav)` |
| 423, 429, 502, 503, 504 | `RemoteUnreachable(reason: busy)` (Nextcloud answers 423 while another client writes the file, 503 while external storage is unavailable) |
| 507 | `WebDavStorageFull` |
| other non-2xx | `RemoteRequestFailed(provider: webdav, status, detail)`; `detail` is Sabre's `<s:message>` when the body is a DAV error, else null |

The store refines these per operation (section 3).

## 3. `WebDavRemoteStore`

`sync/webdav/webdav_remote_store.dart`. Names are file names directly in the
vault folder.

`listTree()`:

1. `api.list(folderUri)`.
   - 404 → `WebDavFolderMissing(folder)`.
   - The folder entry is not a collection → `RemoteNotAFolder(path)`.
   - The folder entry has no ETag → `WebDavVersionMissing(name: '')`.
2. Children that are collections are skipped. Every other child must have an
   ETag, else `WebDavVersionMissing(name)`. Result: `name → version`, where
   version is the ETag without `W/`.

`read(name)`: `api.get`; content and the normalised `ETag`. When the answer
has no `ETag`, the version comes from `api.stat` (the engine uses the
listing's version for its baseline; this one is informational). 404 is
`RemoteRequestFailed(404)`: the engine reads only names it has just listed.

`writeBatch(changes)`:

1. `entries = api.list(...)` with the checks of `listTree`.
2. **Settle.** If a put with an expected version or a delete targets a file
   whose listed tag is weak and whose version equals the expected one, wait
   `settleDelay` (1.2 s) and list again, once.
3. **Stale check**, the five cases of the git stores: a create whose name is
   listed, an update or delete whose listed version differs (or is absent).
   Any stale name → `RemoteConflict(stale)`, nothing sent.
4. For each change, in order:
   - create: `PUT` with `If-None-Match: *`;
   - update: `PUT` with `If-Match: <expected version>`;
   - delete: `DELETE` with `If-Match: <expected version>`.
5. Per-request refusals:

   | answer | becomes |
   |---|---|
   | 412 | `RemoteConflict([name])`; the engine pulls again and rebuilds |
   | 404 on DELETE | `RemoteConflict([name])` (someone deleted it) |
   | 404 or 409 on PUT | `WebDavFolderMissing` (the folder went away; a PUT with a precondition on a missing file answers 412, not 404, on both servers) |
   | 401, 403, 405 on PUT or DELETE | `WebDavWriteRefused(status)` (Apache answers 401 to an account that may only read) |

6. The new version of a put: the response's `ETag` when it is strong;
   otherwise `api.get` and its `ETag` (weak allowed) when the body equals
   what was written; otherwise none, and the engine's next pull settles it.

Earlier requests of a batch that fails later have landed. The engine's next
pull adopts them by content (vault design, pull step 3) and the batch
shrinks to what is left.

Registration: `webDavStoreFactory` in `sync/webdav/webdav_provider.dart`,
registered under `webdav` in `remoteStoreRegistryProvider`, after GitHub.
Opening a vault makes no request.

## 4. Connect flow

### Write probe

`probeWebDavWrites(api, folderUri)` in `sync/webdav/webdav_probe.dart`,
used by the connect controller and the integration tests. In a new hidden
subfolder `.flatplan-check-<8 random hex>/`:

1. `MKCOL` the subfolder. 401, 403 or 405 → `readOnly`.
2. `PUT check.txt` with `If-None-Match: *`. 401, 403, 405 → `readOnly`.
3. `PUT check.txt` with `If-None-Match: *` again. 2xx → `ignoresIfNoneMatch`.
4. `PUT check.txt` with `If-Match: "flatplan-never"`. 2xx →
   `ignoresIfMatch`.
5. `DELETE check.txt` with `If-Match: "flatplan-never"`. 2xx →
   `ignoresIfMatch`.
6. `PROPFIND Depth: 1` on the subfolder: the folder and the file must both
   carry an ETag, else `noVersions`.
7. Always, last: `DELETE` the subfolder without a precondition (it is
   ours). A failure here is reported with the subfolder's name so the user
   can remove it; a 404 counts as removed.

Any other failure (network, certificate) propagates as the problem it is.

### Controller

`WebDavConnectController` (`providers/webdav_connect_controller.dart`), a
`ChangeNotifier` built by the form with an API factory from
`webDavApiFactoryProvider`, like the Gitea controller. Steps (shared
`ConnectStep`): `token` (sign in) and `target` (the folder and the name).

`connect(url, user, password)`:

1. Empty address → `ConnectAddressMissing`; empty user name or password →
   `ConnectWebDavCredentialsMissing`.
2. `api.stat(folder)`:
   - `CertificateRejected` → offered for trust; "Trust" reruns `connect`.
   - 401 → `ConnectWebDavCredentialsRejected`.
   - 404 → the step becomes `target` with `FolderCheck.missing()` and a
     "Create folder" button; nothing is saved until the folder exists.
   - 3xx → `ConnectWebDavRedirects(location)`, with a "Use this address"
     button when the location is known.
   - 405, a 200, or anything not a multistatus → `ConnectWebDavNotWebDav`.
   - Not a collection → `RemoteNotAFolder`; no ETag →
     `WebDavVersionMissing` (through `ConnectRemoteFailed`).
3. The write probe. `readOnly` → `ConnectWebDavReadOnly`;
   `ignoresIfNoneMatch`, `ignoresIfMatch`, `noVersions` →
   `ConnectWebDavUnsafe(reason)`; a left-behind probe →
   `ConnectWebDavProbeLeftover(name)`.
4. `api.list(folder)` → `FolderCheck.fromFileNames` over the files (period
   files with first and last name, or empty).
5. The step becomes `target`; the password counts as verified; the name is
   suggested from the folder.

`createFolder()`: `MKCOL`; 201 → steps 3–5. 405 (it exists after all) →
steps 2–5. 409 → `ConnectWebDavParentMissing(parent)`. 401/403 →
`ConnectWebDavReadOnly`.

Edit form: `verifyReplacementCredentials(user, password)` runs steps 2–3
against the stored address (a missing folder is an error there, not an
offer); `fetchCurrentCertificate(storedPassword)` runs `stat` only, so a
changed certificate is offered again.

`canSave`: verified password, an existing folder that passed the probe,
step `target`.

The controller keeps the Gitea controller's guards against stale answers: a
sequence number per server change, and `_run` dropping failures that belong
to a superseded action.

### Form

`WebDavVaultForm` (`views/webdav_vault_form.dart`), registered as
`webDavVaultKind`, label "WebDAV / Nextcloud", icon
`Icons.cloud_sync_rounded`. A two-step wizard (`WizardSteps`: "Sign in",
"Vault") in create mode; everything visible in edit mode.

```
Folder address [ https://cloud.example.com/remote.php/dav/files/alice/Budget ]
               http:// is allowed for internal servers.
               ▸ Where to find the address
User name      [ alice ]
App password   [ •••••••••••• ]  [Connect]
               ▸ How to create an app password
───────────────
✓ cloud.example.com · Budget · signed in
Folder: 3 period files found (2026-01-january … 2026-03-march)
        or: This folder does not exist yet.  [Create folder]
Name    [ Budget ]                                   [Create vault]
```

"Where to find the address": In Nextcloud, open Files and choose Files
settings at the bottom left; copy the WebDAV URL and add the folder's name
to its end, for example …/remote.php/dav/files/alice/Budget. On other
servers, use the folder's full WebDAV address.

"How to create an app password": In Nextcloud, open Personal settings →
Security → Devices & sessions, enter an app name and choose Create new app
password; use the login and password it shows. On other servers, use your
password or an app password if the server offers one.

The labels were read from Nextcloud 35.0.4's own texts (appendix).

## 5. Problems and texts

New `SyncProblem`s, appended to `sync_problem.dart` with their JSON kinds:

| class | kind | fields | needs attention |
|---|---|---|---|
| `WebDavFolderMissing` | `webdav_folder_missing` | `folder` (decoded path) | yes |
| `WebDavVersionMissing` | `webdav_version_missing` | `name` (empty: the folder) | yes |
| `WebDavWriteRefused` | `webdav_write_refused` | `status` | yes |
| `WebDavStorageFull` | `webdav_storage_full` | — | yes |

`RemoteProvider` gains `webdav`, appended after `github`. The existing
`select` messages fall back to their `other` wording for it ("The server
…"), which fits, except the two that say "token": `syncProblemAuthRejected`
and `connectTokenRejected` keep their keys and cases, and the renderers name
a WebDAV rejection with new keys (`syncProblemWebDavAuthRejected`,
`connectWebDavCredentialsRejected`) that say "user name or app password".
Adding a `webdav` case to an existing `select` would be a select-case
mismatch in every translation (`tool/l10n/check.dart` fails on it), and the
handoff keeps translations out of this PR.

New `ConnectProblem`s: `ConnectWebDavCredentialsMissing`,
`ConnectWebDavCredentialsRejected`, `ConnectWebDavNotWebDav(address)`,
`ConnectWebDavRedirects(location)`, `ConnectWebDavReadOnly`,
`ConnectWebDavUnsafe(reason)`, `ConnectWebDavParentMissing(parent)`,
`ConnectWebDavProbeLeftover(name)`. Every text is a new key in
`app_en.arb` with a description; no existing key changes.

## 6. Error handling

| situation | behaviour |
|---|---|
| no network, timeout, 423, 429, 5xx gateway | Offline; dirty files wait |
| 401 | "The server rejected the user name or app password. Replace them in the vault settings." |
| folder missing (unmounted disk, moved, deleted) | `WebDavFolderMissing`; the mirror is untouched |
| folder or file without an ETag | `WebDavVersionMissing`; the mirror is untouched |
| write refused | `WebDavWriteRefused` |
| quota exceeded | `WebDavStorageFull` |
| stale versions | `RemoteConflict`, the engine's retry |
| redirect | `RemoteRedirected`, never followed |
| certificate changed | as for the other providers |

## 7. Unit tests

All with fakes, no network.

- `WebDavSettings`: round trip; normalisation (scheme, spaces, encoded and
  raw Cyrillic, trailing slashes, query and fragment); file URLs; location
  line with and without a Nextcloud prefix; suggested name.
- `WebDavApi` over `MockClient`: Basic header (UTF-8 credentials), `Depth`,
  PROPFIND body, redirects not followed; Nextcloud and Apache multistatus
  samples (prefixes, lowercase escapes, absolute and relative hrefs,
  `getetag` in a 404 propstat); malformed XML, 200 instead of 207, an href
  outside the folder, a missing folder entry; every status mapping; timeout.
- `WebDavRemoteStore` over a scripted `FakeWebDav` with an Apache flavour
  (no ETag on PUT, weak tags for a second, 409 for a missing parent) and a
  Nextcloud flavour (strong ETag on PUT, 404 for a missing parent, the empty
  answer for another user's root): listing rules; the five stale cases with
  nothing sent; preconditions sent; 412, 404 and refusal mapping; versions
  from PUT and from the verifying GET, and none when the GET shows other
  content; the settle wait (with a zero delay in tests); partial batches.
- Engine scenarios over `FakeWebDav`, as `gitea_engine_test.dart`: first
  pull, push, edit, remote edit, conflict copy, remote delete, a partial
  push healed by the next pull, a missing folder leaving the mirror intact.
- `probeWebDavWrites`: each outcome, and cleanup on every path.
- `WebDavConnectController`: happy path; certificate offer and trust;
  missing fields; 401; redirect with "Use this address"; not WebDAV; missing
  folder then create; parent missing; read-only; each unsafe reason; probe
  left behind; edit-form replacement and trust again; stale answers dropped.
- Widgets: the kind is listed; steps reveal in order; create folder; trust
  dialog; edit form's read-only location and "Replace password".
- `sync_problem_test`, `sync_texts_test`, `connect_texts_test`: the new
  problems round-trip and render; the WebDAV rejection wording.
- `translated_layout_test`: a stop on the WebDAV form.

## 8. Integration target

`tool/integration/run.sh nextcloud apache` (or `webdav` for both), opt-in
like GitLab, part of `all`:

- `nextcloud`: `nextcloud:35.0.4-apache` over HTTPS on `127.0.0.1:9543`,
  SQLite, installed from the environment; the script creates user `flat`
  and an app password with `occ`.
- `apache`: `httpd:2.4.72` with `mod_dav_fs` over HTTPS on
  `127.0.0.1:9544`; users `flat` (read and write) and `reader` (read only)
  in an `htpasswd` file with random passwords.

Both use the run's certificate. Tests in `test/integration/webdav_*_test.dart`,
tagged `integration`, skipped without the servers file:

- store: empty folder; missing folder is an error; round trip with
  multi-byte content and a folder named with a space and Cyrillic; versions
  equal the listing; stale put and delete are conflicts and change nothing;
  a stale `If-Match` and a create over an existing file sent straight to the
  server are conflicts; a 120-file folder lists completely; subfolders are
  ignored; a quick second write of the same file succeeds (the settle
  wait); a file is not a folder; on Nextcloud, another user's root is an
  error.
- probe: passes on both; the Apache `reader` is read-only.
- connect controller end to end, certificate pin (no pin offers the run's
  fingerprint, a wrong pin is refused, the right one connects), and two
  engines on one folder: a push from A reaches B, and concurrent edits end
  in the newest-wins result plus a `.conflict-` copy.

## 9. Documentation

`AGENTS.md`, `doc/01_storage_models.md`, `doc/02_architecture.md`,
`doc/05_implementation_plan.md` (7.4 WebDAV completed), `README.md`,
`PRIVACY.md` (a WebDAV vault sends period files only to the configured
server; the password is in the keychain; the user name is stored in the
vault list), `CHANGELOG.md`, `tool/integration/README.md`.

## 10. Remaining gaps

- **Atomicity.** A push writes file by file; another device can see a
  partial push for a moment. The engine heals it; nothing is lost.
- **Coarse file times.** Apache's tag is size plus modification time. On a
  file system that keeps times in whole seconds (FAT, exFAT, HFS+), two
  writes of the same size within one tick get the same tag, and no client
  can tell them apart. Apache's weak tag covers only the first second.
- **A vault pointed at a mount point.** If the vault folder is itself the
  root of a disk that is not mounted, the server shows the empty mount
  directory, which has an ETag. Point a vault at a folder on the disk, not at
  its mount point. A folder that is missing is always an error.
- **Untested servers.** Synology, ownCloud, servers behind a public CA, and
  proxies in front of Nextcloud. The rules above are RFC behaviour, checked
  on the two servers in the appendix.

## Appendix: verified against live servers

Probed on 2026-12-24 with curl against `httpd:2.4.72` (`mod_dav_fs`, Basic
authentication) and `nextcloud:35.0.4-apache` (35.0.4), both over HTTPS
with a self-signed certificate.

Apache 2.4.72:

- `PUT` answers 201 or 204 with **no `ETag`**.
- For about a second after a file changes, PROPFIND's `getetag` and GET's
  `ETag` are weak, `W/"7-6635ebb08f9a2"`; after that the same value is
  strong, `"7-6635ebb08f9a2"` (size and modification time in microseconds,
  hex). The folder's own tag behaves the same.
- `If-None-Match: *` on an existing file: 412. `If-Match` with a wrong tag:
  412, for PUT and DELETE. `If-Match` with the right strong tag: 204, but
  412 while the current tag is weak, and 412 for the `W/` form. `If-Match`
  on a missing file: 412.
- `PUT` into a missing folder: 409. `PROPFIND` of a missing folder: 404.
  `PROPFIND` of a folder without its trailing slash: 301 to the slash form.
  `PROPFIND` without `Depth`: 403.
- `MKCOL` of an existing folder: 405; below a missing parent: 409.
- An account allowed only GET, HEAD, OPTIONS and PROPFIND gets 401 for PUT
  and MKCOL; a bad password gets 401.
- hrefs are absolute paths with lowercase escapes
  (`/dav/%d0%9c%d0%be%d0%b9%20budget/a%20b%20%c3%a9.yaml`); subfolders end
  with `/`; properties use the `lp1` prefix for `DAV:`.
- Deleting a folder deletes what it holds (204).

Nextcloud 35.0.4:

- `PUT` answers with a strong `ETag` (and `OC-ETag`) equal to PROPFIND's
  `getetag` and GET's `ETag`. Tags change on every write.
- `If-None-Match: *` on an existing file, a wrong `If-Match` (PUT and
  DELETE), the `W/` form, and `If-Match` on a missing file: 412. The right
  tag: 204.
- `PUT` into a missing folder: 404. `PROPFIND` of a missing folder: 404; of
  a folder without its trailing slash: 207 (no redirect). `DELETE` of a
  missing file: 404.
- `MKCOL` of an existing folder: 405; below a missing parent: 409.
- hrefs are absolute paths with lowercase escapes
  (`/remote.php/dav/files/flat/M%d0%be%d0%b9%20budget/a%20b.yaml`).
- **PROPFIND `Depth: 1` on another user's root** (`/remote.php/dav/files/admin/`
  with `flat`'s app password) answers 207 with the folder alone, its
  `resourcetype` in a 200 `propstat` and its `getetag` in a **404**
  `propstat`, and no children. Below that root, 404. A user id in another
  case (`FLAT`) reaches the user's own files.
- `/remote.php/webdav/` (the older address) works as well.
- The web UI's texts: Files → "Files settings" → "WebDAV URL"; Personal
  settings → Security → "Devices & sessions", "App name", "Create new app
  password".
- `occ user:add-app-password --password-from-env <user>` prints an app
  password, which the integration script uses.
