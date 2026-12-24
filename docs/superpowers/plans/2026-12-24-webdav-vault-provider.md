# WebDAV Vault Provider Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

> **As built:** where the code differs from this plan (names, a file's
> place, the same-second tag rule found by the integration run, and the
> fixes from the review of the whole branch), the design's section 12,
> "Changes made while building", records it; the items below are
> corrected to match.

**Goal:** A `webdav` vault kind: a folder on Nextcloud, ownCloud, a NAS or any
standard WebDAV server, synced file by file through the existing engine.

**Architecture:** `WebDavApi` speaks PROPFIND, GET, PUT, DELETE and MKCOL
over `http` and the existing pinned client. `WebDavRemoteStore` implements
`RemoteStore`: it requires the vault's marker file, settles weak ETags, and
sends every write with a precondition. A probe proves at connect time that
the server honours those preconditions. A connect controller and a form
follow the Gitea pattern.

**Tech Stack:** Flutter 3.50, Dart, `http` 1.6 (`AbortableRequest`), `xml`
7.2, Riverpod 3 (`riverpod_generator`), `material_ui`; Docker for the
integration targets.

**Spec:** `docs/superpowers/specs/2026-12-24-webdav-vault-provider-design.md`

## Global Constraints

- Pure Dart, no platform channel; nothing desktop-only.
- New public names start with `WebDav` / `webDav` / `Dav`; shared files
  change only by appending after the GitHub entries (the S3 stream edits the
  same files).
- No string literal in `lib/` that a person reads; every text is a key in
  `lib/l10n/app_en.arb` with an `@key` description, then `flutter gen-l10n`.
  No `app_<locale>.arb` or `translation_state.json` edit unless `flutter
  test` fails on a removed or changed key.
- Lower layers throw typed problems, never sentences; server text travels as
  a field.
- Settings keys: `url`, `username`, `marker`, `cert_fingerprint`; secret
  name `password`; kind `webdav`.
- Marker name: `.flatplan-vault-` + 16 lowercase hex. Probe names:
  `.flatplan-check-` + 8 hex + `-a` / `-b`.
- `settleDelay` 1.2 s; at most 2 extra listings; 4 MiB size limit
  (`4 * 1024 * 1024`); request deadline 30 s.
- Redirects are never followed. `Accept-Encoding: identity` on every
  request.
- Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Integration runs only as `flock /tmp/flatplan-it.lock
  tool/integration/run.sh <target>`; WebDAV ports 9543–9549.

## Review Focus

1. **A folder whose names need escaping** (space, `#`, `?`, `%`, `+`,
   Cyrillic) in the address and in file names: the same file must be found
   by PROPFIND, GET and PUT. Pinned in Task 2 (URL building) and Task 3
   (href decoding), and end to end in Task 8.
2. **A listing taken within a second of another device's write** (weak tag,
   or on Nextcloud a strong tag a rewrite in that second keeps): the store
   must not adopt it as a settled version. Pinned in Task 4 (`listTree`
   settles weak and fresh tags; still unsettled keeps `W/`; a put's version
   comes from a read-back a settle delay after the write).
3. **The vault folder emptied under the app** (unmounted disk, recreated
   folder, another account): no mirror deletion, edits stay dirty. Pinned in
   Task 4's engine scenario.
4. **A connect superseded by an address change** while a probe is running:
   the old answer must not become the connection, and the probe files must
   still be cleaned up. Pinned in Task 6.
5. **A stray Finder file, photo or PDF in the folder:** only visible
   `.yaml` and `.md` files are synced, so they never stop sync; a `.yaml`
   that is not text is named in the error. Pinned in Task 4.

---

### Task 1: Problems, texts and the provider id

**Files:**
- Modify: `lib/src/sync/sync_problem.dart` (append `webdav` to
  `RemoteProvider`; append six classes after `SyncKeptChanging`, before
  `UnknownSyncProblem`; cases in `_fromMap`)
- Modify: `lib/src/providers/connect_problem.dart` (append nine classes
  before `GitHubListHint`)
- Modify: `lib/src/components/sync_texts.dart`, `lib/src/components/connect_texts.dart`
- Modify: `lib/l10n/app_en.arb` (+ `flutter gen-l10n`), `tool/l10n/allowlist.txt`
- Modify tests: `test/helpers/unexpected_answer.dart`,
  `test/sync/sync_problem_test.dart`, `test/sync_texts_test.dart`,
  `test/connect_texts_test.dart`

