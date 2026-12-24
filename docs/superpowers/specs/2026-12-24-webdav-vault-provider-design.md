# WebDAV vault provider

Date: 2026-12-24
Status: approved design (design approval delegated to the session by the
author; see the handoff "FlatPlan vault storage: synced folder, S3, WebDAV")

## Summary

A remote vault provider that is not a git host (the fifth, see section 12). A
vault of kind `webdav` lives in a folder on Nextcloud, ownCloud, a Synology
NAS or any standard WebDAV server. The user gives the folder's address, a
user name and an app password, sent with HTTP Basic authentication; the
password goes to the platform keychain.

The provider plugs into the existing `RemoteStore` contract and writes file
by file. The engine already tolerates a push that lands only part of a batch
(vault design, "Recovery after a partial, non-atomic push"), so the engine
does not change.

Three rules carry the safety:

- **The folder must prove it is the vault.** Each vault folder holds a
  hidden marker file, `.flatplan-vault-<id>`, and every listing must contain
  the marker the vault was created with. A missing folder, an unmounted disk
  behind an empty mount directory, a folder deleted and recreated, or another
  account's folder therefore fails the listing and never empties the mirror.
- **Versions are settled strong ETags.** A weak ETag, or one whose file
  changed less than two seconds before, is waited out (Nextcloud keeps a
  file's ETag when it is rewritten within the same second); writes carry
  `If-Match` or `If-None-Match: *`, and the connect check proves that the
  server honours both, in refusing and in accepting.
- **Only FlatPlan's own kinds of file are synced:** visible `.yaml` and `.md`
  files. A photo, a PDF or a Finder file in the folder is left alone and can
  never stop sync.
- **A stale batch sends nothing.** `writeBatch` lists the folder first and
  throws `RemoteConflict` before any request when an expected version is
  stale.

The code is pure Dart over `http` and the existing pinned-certificate client,
so it runs unchanged on Android and iOS. The one new direct dependency is
`xml` (pure Dart, already in the lock file as a transitive dependency).

## Goals

- A "WebDAV / Nextcloud" vault kind with the other providers' guarantees: a
  write based on a stale version is refused, and a listing is complete or an
  error, never a false empty folder.
- One code path for Nextcloud, ownCloud, Synology and plain servers such as
  Apache `mod_dav`.
- A connect form that says where Nextcloud users find the address and create
  an app password, and that refuses a server which would not protect the
  data.
- Self-signed certificates through the existing fingerprint pin.
- Unit tests over a scripted fake server, and an opt-in Docker integration
  target against real Nextcloud and Apache.

## Non-goals

- Merging expenses (handoff: separate work).
- WebDAV locks (`LOCK`/`UNLOCK`); see "Approaches considered".
- Subfolders of the vault folder. As for every provider, a vault is the files
  directly in one folder.
- OAuth, Nextcloud Login Flow v2, or any server-specific API.
- Synology, ownCloud and servers behind a public CA are not tested here; the
  PR lists them as untested.

## Anti-goals

- Reading a 404, an empty answer, or an answer that cannot be parsed as an
  empty folder.
- Writing without a precondition, or retrying a 412 without one.
- Following a redirect.
- A "skip certificate verification" switch.
- Merging, renaming or deleting a user's file to settle a conflict.

## Decisions

Each takes the option that cannot lose data. The mechanisms are in sections
3 and 4.

| Question | Decision | Why |
|---|---|---|
| Is the folder still the vault? | **A marker file, `.flatplan-vault-<16 hex>`**, made or adopted at connect, named in the settings, required in every listing. | An empty, well-formed listing (unmounted disk, recreated folder, another account's folder) would make the engine delete the mirror, and could later overwrite an edit (review finding). |
| Version | **The ETag as the server lists it, once settled.** A weak tag, or the tag of a file whose `getlastmodified` is less than two seconds before the listing's `Date`, is listed again after a wait; one still unsettled is handed out with `W/`, and a write to such a file is refused with a problem of its own. A put's version is read back once the write is a settle delay old. | Apache marks a tag weak for the second after a change. Nextcloud gives no such sign but keeps a file's tag when it is rewritten within the same second (found by the integration run, section 12), so a tag names one content only once the second of its file's last change is over. |
| Absent ETag on a file | **An error** (`WebDavVersionMissing`). | Without a version neither a remote change nor a stale write can be seen. |
| Upload without an ETag | **Fetch with GET; adopt the tag only when the body equals what was written and the tag is strong.** Otherwise no version. | Binds the tag to the content. A tag adopted from a PROPFIND could belong to another device's write. |
| Server that ignores, or never satisfies, preconditions | **Refused at connect** by a probe of refusals and acceptances. | Ignoring them loses data; never satisfying them makes every update a conflict. |
| Which files sync | **Visible files ending in `.yaml` or `.md`**, in both directions. Everything else in the folder (hidden files, photos, PDFs) is left alone. | FlatPlan writes only period `.yaml` files, `current_stats.md` and `.conflict-` copies of them. A binary file in the list would stop every pull; macOS leaves `.DS_Store` and `._*` on shares. The marker and the probe files are hidden. |
| A synced file the vault cannot hold (not UTF-8, over 4 MiB, a name the mirror refuses) | **An error naming the file** (`WebDavFileUnusable`); the connect check applies the same rules. | Skipping it silently would hide the user's data; mirroring a lossy copy could write it back. |
| The marker is gone | **"Use this folder for this vault"** in the vault's settings: a new marker, and a journal reset that makes the next sync compare every file by content. | Losing a hidden file is easy (a tidy-up, a restore). Creating a new vault would throw away the changes not yet synced. |
| Missing folder | **An error** once the vault exists; the connect form offers to create one level. | Handoff rule. One level only, so a typo cannot create a tree. |
| Editable after creation | **Name; user name with password; trusted certificate; the marker, through "Use this folder for this vault".** The address is fixed. | A new account must find the vault's marker, so it cannot silently point the vault at another folder. |
| `http://` | **Allowed**, with the Gitea form's helper text. | Handoff rule. |
| Kind label | **"WebDAV / Nextcloud"**, the same in every language. | Most owners of such a server know it as Nextcloud. |
| Code shared with S3 | **None new.** New names start with `WebDav`. | Handoff rule; the prefix keeps the parallel PRs from defining the same names. |

## Approaches considered

1. **Plain WebDAV with conditional requests and a marker file (chosen).**
   PROPFIND `Depth: 1` lists, GET reads, PUT and DELETE write with
   preconditions.
2. **`LOCK` around each push.** Rejected: a device that dies mid-push blocks
   the others until the lock times out, servers and proxies handle locks
   unevenly, and lock tokens would have to survive app restarts. It would
   close the server-side race in section 10, which is the price of rejecting
   it.
3. **Server-specific identity** (Nextcloud's `oc:fileid`, OCS). Rejected:
   it splits the code by server and leaves Apache and Synology unguarded. The
   marker works everywhere.

## 1. Vault location and secrets

`VaultLocation.remote(kind: 'webdav', settings: {...}, secretNames:
['password'])`. Settings, all non-secret:

| key | example | notes |
|---|---|---|
| `url` | `https://cloud.example.com/remote.php/dav/files/alice/Budget/` | the folder, normalised; always ends with `/` |
| `username` | `alice` | the login sent with Basic authentication |
| `marker` | `.flatplan-vault-3f9a0c41d2b7e855` | the marker file this vault requires |
| `cert_fingerprint` | `AB:CD:…` | as for the git providers; absent with the system trust store |

`WebDavSettings` (`sync/webdav/webdav_settings.dart`): `fromSettings`,
`toSettings`, `copyWith`, `folderUri`, `fileUri(name)`, `host`,
`locationLine`, `suggestedName`, and the static `normalizeUrl`.

`normalizeUrl(raw)` returns the canonical folder URL or throws
`FormatException`:

1. Trim. `dav://` becomes `http://`, `davs://` becomes `https://`; no scheme
   means `https://`. Any other scheme is refused, and so is a scheme without
   `//` (`mailto:alice@nas`); `nas.local:8443` is a host and a port.
2. The user info (`alice:secret@`) is dropped, so a password pasted into the
   address never reaches `vaults.json`. A `?` or `#` before the path is
   refused first. The host must be ASCII (an international name is typed in
   its `xn--` form; a space, a tab or `ü` would be percent-encoded into a
   name no lookup finds), and the port 1 to 65535.
3. In the path, `?` and `#` are literal characters (`Budget #1` is a folder
   name; a folder address has no query), and a `%` not followed by two hex
   digits is a literal `%`.
4. The path is rebuilt from its decoded segments, without empty ones, plus a
   trailing `/`. An escape that does not decode to UTF-8 (`%ff`) is refused,
   and so is a `.` or `..` segment. No reachable host is refused.

So `My Budget`, `My%20Budget` and `My%20Budget/` give the same URL. A file
URL is the folder URL plus the name as one encoded segment
(`Uri.encodeComponent`).

Location line: `<host> · <path>`, the decoded path without slashes at the
ends. A leading `remote.php/dav/files/<user>/` or `remote.php/webdav/`
(Nextcloud and ownCloud user roots) is left out when something follows it:
`cloud.example.com · Budget`. With nothing after it, the whole path shows.
The suggested name is the last decoded segment.

Secrets reuse `SecureVaultSecrets`: password first, registry entry second.

## 2. `WebDavApi`

`sync/webdav/webdav_api.dart`. Every request sends `Authorization: Basic
base64(utf8("user:password"))` and `Accept-Encoding: identity` (a
compressing proxy may rewrite a tag), never follows a redirect, and has one
30-second deadline. At the deadline the request is aborted
(`http.AbortableRequest`) and the call fails as a timeout. Aborting closes
only the client side: a PUT the server had already read may still be
written, and the next pull settles that by content.

| method | request | answer |
|---|---|---|
| `list(folder)` | `PROPFIND`, `Depth: 1` | `DavListing`: the folder's entry and its direct children |
| `stat(uri)` | `PROPFIND`, `Depth: 0` | one `DavEntry` |
| `get(file)` | `GET` | the bytes and the `ETag` header |
| `put(file, content, {ifMatch, ifNoneMatch})` | `PUT`, `Content-Type: application/octet-stream` | the `ETag` header, if any |
| `delete(file, {ifMatch})` | `DELETE` | — |
| `mkcol(folder)` | `MKCOL` | — |

The PROPFIND body asks for `resourcetype`, `getetag`, `getcontentlength`
and `getlastmodified`.

### Reading a multistatus

Parsed with `package:xml` by namespace (`DAV:`), never by prefix (Apache
writes `lp1:getetag`, Nextcloud `d:getetag`). Per `response`:

- `href` is resolved against the request URL (absolute URL, absolute path or
  relative reference), and only the path is kept, decoded per segment.
  Servers send lowercase escapes (`%d0%be`). A malformed escape is an
  unexpected answer.
- Properties come from the `propstat` with status 200; one in a 404
  `propstat` is absent. A `response` with a `status` and no `propstat` is
  unexpected.
- A `resourcetype` holding `collection` is a folder.
- `getetag` is trimmed; a value without quotes gets them.

`list` requires exactly one entry whose decoded segments equal the folder's
(a trailing slash does not matter; Nextcloud answers a case-changed user id
with hrefs in that same case), every other entry exactly one segment below
it, and no two children with the same name. Anything else is
`RemoteUnexpectedAnswer(provider: webdav)`, as is a 207 that is not a
multistatus or a 200 instead of a 207.

### Status mapping

| answer | becomes |
|---|---|
| socket error, handshake failure, timeout | `RemoteUnreachable`, as in `GiteaApi` |
| handshake failure with a rejected certificate | `CertificateRejected` |
| 3xx | `RemoteRedirected(provider: webdav)` with the resolved `Location` |
| 401 | `RemoteAuthRejected(provider: webdav)` |
| 423, 429, 502, 503, 504 | `RemoteUnreachable(reason: busy)` (Nextcloud answers 423 while another client writes a file, 503 while external storage is away) |
| 507 | `WebDavStorageFull` |
| other non-2xx | `RemoteRequestFailed(provider: webdav, status, detail)`, `detail` being Sabre's `<s:message>` when present |

## 3. `WebDavRemoteStore`

`sync/webdav/webdav_remote_store.dart`. Names are file names directly in the
vault folder.

### Listing

`listTree()` lists with **settling**:

1. `api.list(folderUri)`. 404 → `WebDavFolderMissing`. The folder entry not a
   collection → `RemoteNotAFolder`.
2. The marker must be among the files, by its exact name, else
   `WebDavVaultMarkerMissing(marker)`.
3. Synced files are the non-collection entries whose name does not start
   with `.` and ends in `.yaml` or `.md`. Each needs an ETag (else
   `WebDavVersionMissing(name)`), a name `assertSafeName` accepts, and a
   `getcontentlength` of at most 4 MiB when the server gives one (else
   `WebDavFileUnusable(name, reason)`). Every other entry is ignored.
4. A synced file is **unsettled** when its tag is weak, or when its
   `getlastmodified` is less than two seconds before the listing's `Date`
   header (both in whole seconds; a date after `Date` counts as unsettled,
   since the clocks disagree). While one is, wait `settleDelay` (1.2 s) and
   list again, at most twice; each listing replaces the previous one whole,
   steps 1–3 included. Two waits put any listing at least two seconds past
   the change. Ignored entries never cause a wait. A tag still unsettled is
   handed out with `W/` (a weak one keeps its own), so it never equals the
   later settled tag and the file is read again then. Without both dates
   nothing can be judged and the tag is taken as listed.

Result: `name → tag` for the synced files. The marker never appears in it,
so the engine never mirrors, writes or deletes it.

`read(name)`: `api.get`. The body is decoded as strict UTF-8; failure →
`WebDavFileUnusable(name, notText)`. The version is the `ETag` header; none
is `WebDavVersionMissing(name)` (the probe refuses such servers). The
engine's baseline uses the listing's version. 404 →
`RemoteRequestFailed(404)`.

### Writing

`writeBatch(changes)`:

1. List as above (with the marker check and settling).
2. Stale check, the git stores' five cases. Any stale name →
   `RemoteConflict(stale)` and nothing is sent. A change whose current tag is
   still weak after settling → `WebDavVersionsWeak(name)`, nothing sent: an
   `If-Match` would be refused on every round, which would end as "kept
   changing". A change for a name the store does not sync (hidden, another
   extension) is not sent and gets no version; FlatPlan never makes one.
3. One request per change, in the engine's order: create → `PUT` with
   `If-None-Match: *`; update → `PUT` with `If-Match: <version without W/>`;
   delete → `DELETE` with `If-Match`.

   | answer | becomes |
   |---|---|
   | 412 | `RemoteConflict([name])` |
   | 404 on DELETE | `RemoteConflict([name])` |
   | 404 or 409 on PUT | `WebDavFolderMissing` (a PUT with a precondition on a missing file answers 412 on both servers) |
   | 401, 403, 405 on PUT or DELETE | `WebDavWriteRefused(status)` (Apache answers 401 to an account that may only read) |

4. If the batch created a file, `stat` the marker: gone → throw
   `WebDavVaultMarkerMissing` before returning versions. A create with
   `If-None-Match: *` is the one write that succeeds in a bare mount point,
   so this catches a disk unmounted between the listing and the batch.
5. A put's new version is never the `ETag` of its answer, which is given in
   the very second of the write. After all requests, wait `settleDelay`,
   then fetch every put file with GET: any write after that GET falls in a
   later second than ours and changes the tag, whatever the server's clock
   says. If any tag is weak, wait `settleDelay` once more and fetch those
   again. Equal body and a strong tag other than the one the write replaced
   → that tag; anything else → no version: another body (someone wrote in
   between, maybe under the same tag), a tag still weak, the replaced tag
   itself (the server kept it, so other devices would never see the change),
   or a failed GET. A failed GET never fails the batch.

With no version back, the engine keeps the name dirty and forgets its
baseline, so the next pull reads the file and settles it by content (pull
step 3). Keeping the old baseline would not do: when the server kept the
replaced tag, the pull would match it, skip the read, and the next push
would overwrite, unseen, a write another client made under that tag.

Requests that landed before a later one failed stay landed; the next pull
adopts them by content. Two side effects follow when the user changes such a
file before that pull: the pull sees remote ≠ local and keeps the remote
copy (the user's own earlier save) as a `.conflict-` file; and a file the
user deleted there comes back from the server. Nothing is lost. The status
line shows "1 change pending" until the next trigger.

Registration: `webDavStoreFactory` in `sync/webdav/webdav_provider.dart`,
under `webdav` in `remoteStoreRegistryProvider`, after GitHub. Opening a
vault makes no request.

## 4. Connect flow

### Probe

`probeWebDavWrites(api, folderUri)` (`sync/webdav/webdav_probe.dart`), used
by the controller and the integration tests. Two hidden files in the vault
folder, `.flatplan-check-<8 hex>-a` and `-b`, which the store never syncs:

1. `PUT a` and `PUT b`, each with `If-None-Match: *`. 401, 403, 405 →
   `readOnly`.
2. `PUT a` with `If-None-Match: *` → must be 412, else `ignoresIfNoneMatch`.
3. `PROPFIND Depth: 1`, looking at the two probe files only: both listed
   (else `hidesDotFiles`), both with a tag (`noVersions`); while a tag is
   weak, wait `settleDelay` and list again, at most twice, then
   `weakVersions`. When step 1's answer for `a` carried a strong tag, it must
   equal the listed one (`tagsDiffer`).
4. After that settled listing, so the server judges by strong tags: `PUT a`
   with `If-Match: "flatplan-never"` and `DELETE b` with the same → must be
   412, else `ignoresIfMatch`.
5. `GET a` → its tag must equal the listed one (`tagsDiffer`).
6. `PUT a` with `If-Match: <a's tag>` and `DELETE b` with `If-Match: <b's
   tag>` → must both succeed (`refusesCurrentVersion`).
7. Always, last, on every path: `DELETE a` and `DELETE b` without a
   precondition; 404 counts as gone. A file that stays is reported by name
   as a warning; it never blocks saving.

Each connect leaves the two files in a Nextcloud trash bin.

### Controller

`WebDavConnectController` (`providers/webdav_connect_controller.dart`), a
`ChangeNotifier` built with an API factory from `webDavApiFactoryProvider`,
with the Gitea controller's guards: a sequence number per address change,
and `_run` dropping answers that belong to a superseded action. Its own
`webDavConnectProblemOf` maps a 401 to `ConnectWebDavCredentialsRejected`
on every path (the shared `connectProblemOf` would say "token"). Steps
(shared `ConnectStep`): `token` (sign in) and `target` (folder and name).
The folder state is the controller's own `WebDavFolderState`, rendered by
the WebDAV form: the shared `FolderCheck.missing` says "it will be created
on first sync", the opposite of the rule here.

`connect(url, user, password)`:

1. An empty field → `ConnectWebDavFieldMissing(field)`; an address
   `normalizeUrl` refuses → `ConnectWebDavAddressInvalid`.
2. `api.stat(folder)`:
   - `CertificateRejected` → offered for trust; "Trust" reruns `connect`.
   - 401 → `ConnectWebDavCredentialsRejected`.
   - 404 → step `target`, state `missing`, with "Create folder".
   - 3xx → `ConnectWebDavRedirects(location)`; "Use this address" only when
     the host is unchanged, so one click never sends the password elsewhere.
     A 3xx without `Location` → `ConnectWebDavNotWebDav`.
   - 405, a 200, or no multistatus → `ConnectWebDavNotWebDav(address)`.
   - Not a collection → `RemoteNotAFolder` (through `ConnectRemoteFailed`).
3. The probe. `readOnly` → `ConnectWebDavReadOnly`; the other outcomes →
   `ConnectWebDavUnsafe(reason)`; a leftover file → `probeLeftover`, a
   warning.
4. **Marker.** List the folder. If it holds files named `.flatplan-vault-`
   plus 16 hex digits, adopt the first by name. Else `PUT` a new one with
   `If-None-Match: *` and a two-line text saying what the file is, list
   again, and adopt the first marker by name: when that is not the one just
   made (another device connected at the same moment), delete the one just
   made. A marker that the second listing does not show →
   `ConnectWebDavUnsafe(hidesDotFiles)`.
5. `listTree()` of a `WebDavRemoteStore` built for the result, so the
   wizard applies the store's own rules and cannot save a vault that fails
   its first sync; a problem shows as `ConnectRemoteFailed`. State from its
   names: period files (count, first, last), other synced files (count), or
   empty.
6. Step `target`; the password counts as verified; the name is suggested
   from the folder.

`createFolder()`: `MKCOL`. 201 → steps 3–6. 405 (it exists) → steps 2–6.
409 → `ConnectWebDavParentMissing(parent)`. 401, 403 →
`ConnectWebDavReadOnly`.

Edit form:

- `verifyReplacementCredentials(user, password)` runs `stat` and a listing
  that must hold the stored marker before anything is written (else
  `ConnectWebDavMarkerMissing`, with "Use this folder for this vault"
  offered), then the probe. A missing folder is an error there.
- `fetchCurrentCertificate(storedPassword)` runs `stat` only.
- `checkFolder(password)` lists the folder and says whether it holds the
  stored marker, with what it holds.
- `useFolder()` ("Use this folder for this vault", offered only when the
  marker is missing) runs the probe, makes a new marker as in step 4, and
  checks the folder as in step 5. Saving then first resets the vault's
  journal and only then stores the new marker: the baseline is cleared and
  every mirror file is marked dirty, in the open engine's journal under its
  lock when the vault is open, in `sync.json` otherwise. The next pull then
  deletes nothing from the mirror (the baseline is empty) and compares every
  file by content: equal files are adopted, differing ones keep both
  versions, files only on one side are copied to the other. The order
  matters: a new marker with the old baseline would let an empty folder
  delete the mirror.

`canSave`: a verified password, a folder that passed the probe and has a
marker, step `target`.

### Form

`WebDavVaultForm` (`views/webdav_vault_form.dart`), kind descriptor
`webDavVaultKind` (label "WebDAV / Nextcloud", icon
`Icons.cloud_sync_rounded`). Create mode is a two-step wizard ("Sign in",
"Vault"); edit mode shows everything.

```
Folder address [ https://cloud.example.com/remote.php/dav/files/alice/Budget ]
               http:// is allowed for internal servers.
               ▸ Where to find the address
User name      [ alice ]
App password   [ •••••••••••• ]  [Connect]
               ▸ How to create an app password
───────────────
✓ cloud.example.com · Budget · signed in
3 period files found          2026-01-january … 2026-03-march
   or: This folder does not exist yet.   [Create folder]
Name    [ Budget ]                                    [Create vault]
```

The help texts name Nextcloud 35.0.4's own labels (appendix).

## 5. Problems and texts

New `SyncProblem`s, appended to `sync_problem.dart`:

| class | JSON kind | fields | needs attention |
|---|---|---|---|
| `WebDavFolderMissing` | `webdav_folder_missing` | `folder` | no (a remounted disk fixes it) |
| `WebDavVaultMarkerMissing` | `webdav_vault_marker_missing` | `marker` | yes |
| `WebDavVersionMissing` | `webdav_version_missing` | `name` | yes |
| `WebDavVersionsWeak` | `webdav_versions_weak` | `name` | no (often a server clock behind; it may pass) |
| `WebDavFileUnusable` | `webdav_file_unusable` | `name`, `reason` (`notText`, `tooLarge`, `badName`) | yes (sync stops until the file is moved) |
| `WebDavWriteRefused` | `webdav_write_refused` | `status` | yes |
| `WebDavStorageFull` | `webdav_storage_full` | — | no |

`RemoteProvider` gains `webdav` after `github`. The existing `select`
messages fall back to `other` ("The server …"), which fits, except the
"token" wordings: a WebDAV `RemoteAuthRejected` renders with its own key.
Adding a `webdav` case to an existing `select` would be a select-case
mismatch in every translation, which `tool/l10n/check.dart` fails on.

New `ConnectProblem`s: `ConnectWebDavFieldMissing(field)`,
`ConnectWebDavAddressInvalid`, `ConnectWebDavCredentialsRejected`,
`ConnectWebDavNotWebDav(address)`, `ConnectWebDavRedirects(location)`,
`ConnectWebDavReadOnly`, `ConnectWebDavUnsafe(reason)`,
`ConnectWebDavParentMissing(parent)`, `ConnectWebDavMarkerMissing`.

Every new text is a new key in `app_en.arb`; no existing key changes. The
WebDAV form uses none of the token-worded form keys.

| key | English |
|---|---|
| `syncProblemWebDavAuthRejected` | The server rejected the user name or app password. Replace them in the vault settings. |
| `syncProblemWebDavFolderMissing` | The folder {folder} is not on the server. If it is on a disk that is not mounted, mount the disk. |
| `syncProblemWebDavMarkerMissing` | The folder no longer holds this vault's marker file {marker}. If the folder is on a disk that is not mounted, mount the disk. Otherwise, open the vault's settings and check the folder; do not remove the vault, it holds the changes not yet synced. |
| `syncProblemWebDavVersionsWeak` | The server keeps giving a weak version for {name}, often because its clock is behind. FlatPlan will try again later. |
| `syncProblemWebDavVersionMissing` | The server gave no version (ETag) for {name}, so FlatPlan cannot sync it safely. |
| `syncProblemWebDavFileUnusable` | {reason, select, notText{{name} is not a text file. Move it out of the vault folder.} tooLarge{{name} is larger than 4 MB. Move it out of the vault folder.} other{FlatPlan cannot store a file named {name}. Rename it on the server.}} |
| `syncProblemWebDavWriteRefused` | The server refused to change files in this folder (HTTP {status}). Check that the account may write there. |
| `syncProblemWebDavStorageFull` | The server has no space left for this folder. |
| `connectWebDavAddressMissing` | Enter the folder address first. |
| `connectWebDavUserMissing` | Enter the user name. |
| `connectWebDavPasswordMissing` | Enter the app password. |
| `connectWebDavAddressInvalid` | This is not a folder address. Start it with https:// and the server's name. |
| `connectWebDavCredentialsRejected` | The server rejected this user name or app password. Check them and try again. |
| `connectWebDavNotWebDav` | No WebDAV folder answers at {address}. Check the address. |
| `connectWebDavRedirects` | This address redirects to {location}. |
| `connectWebDavUseAddress` | Use this address |
| `connectWebDavReadOnly` | This account can read the folder but not change files in it. |
| `connectWebDavUnsafe` | {reason, select, ignoresIfNoneMatch{…} ignoresIfMatch{…} hidesDotFiles{…} noVersions{…} weakVersions{…} tagsDiffer{…} other{…}}: one sentence per reason, each ending "FlatPlan cannot sync with this server safely." |
| `connectWebDavParentMissing` | The folder {parent} does not exist either. Check the address. |
| `connectWebDavMarkerMissing` | This folder does not hold this vault's marker file. Use the account the vault was created with. |
| `webDavFormProbeLeftover` | FlatPlan could not remove its test file {name}. You can delete it. |
| `webDavFolderPeriodFiles` | {count, plural, …} period files found |
| `webDavFolderOtherFiles` | {count, plural, …} other FlatPlan files, which will be synced too |
| `webDavFormCheckFolder`, `webDavFormMarkerFound`, `webDavFormMarkerMissing` | Check folder · The folder holds this vault's marker file. · The folder does not hold this vault's marker file. |
| `webDavFormUseFolder`, `webDavFormUseFolderHint`, `webDavFormFolderTaken` | Use this folder for this vault · FlatPlan will compare every file of this vault with this folder: files on one side only are copied to the other, and where the two differ both versions are kept. · Saving makes this folder the vault's folder again. |
| `webDavFolderEmpty` | This folder is empty. |
| `webDavFolderMissing` | This folder does not exist yet. |
| `webDavFormCreateFolder` | Create folder |
| `webDavFormAddress`, `webDavFormUserName`, `webDavFormPassword` | Folder address · User name · App password |
| `webDavFormAddressHelpTitle`, `webDavFormAddressHelp` | Where to find the address · In Nextcloud, open Files and choose Files settings at the bottom left. Copy the WebDAV URL and add the folder's name to its end, for example …/remote.php/dav/files/alice/Budget. On other servers, use the folder's full WebDAV address. |
| `webDavFormPasswordHelpTitle`, `webDavFormPasswordHelp` | How to create an app password · In Nextcloud, open Personal settings, then Security, then Devices & sessions. Enter an app name and choose Create new app password; use the login and password it shows. On other servers, use your password or an app password if the server offers one. |
| `webDavFormStepSignIn`, `webDavFormStepVault` | Sign in · Vault |
| `webDavFormSignedIn` | signed in |
| `webDavFormPasswordStored`, `webDavFormReplacePassword`, `webDavFormPasswordUnreadable` | The app password is stored. · Replace password · The stored password could not be read: {detail} |
| `webDavFormChangeLocationHint` | To use a different folder, create a new vault. |

The plural and select keys are spelled out in the plan.

## 6. Unit tests

All with fakes, no network.

- `WebDavSettings`: round trip; normalisation (scheme default, `dav`/`davs`,
  user info dropped, spaces, raw and encoded Cyrillic, `#`, `?`, `%`, `+`,
  trailing slashes, `%ff` refused); file URLs for names with a space, `#`,
  `?`, `%`, `+` and Cyrillic; location line with and without a user-root
  prefix, and with only the prefix; suggested name.
- `WebDavApi` over `MockClient`: Basic header with UTF-8 credentials,
  `Depth`, `Accept-Encoding`, body; redirects not followed; Nextcloud and
  Apache multistatus samples (prefixes, lowercase escapes, absolute and
  relative hrefs, a property in a 404 propstat, a response with a status and
  no propstat); malformed XML; 200 instead of 207; an href outside the
  folder; a missing folder entry; a duplicate name; a malformed escape; every
  status mapping; a timeout that aborts.
- `WebDavRemoteStore` over `FakeWebDav`, a scripted server with an Apache
  flavour (no ETag on PUT, weak tags for a second, 409 for a missing parent,
  401 for a read-only account) and a Nextcloud flavour (strong ETag on PUT,
  404 for a missing parent, the empty answer for another user's root):
  marker required; only visible `.yaml` and `.md` files synced; collections
  skipped; weak tags settled and, still weak, kept with `W/`; with the
  fake's clock, a file changed less than two seconds before the listing
  listed again, one that stays fresh handed out with `W/`, one dated in the
  server's future fresh; a write to a file still weak refused unsent;
  unusable files; the five stale cases with no request sent; preconditions
  sent; 412, 404, 409 and refusal mapping; the marker checked after a
  create; versions from the read-back GET a settle delay after the write,
  and none when the GET shows another body (also under the same tag, with
  the fake keeping a tag within its second, as Nextcloud does), stays weak,
  shows the replaced tag, or fails; a partial batch.
- Engine scenarios over `FakeWebDav`, as `gitea_engine_test.dart`: first
  pull; push; remote edit; conflict copy; remote delete; a partial push
  healed by the next pull; a partial push followed by an edit of a file that
  landed (a `.conflict-` copy of the user's own earlier save, nothing lost);
  **an emptied folder without the marker keeps the mirror, and an edit made
  meanwhile stays dirty**; a missing folder keeps the mirror; after "use
  this folder" on an empty folder, nothing is deleted and every file is
  pushed again; on a server that keeps a tag within its second, an edit
  pushed right after the first push reaches the other device, and another
  client's write in the second of a push is kept as well as the push.
- Probe: each outcome (`hidesDotFiles` included, and a PUT tag that differs
  from the listed one); cleanup on every path; a leftover reported.
- Controller: happy path with a new marker and with an adopted one; two
  devices connecting at once (both markers made, the second one deleted);
  certificate offer and trust; each missing field;
  invalid address; 401 on every path; redirect, with "Use this address" only
  for the same host; not WebDAV; missing folder then create; parent missing;
  read-only; each unsafe reason; leftover warning; other files counted; an
  unusable file shown; edit form with another user (marker missing, nothing
  written), trust again, check folder, use this folder; stale answers
  dropped.
- The journal reset: an open vault's journal under its lock, a closed
  vault's `sync.json`, both leaving an empty baseline and every mirror file
  dirty.
- Widgets: the kind listed; steps in order; create folder; trust dialog;
  edit form's read-only location and "Replace password".
- `sync_problem_test`, `sync_texts_test`, `connect_texts_test`: the new
  problems round-trip and render; the WebDAV rejection wording.
- `translated_layout_test`: a stop on the WebDAV form.

Existing tests pinned to the provider set change with this PR: the
exhaustive switch in `test/helpers/unexpected_answer.dart`; the problem
counts in `sync_texts_test.dart` and `sync_problem_test.dart`; the
per-provider check there, which exempts `webdav` for
`RemoteRepositoryChanged` and `RemotePushRefused` (WebDAV never throws
them, and their `other` wording speaks of repositories and tokens); the kind
lists in the three `*_vault_form_test.dart` files; and
`tool/l10n/allowlist.txt` (protocol words and the label).

## 7. Integration target

`tool/integration/run.sh` gains the targets `nextcloud` and `apache` (kind
`webdav`), and `webdav` for both. Opt-in like GitLab, part of `all`.

| target | image | port | DAV root | users |
|---|---|---|---|---|
| `nextcloud` | `nextcloud:35.0.4-apache` | 9543 | `/remote.php/dav/files/flat` | `flat` (app password from `occ user:add-app-password`), `other` (for the foreign-root test) |
| `apache` | `httpd:2.4.72` | 9544 | `/dav` | `flat` (read and write), `reader` (read only), in an `htpasswd` file |

- HTTPS with the run's certificate: Nextcloud's image enables `mod_ssl` and
  its `default-ssl` site, with the certificate mounted at the snakeoil paths
  that site names; Apache runs from a mounted `httpd.conf` (in
  `tool/integration/webdav/`). Both were run this way on 2026-12-24.
- Ready checks: Nextcloud `/status.php`, Apache `/` (an unauthenticated 200
  page). The script's kind-keyed helpers become target-keyed for these two.
- `servers.json`: `base_url` is the DAV root, `username` and `password` the
  `flat` credentials, `token` empty; `read_only_username` and
  `read_only_password` for Apache's `reader`; `other_username` for Nextcloud.
  Every variable the script reads is set for every target, so `set -u`
  holds.
- The git-shaped `store_contract.dart` (branch, head, a missing folder that
  is empty) does not apply. The WebDAV tests have their own, and
  `tool/integration/README.md` says so.

Tests (`test/integration/webdav_*_test.dart`, tagged `integration`, skipped
without the servers file): an empty folder lists empty; a folder without
the marker, a missing folder and a file are errors; multi-byte round trip in
a folder named with a space and Cyrillic, of files named with a space, `#`,
`?`, `%`, `+` and Cyrillic; versions equal the listing; stale
put and delete are conflicts that change nothing; a stale `If-Match` and a
create over an existing file sent straight to the server are conflicts; a
120-file folder lists completely; subfolders and hidden files are ignored; a
quick second write of one file succeeds; on Nextcloud, another user's root
is an error. The probe passes on both and finds Apache's `reader`
read-only. The connect controller end to end; the certificate pin; two
engines on one folder (a push from A reaches B; concurrent edits give the
newest-wins result and a `.conflict-` copy).

## 8. Documentation

`AGENTS.md`; `doc/01_storage_models.md`, `doc/02_architecture.md`,
`doc/05_implementation_plan.md` (7.4 WebDAV); `README.md`; `PRIVACY.md` (a
WebDAV vault sends period files only to the configured server, the password
sits in the keychain, the user name and address in the vault list, and the
vault writes a marker file into the folder); `CHANGELOG.md`;
`tool/integration/README.md`.

## 9. File map

New:

```
lib/src/sync/webdav/webdav_settings.dart
lib/src/sync/webdav/webdav_api.dart            DavEntry, DavListing, WebDavApi
lib/src/sync/webdav/webdav_remote_store.dart
lib/src/sync/webdav/webdav_probe.dart
lib/src/sync/webdav/webdav_provider.dart
lib/src/providers/webdav_connect_controller.dart (+ .g.dart)
lib/src/views/webdav_vault_form.dart
test/sync/webdav/fake_webdav.dart
test/sync/webdav/*_test.dart
test/webdav_connect_controller_test.dart
test/webdav_vault_form_test.dart
test/integration/webdav_*_test.dart, test/integration/support/webdav_admin.dart
tool/integration/webdav/httpd.conf
```

Changed, additively (shared with the S3 stream, appended after the GitHub
entries): `sync_problem.dart`, `connect_problem.dart`, `sync_texts.dart`,
`connect_texts.dart`, `vault_kinds.dart`, `open_vault_provider.dart`,
`app_en.arb` and the generated localizations, `allowlist.txt`,
`tool/integration/{run.sh,compose.yaml,README.md}`,
`test/integration/support/servers.dart`, `test/translated_layout_test.dart`,
`pubspec.yaml` (`xml`), the tests listed at the end of section 6, and the
docs of section 8.

Also changed, as a fix of an older bug that this provider makes likelier:
`lib/src/sync/sync_scheduler.dart` (`whenIdle`) and
`lib/src/providers/vaults_provider.dart` (section 10).

New for the journal reset: `lib/src/sync/sync_reset.dart`.

## 10. Remaining gaps

- **Not atomic across files.** Another device can see half a push for a
  moment; the engine heals it (section 3).
- **Server-side check-then-write.** `mod_dav_fs` evaluates a precondition and
  then writes, with no lock between, so two PUTs that overlap while the
  later one uploads can both pass. The likely case is two devices creating
  next month's file at the same moment. On Apache the earlier device's
  verifying GET comes after the settle wait; when the later write landed by
  then (within about 1.3 s), it sees the other body and leaves the file to
  the engine's content comparison, which keeps both versions. A later
  landing, or a server that answers a PUT with an ETag and does not lock,
  leaves the earlier device with the tag of a write that was overwritten.
  Nextcloud locks files while it writes them. Only `LOCK` would close it
  everywhere (rejected above).
- **Coarse file times.** Apache's tag is size plus modification time, and
  settling waits out its one weak second. Nextcloud keeps a file's tag while
  its modification time, in whole seconds, is unchanged. Settling (two
  seconds for a listing, a settle delay after a write) covers both. A file
  system whose time ticks more coarsely than that (FAT, two seconds) can
  still give two writes in one tick the same tag.
- **Clocks the store cannot judge.** A listing is judged by the server's own
  `Date` against `getlastmodified`. A server that sends neither is trusted
  as listed. A server whose files are dated in its own future (external
  storage with a clock ahead) keeps them unsettled until that time passes:
  pulls read them again, and an update to one waits
  (`WebDavVersionsWeak`). A client that sets a file's time explicitly (the
  Nextcloud desktop client's `X-OC-Mtime`) to the time it already had can
  keep its tag across a change; FlatPlan cannot see that.
- **A deleted marker** stops the vault until the user mounts the disk or
  chooses "Use this folder for this vault"; the changes not yet synced stay
  in the vault meanwhile.
- **Dot-files.** The marker and the probe need a server that stores and
  lists files whose names start with `.`; one that hides them is refused at
  connect (`hidesDotFiles`). Synology is untested here.
- **Removing a vault while it syncs** (an older bug, fixed here): removing
  a vault waited at most 5 s for its sync and then deleted the mirror, so a
  push still running could read the missing files as deletions and delete
  them on the server. WebDAV pushes wait longer than git pushes (settling),
  which made it likelier. `Vaults.remove` now waits for the running sync to
  end (`SyncScheduler.whenIdle`) before it deletes the mirror, also for a
  vault that is no longer the open one (`RetiringSchedulers`, see section
  12), and the engine pushes nothing from a mirror whose folder is gone.
- **Untested servers.** Synology, ownCloud, rclone, SFTPGo, servers behind a
  public CA or a proxy.

## 11. Left to the builder

- Exact names of private helpers and the fake server's knobs.
- The text of the marker file.
- How many plural forms the English keys spell.

## 12. Changes made while building

- **Same-second tags (found by the first integration run).** On Nextcloud
  35.0.4 a rewrite within the second of a file's last write kept its strong
  tag: `"v1"` and `"theirs"` written back to back answered the same
  `ETag`, and only a write two seconds later changed it. Two integration
  tests failed on it: a stale delete went through, and a second device
  never pulled an edit pushed right after the first push. The listing
  therefore treats a file changed less than two seconds before its `Date`
  as unsettled (section 3, listing step 4), and a put's version always
  comes from a read-back a settle delay after the write (writing step 5).
  Pushes take about a settle delay longer; a pull waits only for a file
  changed in the last two seconds. The probe needs no new check: the store
  copes with such servers instead of refusing them.
- `WebDavApiFactory` takes the settings and the password; the user name
  travels in the settings.
- The folder states are `missing`, `empty` and `files` (the plan's
  `periodFiles` became `files`).
- `restartSyncFromScratch` lives in `sync/sync_reset.dart`: it acts on the
  journal and the mirror, below the providers.
- The test of removing a vault while it syncs is in
  `test/open_vault_provider_test.dart`, next to the other registry tests.
- A redirect is offered as "Use this address" only to the same host, with
  the same scheme and port or from `http` to `https`, judged on the
  normalised address, which is also the one shown and used. `?` and `#` in
  the authority are refused before the user info is stripped, so the
  address judged is the address connected to.
- The connect controller works on a snapshot of the settings for each
  action and drops the answer of an action the form has moved past, so a
  slow answer for an old address never lands on a new one.

Changed after the review of the whole branch:

- **Schedulers outlive the open vault.** A vault switch or any registry
  change disposes `openVaultProvider`, whose scheduler then went on with
  its farewell push where nothing could reach it: removing that vault, or
  resetting its journal from the edit form, did not wait for it, so the
  push could read a deleted mirror as deletions, or save its old journal
  over the reset. `RetiringSchedulers` (`sync/retiring_schedulers.dart`,
  `retiringSchedulersProvider`) now keeps each outgoing scheduler by vault
  id until its last run is over; removing a vault, resetting its journal
  and opening it again wait for it. `VaultWorkspace.folderExists` lets the
  engine push nothing from a mirror whose folder is gone.
- **An update with no version forgets its baseline** (section 3, writing),
  in the shared engine. Creates already had none.
- **The edit form keeps the vault's address.** A redirect is only named
  there; `connect` and `useRedirectedAddress` do nothing while editing, so
  they can no longer drop the marker. "Trust again" signs in with a
  verified replacement password when there is one.
- **Hrefs keep only their path** (section 2), as this design said; the
  first build refused an href on another origin, which a proxy that ends
  TLS writes.
- **Addresses no server can have are refused** (section 1): a host that is
  not ASCII, a port out of range, a scheme without `//`.
- A probe that fails keeps the form at sign-in; the files it could not
  remove are now named there too, both of them when both were left.

- **Answers are capped while they are read** (found by the security
  review of the push): a GET reads at most 4 MiB, the file limit, and any
  other answer at most 16 MiB; an answer that declares more is refused
  before its body is read, and one that sends more is cut off once it
  passes the limit. Before, the whole body was in memory before its size
  was checked, and a file listed without `getcontentlength` was not
  checked at all, so a broken or hostile server (or anyone in the middle
  of an `http://` connection) could make the app hold any amount.

Merged after S3 (built in parallel, PR #52): WebDAV is the fifth provider
and Phase 7.5, and the second that writes file by file. The two do not
share a marker (`.flatplan-vault` for S3, `.flatplan-vault-<16 hex>` here),
a stored problem kind (`s3_…`, `webdav_…`) or a text. The waits for a
running sync (removal, reset, reopen) do not depend on the vault's kind, so
they hold for S3 vaults too. Code the two share stays for a later PR.

## Appendix: verified against live servers

Probed on 2026-12-24 with curl, against `httpd:2.4.72` (`mod_dav_fs`, Basic
authentication) and `nextcloud:35.0.4-apache` (35.0.4), both over HTTPS with
a self-signed certificate.

Apache 2.4.72:

- `PUT` answers 201 or 204 with no `ETag`.
- For about a second after a change, PROPFIND's `getetag` and GET's `ETag`
  are weak, `W/"7-6635ebb08f9a2"` (size and modification time in
  microseconds, hex); then the same value is strong. The folder's own tag
  behaves the same.
- `If-None-Match: *` on an existing file: 412. A wrong `If-Match`: 412, for
  PUT and DELETE. The right strong tag: 204, but 412 while the current tag is
  weak, and 412 for the `W/` form. `If-Match` on a missing file: 412.
- `PUT` into a missing folder: 409. `PROPFIND` of a missing folder: 404; of a
  folder without its trailing slash: 301 to the slash form; without `Depth`:
  403.
- `MKCOL` of an existing folder: 405; below a missing parent: 409.
- An account allowed only GET, HEAD, OPTIONS and PROPFIND gets 401 for PUT and
  MKCOL; a bad password gets 401.
- hrefs are absolute paths with lowercase escapes
  (`/dav/%d0%9c%d0%be%d0%b9%20budget/a%20b%20%c3%a9.yaml`); subfolders end in
  `/`; `DAV:` properties use the prefix `lp1`.

Nextcloud 35.0.4:

- `PUT` answers with a strong `ETag` (and `OC-ETag`) equal to PROPFIND's
  `getetag` and GET's `ETag`. A write changes it, except a rewrite within
  the same second as the file's last write, which keeps it even when the
  body and size change (seen by the integration run; the probe above wrote
  each file once). The file scanner reuses the cached ETag while the
  storage's modification time, in whole seconds, is unchanged.
- `If-None-Match: *` on an existing file, a wrong `If-Match` (PUT and DELETE),
  the `W/` form, and `If-Match` on a missing file: 412. The right tag: 204.
- `PUT` into a missing folder: 404. `PROPFIND` of a missing folder: 404; of a
  folder without its trailing slash: 207. `DELETE` of a missing file: 404.
- `MKCOL` of an existing folder: 405; below a missing parent: 409.
- hrefs are absolute paths with lowercase escapes
  (`/remote.php/dav/files/flat/M%d0%be%d0%b9%20budget/a%20b.yaml`).
- PROPFIND `Depth: 1` on **another user's root**
  (`/remote.php/dav/files/admin/` with `flat`'s app password) answers 207 with
  the folder alone, its `getetag` in a 404 `propstat`, and no children. Below
  that root: 404. A user id in another case (`FLAT`) reaches the user's own
  files, with hrefs in that case.
- `/remote.php/webdav/` works as well.
- Web UI texts: Files → "Files settings" → "WebDAV URL"; Personal settings →
  Security → "Devices & sessions", "App name", "Create new app password".
- `occ user:add-app-password --password-from-env <user>` prints an app
  password.

Elsewhere (source read by the design review, not run): Apache weakens a tag
in `modules/http/http_etag.c` when the request is within a second of the
file's time; `golang.org/x/net/webdav` (rclone, SFTPGo, Caddy) gives no
`getetag` for collections, which is why the folder's own tag is not
required.