**Interfaces:**
- Produces:
  - `enum RemoteProvider { gitlab, gitea, github, webdav }`
  - `enum WebDavFileProblem { notText, tooLarge, badName }`
  - `WebDavFolderMissing({required String folder})`: kind
    `webdav_folder_missing`, no attention flag
  - `WebDavVaultMarkerMissing({required String marker})`: kind
    `webdav_vault_marker_missing`, implements `RemoteNeedsAttention`
  - `WebDavVersionMissing({required String name})`: kind
    `webdav_version_missing`, attention
  - `WebDavVersionsWeak({required String name})`: kind
    `webdav_versions_weak`, no flag
  - `WebDavFileUnusable({required String name, required WebDavFileProblem reason})`:
    kind `webdav_file_unusable`, attention
  - `WebDavWriteRefused({required int status})`: kind
    `webdav_write_refused`, attention
  - `WebDavStorageFull()`: kind `webdav_storage_full`, no flag
  - `enum WebDavField { address, user, password }`
  - `enum WebDavUnsafeReason { ignoresIfNoneMatch, ignoresIfMatch, hidesDotFiles, noVersions, weakVersions, tagsDiffer, refusesCurrentVersion }`
  - `ConnectWebDavFieldMissing(WebDavField field)`,
    `ConnectWebDavAddressInvalid()`,
    `ConnectWebDavCredentialsRejected()`,
    `ConnectWebDavNotWebDav(String address)`,
    `ConnectWebDavRedirects(String location, {required bool sameHost})`,
    `ConnectWebDavReadOnly()`,
    `ConnectWebDavUnsafe(WebDavUnsafeReason reason)`,
    `ConnectWebDavParentMissing(String parent)`,
    `ConnectWebDavMarkerMissing()`
  - `syncProblemText` renders `RemoteAuthRejected(provider: webdav)` with
    `syncProblemWebDavAuthRejected`; `connectProblemText` renders every new
    `ConnectProblem`.

- [ ] **Step 1: Write the failing tests**
  - `sync_problem_test.dart`: add the six problems to `_samples` (one with
    each `WebDavFileProblem`); `'every variant has a kind of its own'`
    expects 21. Add `'WebDAV problems round-trip'` asserting `toJson()` for
    `WebDavFileUnusable(name: 'a.yaml', reason: WebDavFileProblem.notText)`
    is `{'kind': 'webdav_file_unusable', 'name': 'a.yaml', 'reason': 'notText'}`
    and that `fromJson(toJson())` equals it. Also add
    `'needsAttention for WebDAV problems'`: true for marker, version and
    write-refused; false for folder-missing, unusable and storage-full. Add
    `'a webdav_file_unusable without reason is unknown'`.
  - `sync_texts_test.dart`: `_cases` gain the six problems with their English
    sentences from spec §5, plus `RemoteAuthRejected(provider: webdav)` →
    "The server rejected the user name or app password. Replace them in the
    vault settings.", and `webdav` samples of `RemoteUnexpectedAnswer`,
    `RemoteRedirected`, `RemoteRepositoryChanged` (`missing`) and
    `RemotePushRefused`, which render the existing `other` wording. The type
    count becomes 21.
  - `connect_texts_test.dart`: one case per new `ConnectProblem` with its
    English sentence (spec §5); `ConnectWebDavRedirects` renders
    `connectWebDavRedirects`, whatever `sameHost` is.
  - `test/helpers/unexpected_answer.dart`: add the `webdav` case ("Unexpected
    answer from the server: …").

- [ ] **Step 2: Run them to see them fail**

Run: `flutter test test/sync/sync_problem_test.dart test/sync_texts_test.dart test/connect_texts_test.dart`
Expected: compile errors (`webdav`, `WebDavFolderMissing` undefined).

- [ ] **Step 3: Implement**

Add the classes and `_fromMap` cases (fields required as `_string`/`_int`/
`_enum`). Add the English keys of spec §5. The exact plural and select
forms:

```
"syncProblemWebDavFileUnusable": "{reason, select, notText{{name} is not a text file. Move it out of the vault folder.} tooLarge{{name} is larger than 4 MB. Move it out of the vault folder.} other{FlatPlan cannot store a file named {name}. Rename it on the server.}}"
"connectWebDavUnsafe": "{reason, select, ignoresIfNoneMatch{The server overwrites a file that already exists. FlatPlan cannot sync with this server safely.} ignoresIfMatch{The server ignores file versions when changing a file. FlatPlan cannot sync with this server safely.} noVersions{The server gives no file versions (ETags). FlatPlan cannot sync with this server safely.} weakVersions{The server gives only weak file versions, often because its clock is behind. FlatPlan cannot sync with this server safely.} tagsDiffer{The server gives different versions for the same file. FlatPlan cannot sync with this server safely.} other{The server refuses changes to a file at its current version. FlatPlan cannot sync with this server safely.}}"
"webDavFolderPeriodFiles": "{count, plural, =1{1 period file found} other{{count} period files found}}"
"webDavFolderOtherFiles": "{count, plural, =1{1 other file, which will be synced too} other{{count} other files, which will be synced too}}"
```

`refusesCurrentVersion` is the `other` case. The field-missing texts are
three keys (`connectWebDavAddressMissing`, `connectWebDavUserMissing`,
`connectWebDavPasswordMissing`), chosen by a switch on `WebDavField`. Add
all form keys of spec §5 now too, so Task 7 only uses them. Allowlist:
`'WebDAV / Nextcloud'`, plus whichever protocol words of Task 3 the check
flags (`'PROPFIND'`, `'MKCOL'`, `'identity'`, `'application/octet-stream'`,
`'application/xml; charset=utf-8'`).

- [ ] **Step 4: Run the tests and the l10n check**

Run: `flutter gen-l10n && flutter test test/sync/sync_problem_test.dart test/sync_texts_test.dart test/connect_texts_test.dart test/l10n_check_test.dart && dart run tool/l10n/check.dart`
Expected: PASS; check shows missing translations only, no bugs.

- [ ] **Step 5: Commit** `feat: add the WebDAV sync and connect problems`

### Task 2: `WebDavSettings`

**Files:**
- Create: `lib/src/sync/webdav/webdav_settings.dart`
- Modify: `pubspec.yaml` (`xml: ^7.2.0` under dependencies; `flutter pub get`)
- Test: `test/sync/webdav/webdav_settings_test.dart`

**Interfaces:**
- Produces: `class WebDavSettings` with `static const kind = 'webdav'`,
  `static const secretName = 'password'`, fields `String url`,
  `String username`, `String marker`, `String? certFingerprint`;
  `WebDavSettings.fromSettings(Map<String, dynamic>)`,
  `Map<String, dynamic> toSettings()`,
  `WebDavSettings copyWith({String? username, String? certFingerprint})`,
  `Uri get folderUri`, `Uri fileUri(String name)`, `String get host`,
  `String get locationLine`, `String get suggestedName`,
  `static String normalizeUrl(String raw)` (throws `FormatException`),
  `static bool isMarkerName(String name)`,
  `static const markerPrefix = '.flatplan-vault-'`.

- [ ] **Step 1: Write the failing tests** (`group('normalizeUrl')`,
  `group('fileUri')`, `group('locationLine')`, `round trip`):
  - `'cloud.example.com/remote.php/dav/files/alice/Budget'` →
    `'https://cloud.example.com/remote.php/dav/files/alice/Budget/'`
  - `'davs://nas.local/dav/b'` → `'https://nas.local/dav/b/'`;
    `'dav://nas.local/dav/b'` → `'http://nas.local/dav/b/'`;
    `'ftp://x/y'` throws
  - `'https://alice:secret@h/x'` → `'https://h/x/'`
  - `'https://h/My Budget'`, `'https://h/My%20Budget'` and
    `'https://h//My%20Budget//'` all → `'https://h/My%20Budget/'`
  - `'https://h/Budget #1'` → `'https://h/Budget%20%231/'`;
    `'https://h/a?b'` → `'https://h/a%3Fb/'`; `'https://h/50%'` →
    `'https://h/50%25/'`; `'https://h/a+b'` → `'https://h/a+b/'`
  - `'https://h/%D0%91%D1%8E%D0%B4%D0%B6%D0%B5%D1%82'` and
    `'https://h/Бюджет'` give the same URL
  - `'https://h/%ff'` throws; `'https://'` throws
  - `fileUri('a b #?%+é.yaml')` path ends with
    `/a%20b%20%23%3F%25%2B%C3%A9.yaml`
  - `locationLine`: `…/remote.php/dav/files/alice/Budget/2026/` →
    `'cloud.example.com · Budget/2026'`; `…/remote.php/webdav/Budget/` →
    `'cloud.example.com · Budget'`; `…/remote.php/dav/files/alice/` →
    `'cloud.example.com · remote.php/dav/files/alice'`; `https://h/dav/Мой%20бюджет/`
    → `'h · dav/Мой бюджет'`
  - `suggestedName` is the last decoded segment (`'Мой бюджет'`), or the
    host for a bare root
  - `toSettings` leaves out a null fingerprint; `fromSettings(toSettings())`
    equals field by field.

- [ ] **Step 2: Run it to see it fail** (`flutter test test/sync/webdav/webdav_settings_test.dart`, compile error)
- [ ] **Step 3: Implement.** Parse after a pre-pass: split off the scheme
  and authority by hand, then for the path, escape a `%` not followed by two
  hex digits as `%25`, then `?` and `#` as `%3F`/`%23`, and only then
  `Uri.parse`. Decode segments with `Uri.decodeComponent` (its
  `FormatException`/`ArgumentError` → `FormatException`). Rebuild with
  `Uri(scheme:, host:, port:, pathSegments: [...nonEmpty, ''])`.
- [ ] **Step 4: Run it to see it pass**
- [ ] **Step 5: Commit** `feat: add the WebDAV vault settings`

### Task 3: `WebDavApi`

**Files:**
- Create: `lib/src/sync/webdav/webdav_api.dart`
- Test: `test/sync/webdav/webdav_api_test.dart`,
  `test/sync/webdav/multistatus_samples.dart` (Nextcloud and Apache bodies
  as captured in the spec's appendix)

**Interfaces:**
- Consumes: `WebDavSettings.fileUri`, the problem classes of Task 1.
- Produces:
  - `class DavEntry { final List<String> segments; final bool isCollection; final String? etag; final int? length; String get name; bool get isWeak; String? get strongTag; }`.
    `etag` is the tag as listed (quotes added when missing), `W/` kept;
    `strongTag` is the tag without `W/`.
  - `class DavListing { final DavEntry folder; final List<DavEntry> children; }`
  - `class DavGet { final List<int> bytes; final String? etag; }`
  - `class WebDavApi({required http.Client client, required String username, required String password, Duration timeout = const Duration(seconds: 30), CertificateRejected? Function()? takeRejectedCertificate})`
    with `Future<DavListing> list(Uri folder)`, `Future<DavEntry> stat(Uri uri)`,
    `Future<DavGet> get(Uri file)`,
    `Future<String?> put(Uri file, List<int> body, {String? ifMatch, bool ifNoneMatch = false})`,
    `Future<void> delete(Uri file, {String? ifMatch})`,
    `Future<void> mkcol(Uri folder)`.
  - Non-2xx answers that the store maps itself come out as
    `RemoteRequestFailed(provider: webdav, status, detail)`; 3xx as
    `RemoteRedirected`; 401 as `RemoteAuthRejected(provider: webdav)`;
    423/429/502/503/504 as busy; 507 as `WebDavStorageFull`.

- [ ] **Step 1: Write the failing tests** over `MockClient`:
  - `'sends Basic credentials as UTF-8'`: user `'алиса'`, password `'p:w'`
    → header `Basic ${base64(utf8('алиса:p:w'))}`
  - `'PROPFIND asks for Depth 1, three properties and no compression'`:
    method, `Depth: 1`, `Accept-Encoding: identity`, body names
    `resourcetype`, `getetag`, `getcontentlength` in `DAV:`
  - `'never follows a redirect'`: `request.followRedirects` is false; a 301
    with `Location: /dav/b/` → `RemoteRedirected(status: 301, location: 'https://h/dav/b/')`
  - `'reads a Nextcloud listing'` and `'reads an Apache listing'` (sample
    bodies): children names decoded (`'a b é.yaml'`), the folder entry
    recognised with and without a trailing slash, a subfolder a collection,
    `etag` as sent, `length`
  - `'resolves relative and absolute-URL hrefs'`
  - `'a property in a 404 propstat is absent'`; `'a response with only a status is unexpected'`
  - `'an unquoted getetag gets quotes'`; `'a weak getetag keeps W/'`
  - unexpected answers (`RemoteUnexpectedAnswer(provider: webdav)`):
    malformed XML, a 200 instead of 207, no folder entry, an href two
    levels down or outside the folder, two children with one name, `%zz`
    in an href
  - status mapping table (spec §2), one test each; `'507 is storage full'`
  - `'put sends If-None-Match: *'`, `'put sends If-Match'`, `'put returns
    the ETag header or null'`, `'delete sends If-Match'`
  - `'a timeout aborts the request'`: a client whose `send` never completes
    and records the `AbortableRequest.abortTrigger`; with a 50 ms timeout,
    the call throws `RemoteUnreachable(reason: timeout)` and the trigger has
    completed.
- [ ] **Step 2: Run them to see them fail**
- [ ] **Step 3: Implement.** Plumbing as `GiteaApi._send`, but with
  `http.AbortableRequest(method, uri, abortTrigger: completer.future)` and a
  `Timer(timeout)` that completes the trigger; `RequestAbortedException`
  maps to timeout. Parse with `XmlDocument.parse` and
  `findAllElements('response', namespace: 'DAV:')`. Resolve each href with
  `requestUri.resolve(href)`, compare decoded `pathSegments` without empty
  ones. `detail` for `RemoteRequestFailed`: the text of a `message` element
  in `http://sabredav.org/ns`, when the body has one.
- [ ] **Step 4: Run them to see them pass**
- [ ] **Step 5: Commit** `feat: add the WebDAV API client`

### Task 4: `WebDavRemoteStore`, registration and engine scenarios

**Files:**
- Create: `lib/src/sync/webdav/webdav_remote_store.dart`,
  `lib/src/sync/webdav/webdav_provider.dart`
- Modify: `lib/src/providers/open_vault_provider.dart` (import and
  `registerWebDavProvider(registry)` after GitHub)
- Create test support: `test/sync/webdav/fake_webdav.dart`
- Test: `test/sync/webdav/webdav_remote_store_test.dart`,
  `test/sync/webdav/webdav_engine_test.dart`,
  `test/sync/webdav/webdav_provider_test.dart`; add
  `expect(registry.supports('webdav'), isTrue)` to
  `test/open_vault_provider_test.dart`

**Interfaces:**
- Consumes: `WebDavApi`, `WebDavSettings`.
- Produces:
  - `class WebDavRemoteStore implements RemoteStore` with
    `WebDavRemoteStore({required WebDavApi api, required WebDavSettings settings, Duration settleDelay = const Duration(milliseconds: 1200)})`,
    `static const maxFileBytes = 4 * 1024 * 1024`
  - `WebDavApi webDavApiFor({required WebDavSettings settings, required String username, required String password, http.Client? client})`
  - `Future<RemoteStore> webDavStoreFactory(RemoteVaultLocation, Map<String, String>)`
    (missing password → `StateError`)
  - `void registerWebDavProvider(RemoteStoreRegistry registry)`
  - `class FakeWebDav` (tests): `FakeWebDav({WebDavFlavor flavor, String root = '/dav/budget/'})`,
    `enum WebDavFlavor { apache, nextcloud }`, `http.Client get client`,
    `Map<String, String> files` (name → content, hidden files included),
    `bool folderExists`, `int weakListings` (how many listings after each
    change show the file's tag as weak), `bool readOnly`,
    `List<http.BaseRequest> requests`, `void Function(http.BaseRequest)? beforeAnswer`
    (to inject a concurrent write), `etagOf(name)`, and `answerOverride`
    (method + name → status). Apache flavour: no ETag on PUT, 409 for a
    missing parent, 401 when `readOnly`. Nextcloud flavour: strong ETag on
    PUT, 404 for a missing parent. Both answer preconditions as the
    appendix says.

- [ ] **Step 1: Write the failing store tests:**
  - `'lists .yaml and .md files with their tags and ignores hidden files,
    other kinds and folders'` (`.DS_Store`, `photo.jpg`, `notes.txt`, a
    subfolder: no GET is ever sent for them)
  - `'a listing without the marker is WebDavVaultMarkerMissing'` (folder
    empty, as an unmounted disk answers)
  - `'a missing folder is WebDavFolderMissing'`; `'a file at the folder address is RemoteNotAFolder'`
  - `'a file without an ETag is WebDavVersionMissing'`
  - `'a file over 4 MiB is WebDavFileUnusable(tooLarge)'`; `'a name the
    mirror refuses is badName'` (a child named `a\b`)
  - `'a weak tag is listed again after the settle delay'` (`weakListings: 1`
    → two PROPFINDs, strong tag returned)
  - `'a tag still weak after two retries keeps W/'` (`weakListings: 5` →
    three PROPFINDs, value starts with `W/`)
  - `'read decodes strict UTF-8'`; `'a binary file is WebDavFileUnusable(notText)'`
  - stale cases (spec §3 step 2, the git stores' five), each asserting that
    no PUT or DELETE was sent
  - `'create sends If-None-Match: *, update and delete send If-Match without W/'`
  - `'412 on put is a RemoteConflict for that name'`, `'404 on delete is a
    RemoteConflict'`, `'409 on put is WebDavFolderMissing'` (Apache),
    `'404 on put is WebDavFolderMissing'` (Nextcloud),
    `'401 on put is WebDavWriteRefused(401)'` (Apache read-only)
  - `'the version of a put is the strong tag a read-back of the same body
    gives'` and `'the read-back waits the settle delay after the last write'`
    (both flavours: the PUT's own ETag is never used, it is given in the
    second of the write)
  - `'without an ETag the version comes from a GET of the same body'`
    (Apache)
  - with the fake's clock: `'a file changed less than two seconds before
    the listing is listed again until it is older'`, `'a write another
    client overwrote within the same second, under the same tag, gives no
    version'`, `'an update the server gave the tag it replaced gives no
    version'`
  - `'a GET with another body gives no version'` (`beforeAnswer` writes
    the file between PUT and GET); `'a failed GET gives no version and the
    batch still returns'`
  - `'a GET still weak after one settle gives no version'`
  - `'an update of a file still weak is WebDavVersionsWeak, nothing sent'`
  - `'a create checks the marker afterwards'` (the marker deleted by
    `beforeAnswer` during the PUT → `WebDavVaultMarkerMissing`; a batch
    without a create sends no marker check)
  - `'a name the store does not sync is not sent and gets no version'`
  - `'requests landed before a failure stay landed'` (second PUT 500 →
    `RemoteRequestFailed`, first file on the server)
- [ ] **Step 2: Write the failing engine scenarios** (`SyncEngine` with a
  `MemoryWorkspace` mirror and `FakeWebDav`, as `gitea_engine_test.dart`
  builds it): `'first pull mirrors the folder'`, `'a push reaches the
  server'`, `'a remote edit is pulled'`, `'concurrent edits keep a conflict
  copy'`, `'a remote delete is pulled'`, `'a partial push is healed by the
  next pull'`, `'an emptied folder keeps the mirror and a pending edit'`
  (after a first sync, clear `files` including the marker, edit one file
  locally, push → failure `WebDavVaultMarkerMissing`, mirror unchanged, the
  name still dirty), `'a missing folder keeps the mirror'`, and
  `'Apache weak tags settle within one push'`, and `'a partial push, then
  an edit of a landed file, keeps a conflict copy'`.
- [ ] **Step 3: Write the failing provider tests** (as
  `gitea_provider_test.dart`): registers under `webdav`; builds a store
  without a request; missing password is a `StateError`; pins unless a
  client is given.
- [ ] **Step 4: Run them to see them fail**
- [ ] **Step 5: Implement** as spec §3. The marker is matched by exact
  name. Hidden names: `name.startsWith('.')`.
- [ ] **Step 6: Run them to see them pass**, plus `test/open_vault_provider_test.dart`
- [ ] **Step 7: Commit** `feat: sync WebDAV folders file by file`

### Task 5: Write probe

**Files:**
- Create: `lib/src/sync/webdav/webdav_probe.dart`
- Test: `test/sync/webdav/webdav_probe_test.dart`

**Interfaces:**
- Consumes: `WebDavApi`, `FakeWebDav` (with `answerOverride`).
- Produces:
  - `sealed class WebDavProbeResult` with `WebDavProbePassed`,
    `WebDavProbeReadOnly`, `WebDavProbeUnsafe(WebDavUnsafeReason reason)`;
    each carries `List<String> leftovers` (names it could not delete).
    Step order is spec §4 "Probe": the wrong-tag refusals come after the
    settled listing.
  - `Future<WebDavProbeResult> probeWebDavWrites(WebDavApi api, Uri folder, {required String id, Duration settleDelay = const Duration(milliseconds: 1200)})`
    where `id` is the 8 hex digits. Throws only what the API throws for
    reasons other than a probe outcome (unreachable, auth, certificate).

- [ ] **Step 1: Write the failing tests:** `'passes on an Apache-like
  server'`, `'passes on a Nextcloud-like server'`, `'read-only'` (401 on
  the first PUT), one test per unsafe reason (each made with
  `answerOverride`, for example 201 for the second create →
  `ignoresIfNoneMatch`; GET returning another tag → `tagsDiffer`;
  `weakListings: 99` → `weakVersions`; 412 on the right `If-Match` →
  `refusesCurrentVersion`; dot-files not listed → `hidesDotFiles`; a PUT
  answer tag unlike the listed one → `tagsDiffer`; `'the wrong-tag checks
  run after the tags are strong'` with Apache's weak second), `'cleans up on every outcome'` (after each test
  above, no `.flatplan-check-` file left), `'reports a leftover it could
  not delete'` (DELETE 500), `'cleans up when the API throws midway'`.
- [ ] **Step 2: Run them to see them fail**
- [ ] **Step 3: Implement** spec §4 "Probe" steps 1–7, the cleanup in a
  `finally`.
- [ ] **Step 4: Run them to see them pass**
- [ ] **Step 5: Commit** `feat: probe a WebDAV server's preconditions at connect`

### Task 6: `WebDavConnectController`

**Files:**
- Create: `lib/src/providers/webdav_connect_controller.dart` (+ generated
  `.g.dart` via `dart run build_runner build --delete-conflicting-outputs`)
- Test: `test/webdav_connect_controller_test.dart`

**Interfaces:**
- Consumes: `WebDavApi`, `WebDavSettings`, `probeWebDavWrites`,
  `ConnectStep`, the Task 1 problems.
- Produces:
  - `typedef WebDavApiFactory = WebDavApi Function({required WebDavSettings settings, required String password})` (the user name travels in the settings)
  - `@Riverpod(keepAlive: true) WebDavApiFactory webDavApiFactory(Ref ref)`
  - `enum WebDavFolderKind { missing, empty, files }`;
    `class WebDavFolderState { kind, periodCount, otherCount, first, last, String? get detail }`
  - `class WebDavConnectController extends ChangeNotifier` with
    `WebDavConnectController({required WebDavApiFactory apiFactory, WebDavSettings? existing, String Function(int hexDigits)? randomHex, Duration settleDelay})`;
    fields `String url`, `String username`, `String? password` (verified),
    `String? marker`, `String? certFingerprint`, `ConnectStep step`,
    `WebDavFolderState? folder`, `ConnectProblem? connectError`,
    `String? probeLeftover`, `CertificateRejected? pendingCertificate`,
    `String? suggestedName`, `bool busy`;
    methods `void setUrl(String raw)`, `Future<void> connect(String url, String user, String password)`,
    `Future<void> createFolder()`, `Future<void> useRedirectedAddress()`,
    `Future<void> trustCertificate()`, `void dismissCertificate()`,
    `void back()`,
    `Future<void> verifyReplacementCredentials(String user, String password)`,
    `Future<void> fetchCurrentCertificate(String storedPassword)`,
    `Future<void> checkFolder(String password)`, `Future<void> useFolder()`,
    `bool? markerFound`, `String? newMarker`,
    `bool get canSave`, `WebDavSettings toSettings()`;
    `static ConnectProblem webDavConnectProblemOf(Object error)`.

- [ ] **Step 1: Write the failing tests** over `FakeWebDav`:
  - `'connects, probes and makes a marker'`: step `target`, `marker` is
    `.flatplan-vault-` + 16 hex from `randomHex`, the marker on the server,
    no `.flatplan-check-` file, `canSave`, `suggestedName` from the folder
  - `'adopts an existing marker'`; `'two devices connecting at once keep
    one marker'` (`beforeAnswer` adds another marker that sorts first →
    it is adopted and the one just made is deleted); `'a marker the
    listing does not show is hidesDotFiles'`
  - `'an unusable file is shown and blocks saving'` (a 5 MiB `.yaml`)
  - `'counts period files and other files'`
  - each empty field → `ConnectWebDavFieldMissing(field)`; `'an address
    with %ff is invalid'`
  - `'401 is CredentialsRejected'`, also from `verifyReplacementCredentials`
    and `fetchCurrentCertificate`
  - `'a certificate is offered and trusting reconnects'`
  - `'a redirect to the same host offers its address'` (`sameHost: true`,
    `useRedirectedAddress` reconnects there) and `'a redirect to another
    host only names it'`
  - `'405 or a 200 page is not WebDAV'`
  - `'a missing folder offers creation'` → `folder.kind == missing`,
    `canSave` false; `createFolder` → MKCOL, probe, marker, `canSave`
  - `'creating below a missing parent names the parent'` (409)
  - `'a read-only account is ReadOnly'`; one unsafe reason end to end
  - `'a probe leftover is a warning'`: `canSave` stays true,
    `probeLeftover` names the file
  - `'an answer for a previous address is dropped'`: `setUrl` while
    `connect` waits on the stat (the fake's `beforeAnswer` changes the
    address) → no step change, no error, probe files cleaned
  - edit mode: `'another user without the marker is MarkerMissing and
    writes nothing'` (no PUT sent), `'the same user with a new password
    verifies'`, `'trust again keeps the location'`, `'check folder finds the
    marker'`, `'use this folder makes a new marker'` (`newMarker` set,
    `canSave`)
- [ ] **Step 2: Run them to see them fail**
- [ ] **Step 3: Implement** spec §4 "Controller", reusing the Gitea
  controller's `_run` / sequence pattern (copied, not shared). `toSettings`
  normalises nothing new: `url` is already normalised by `setUrl`.
- [ ] **Step 4: Generate and run them to see them pass**
- [ ] **Step 5: Commit** `feat: connect WebDAV vaults`

### Task 7: Form and vault kind

**Files:**
- Create: `lib/src/views/webdav_vault_form.dart`
- Modify: `lib/src/views/vault_kinds.dart` (append `webDavVaultKind` after
  GitHub, list it last)
- Modify tests: the kind lists in `test/gitlab_vault_form_test.dart:628`,
  `test/gitea_vault_form_test.dart:714`, `test/github_vault_form_test.dart:612-613`
  (`vaultKinds.last` → GitHub is no longer last: assert GitHub's index
  instead), `test/translated_layout_test.dart` (stops for the WebDAV form:
  sign-in step, the vault step with the missing-folder line, and the edit
  form)
- Test: `test/webdav_vault_form_test.dart`

**Interfaces:**
- Consumes: `WebDavConnectController`, `webDavApiFactoryProvider`,
  `TokenField`, `ErrorLine`, `DoneLine`, `showTrustCertificateDialog`,
  `WizardSteps`.
- Produces: `class WebDavVaultForm extends HookConsumerWidget`
  (`existing`), `const webDavVaultKind` (kind `webdav`, label
  `'WebDAV / Nextcloud'`, icon `Icons.cloud_sync_rounded`, location line
  from `WebDavSettings.locationLine`).

- [ ] **Step 0: The journal reset and the removal fix** (own test cycle)
  - Create `lib/src/sync/sync_reset.dart`:
    `Future<void> restartSyncFromScratch({required String vaultId, required AppPaths paths, SyncScheduler? openScheduler})`. Open
    vault (`openScheduler` given): under `engine.lock`, clear `journal.baseline`, add every
    `engine.mirror.listFiles()` name to `journal.dirty`, `save()`. Closed
    vault: the same on `SyncJournal.load(paths.journalFor(id))` and the
    names in `paths.mirrorFor(id)`.
  - `SyncScheduler.whenIdle()`: completes when no run is in flight.
    `Vaults.remove` awaits it after `dispose()`, before deleting the private
    area.
  - Tests: `test/sync/sync_reset_test.dart` (`'an open vault's journal is reset
    under its lock'`, `'a closed vault's sync.json is reset'`, `'after a
    reset an empty folder deletes nothing and gets every file'` with
    `FakeWebDav`); `test/sync/sync_scheduler_test.dart` `'whenIdle waits for
    the running sync'`; `test/open_vault_provider_test.dart` `'removing a
    remote vault whose push outlasts the flush deletes its mirror only once
    the push is done'`.
  - Commit `fix: let a vault's sync finish before its mirror is deleted`
    and `feat: restart a vault's sync from scratch`.

- [ ] **Step 1: Write the failing widget tests** (with
  `webDavApiFactoryProvider` overridden over `FakeWebDav`, and
  `MemoryVaultSecrets`): `'the kind is listed with its label and icon'`,
  `'create: sign in, then the vault step'` (keys `webdav-url`,
  `webdav-user`, `webdav-password`, `webdav-name`), `'the address and
  password help expand'`, `'create folder'`, `'saves the password first and
  the settings without it'` (`vaults.json` settings hold no password; the
  secret is `password`), `'trust dialog'`, `'edit: the location is read
  only, Replace password verifies, Save keeps the marker'`, `'an unreadable
  stored password is named'`, `'check folder, use this folder, save resets
  the journal before the marker'`.
- [ ] **Step 2: Run them to see them fail**
- [ ] **Step 3: Implement** per spec §4 "Form", following
  `GiteaVaultForm`'s structure and save order. The folder line is the
  form's own `_FolderLine` (icon plus `webDavFolder*` texts), not
  `FolderStatus`.
- [ ] **Step 4: Run them, the three other form tests and the layout test**

Run: `flutter test test/webdav_vault_form_test.dart test/gitlab_vault_form_test.dart test/gitea_vault_form_test.dart test/github_vault_form_test.dart test/vault_list_view_test.dart test/translated_layout_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit** `feat: add the WebDAV vault form`

### Task 8: Integration targets

**Files:**
- Modify: `tool/integration/run.sh`, `tool/integration/compose.yaml`,
  `tool/integration/README.md`
- Create: `tool/integration/webdav/httpd.conf`,
  `test/integration/support/webdav_admin.dart`,
  `test/integration/webdav_store_test.dart`,
  `test/integration/webdav_connect_test.dart`,
  `test/integration/webdav_engine_test.dart`
- Modify: `test/integration/support/servers.dart` (optional `token`,
  `readOnlyUsername`, `readOnlyPassword`, `otherUsername`, `otherPassword`)

**Interfaces:**
- Produces: targets `nextcloud` (9543) and `apache` (9544), kind `webdav`,
  `webdav` = both; in `ALL_TARGETS`, not in the default.
  `servers.json` entries carry `base_url` (the DAV root, ending `/`),
  `username`, `password`, `token: ""`, and `read_only_username` /
  `read_only_password` (Apache) or `other_username` / `other_password`
  (Nextcloud).

- [ ] **Step 1: Write the integration tests** (tagged `integration`, skipped
  without servers), each in a fresh folder named
  `it-<random> Мой бюджет/` made with MKCOL: the store cases and the
  connect and engine cases of spec §7.
- [ ] **Step 2: Extend the harness.** Compose services from the probe
  commands (Nextcloud: `a2enmod ssl`, `a2ensite default-ssl`, the cert and
  key mounted read-only at `/etc/ssl/certs/ssl-cert-snakeoil.pem` and
  `/etc/ssl/private/ssl-cert-snakeoil.key`, `SQLITE_DATABASE`,
  `NEXTCLOUD_ADMIN_*` from the environment, `NEXTCLOUD_TRUSTED_DOMAINS=localhost`;
  Apache: `httpd.conf` mounted, users made at start from the environment).
  `ready_path_of`, `user_of` and `wait_seconds_of` gain target cases ahead
  of the kind switch (`nextcloud` `/status.php` 300 s; `apache` `/` 60 s).
  `provision_webdav` creates the users (`occ user:add --password-from-env`,
  `occ user:add-app-password --password-from-env`, `htpasswd` in the
  container) and `put`s every variable `write_servers_json` reads.
- [ ] **Step 3: Run it**

Run: `flock /tmp/flatplan-it.lock tool/integration/run.sh webdav`
Expected: all WebDAV integration tests pass on both servers; containers
removed.

- [ ] **Step 4: Commit** `test: run the WebDAV provider against Nextcloud and Apache`

### Task 9: Documentation and verification

**Files:** `CHANGELOG.md` (Unreleased → Added), `doc/01_storage_models.md`,
`doc/02_architecture.md`, `doc/05_implementation_plan.md` (7.4),
`README.md`, `AGENTS.md`, `PRIVACY.md`.

- [ ] **Step 1: Write the docs** per spec §8.
- [ ] **Step 2: Verify**

Run: `flutter analyze && flutter test && dart run tool/l10n/check.dart`
Expected: "No issues found!", "All tests passed!", no bugs.

- [ ] **Step 3: See the form in the running app** with its own
  `XDG_DATA_HOME`, against a kept `apache` target; remove the test secret
  from the keychain afterwards.
- [ ] **Step 4: Commit** `docs: describe WebDAV vaults`
