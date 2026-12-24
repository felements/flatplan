# S3-compatible vault provider Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A vault kind `s3` that syncs a folder of a bucket on any S3-compatible server through the existing `RemoteStore` contract, without losing data on servers that ignore conditional writes.

**Architecture:** A pure-Dart SigV4 signer and a thin S3 client over `http` (`lib/src/sync/s3/`), a `RemoteStore` that checks a marker object and the five stale cases before conditional writes, a connect controller that lists, probes each condition and makes the marker, and a one-column form. The engine does not change.

**Tech Stack:** Dart / Flutter, `http` 1.7 (`AbortableRequest`), `crypto`, `xml` 7.2 (promoted to direct), Riverpod 3, `flutter_test` with `MockClient` and loopback `HttpServer`; Docker (Garage v2.6.0, SeaweedFS 4.59) for the integration target.

**Spec:** `docs/superpowers/specs/2026-12-24-s3-vault-provider-design.md`

**Execution:** native (the author handed over autonomy for this stream; the whole branch then goes to a Fable reviewer).

## Global Constraints

- Pure Dart; no S3 SDK, no platform channel. SigV4 over `crypto`.
- Settings keys exactly: `endpoint`, `region`, `bucket`, `folder`, `addressing` (`path` | `virtual_host`), `access_key_id`, `cert_fingerprint?`, `marker_id`, `marker_etag`, `put_if_match`, `put_if_none_match`, `delete_if_match` (each `honoured` | `ignored` | `refused`; absent reads `ignored`). Secret name `secret_access_key`.
- Marker key `<prefix>.flatplan-vault`, content 32 lowercase hex digits and `\n`. Probe key `<prefix>.flatplan-probe-<16 hex>`.
- Synced names: pass `assertSafeName`'s rule and do not start with `.`. Objects over 4 MiB (4 × 1024 × 1024 bytes): `S3ObjectTooLarge`.
- Deadline 30 s per request, aborted through `http.AbortableRequest`. Never follow redirects. Page cap 1000.
- Every UI text in `lib/l10n/app_en.arb` with an `@key` description; no edits to `app_<locale>.arb` or `translation_state.json`; run `flutter gen-l10n` after ARB edits.
- Lower layers throw typed problems (`SyncProblem`, `ConnectProblem`); server text travels as `detail`.
- Shared files are only appended to: after GitHub's entries in `sync_problem.dart`, `connect_problem.dart`, the text renderers, `vault_kinds.dart`, `open_vault_provider.dart`, `run.sh`.
- Integration harness only through `flock /tmp/flatplan-it.lock tool/integration/run.sh <target>`; S3 ports 9443 (SeaweedFS, HTTPS) and 9444 (Garage, HTTP).
- Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. A 200 answer that is not this bucket's listing (`ListAllMyBucketsResult` from an unrouted virtual host, a portal page): must throw, never `{}`. Pinned in Task 4.
2. A folder emptied by a lifecycle rule: the next sync must stop with `S3FolderChanged`, mirror untouched. Pinned in Task 5 (store) and Task 9 (integration).
3. A request that times out must not land later: the abort trigger fires. Pinned in Task 4.
4. A server that honours PUT conditions but answers 501 to a conditional DELETE: PUT conditions stay on. Pinned in Task 5.
5. A read-only key and a key that cannot delete, as AWS policies make them: the probe says which and cleans up. Pinned in Task 7.

---

### Task 1: SigV4 signer (done)

**Files:** `lib/src/sync/s3/sigv4.dart`, `test/sync/s3/sigv4_test.dart`, `test/fixtures/s3/sigv4_botocore.json`, `tool/s3/sigv4_vectors.py`

**Interfaces — Produces:** `SigV4Signer({accessKeyId, secretAccessKey, region, service = 's3', now})` with `sign({method, uri, headers, body}) → Map<String,String>` (`x-amz-date`, `x-amz-content-sha256`, `authorization`), `canonicalRequest`, `stringToSign`, `signature`; `sigV4Encode(value, {keepSlash})`, `payloadHashOf(bytes)`, `canonicalHost(uri)`.

- [x] AWS suite vectors, S3 API Reference examples, botocore vectors, encoder and host tests pass
- [x] Committed

### Task 2: Settings for the revised design (done)

**Files:** Modify `lib/src/sync/s3/s3_settings.dart`, `test/sync/s3/s3_settings_test.dart`

**Interfaces — Produces:** `enum S3Condition { honoured, ignored, refused }` (stored by `name`); `S3Settings` fields `markerId`, `markerEtag`, `putIfMatch`, `putIfNoneMatch`, `deleteIfMatch` (default `ignored`); `markerKey`, `allConditionsHonoured`; statics `isValidEndpoint` (no path), `regionFor(endpoint) → String?`, `virtualHostProblem(endpoint, bucket) → S3VirtualHostProblem?` with `enum S3VirtualHostProblem { ipOrLocalhost, dottedBucketOverHttps, capitals }`. Remove the endpoint path from `endpointUri` use.

- [x] Tests: round trip with all keys; absent findings read `ignored`; `isValidEndpoint('https://example.com/s3')` is false; `regionFor('https://s3.eu-west-3.amazonaws.com') == 'eu-west-3'`, `regionFor('https://s3.us-west-004.backblazeb2.com') == 'us-west-004'`, `regionFor('https://abc.r2.cloudflarestorage.com') == 'auto'`, `regionFor('http://localhost:9444') == null`; the three virtual-host problems and `null` for `https://s3.amazonaws.com` + `family-budget`; `markerKey == 'budget/.flatplan-vault'`.
- [x] Run `flutter test test/sync/s3/s3_settings_test.dart`, expect FAIL, implement, expect PASS
- [x] Commit `feat(s3): keep the marker and each condition's finding in the settings`

### Task 3: Problems for the revised design (done)

**Files:** Modify `lib/src/sync/sync_problem.dart`, `lib/src/components/sync_texts.dart`, `lib/l10n/app_en.arb`, `test/sync/s3/s3_sync_problem_test.dart`

**Interfaces — Produces:** `S3FolderChanged({bucket, folder, change})` with `enum S3FolderChange { markerMissing, markerReplaced }` (kind `s3_folder_changed`); `S3ObjectTooLarge({bucket, key, size})` (`s3_object_too_large`); `S3ObjectNotText({bucket, key})` (`s3_object_not_text`); `S3PartialListing` now `RemoteNeedsAttention`. `RemoteProvider` comment updated.

- [x] Tests: round trip for the three, a missing field reads unknown, all S3 problems need attention, English texts (folder changed both ways, too large in whole MiB rounded up, not text, the reworded signature-mismatch, access-denied and wrong-region texts of spec section 4)
- [x] Implement, `flutter gen-l10n`, PASS
- [x] Commit `feat(s3): name a changed folder and objects FlatPlan cannot sync`

### Task 4: `S3Api` for the revised design (done)

**Files:** Modify `lib/src/sync/s3/s3_api.dart`, `test/sync/s3/fake_s3.dart`, `test/sync/s3/s3_api_test.dart`; Create `test/sync/s3/s3_loopback_test.dart`

**Interfaces — Produces:** `S3Object{key, etag, size}`; `S3File{bytes, etag?}` (content decoding moves to the store); `listFolder(prefix) → S3Listing`; `putObject(...) → String?`; `deleteObject(...)`; `S3PreconditionFailed(key)`, `S3ConditionsNotImplemented`; `S3Api.unquoteEtag` strips `W/`. FakeS3 gains `etagMode` (`unique` | `md5`), `delayAnswer` (a Duration), and records aborts.

- [x] Tests: each wrong listing shape of spec section 3 throws `RemoteUnexpectedAnswer` (ListAllMyBucketsResult, XHTML, wrong Name, Prefix missing or different, IsTruncated missing or `maybe`, entry without Size); weak ETag; GET without ETag returns `etag == null`; 401 without S3 code is `RemoteRequestFailed`; 500 is busy; the deadline fires the abort trigger (a client that records `AbortableRequest.abortTrigger` completion) and maps to timeout; no endpoint path.
- [x] Loopback test: `HttpServer.bind(InternetAddress.loopbackIPv4, 0)`, `IOClient`, the server recomputes each signature from `request.headers` (host with port) for a listing, a conditional PUT with body and a DELETE, and answers a minimal valid document.
- [x] Run, FAIL, implement, PASS
- [x] Commit `feat(s3): accept only this bucket's listing and abort late requests`

### Task 5: `S3RemoteStore` and registration (done)

**Files:** Create `lib/src/sync/s3/s3_remote_store.dart`, `lib/src/sync/s3/s3_provider.dart`, `test/sync/s3/s3_remote_store_test.dart`, `test/sync/s3/s3_engine_test.dart`; Modify `lib/src/providers/open_vault_provider.dart`, `test/` registry test if present

**Interfaces — Consumes:** Tasks 2–4. **Produces:** `S3RemoteStore({required S3Api api})` implementing `RemoteStore`; `s3ApiFor({settings, secret, client?}) → S3Api` (pinned client on `requestHost`); `s3StoreFactory`; `registerS3Provider(registry)`; `const s3MaxObjectBytes = 4 * 1024 * 1024`.

- [x] Store tests per spec section 8 (marker missing / replaced / new ETag same content read once; skipped names; too large; not text; puts non-yaml, yaml, deletes; per-condition 501 fallback; DELETE 501 keeps PUT conditions; GET 404 is `SyncKeptChanging`), run in both ETag modes where the result could differ
- [x] Engine tests with two `SyncEngine`s over one `FakeS3` (`MemoryWorkspace` mirrors, as `test/sync/sync_engine_test.dart` builds them): push/pull; race on honouring vs ignoring; half-done batch then edit leaves the conflict copy
- [x] Register after GitHub; registry test that `s3` is supported and opening makes no request
- [x] Run, FAIL, implement, PASS; commit `feat(s3): sync a vault folder through an S3 bucket`

### Task 6: Connect problems and texts (done)

**Files:** Modify `lib/src/providers/connect_problem.dart`, `lib/src/components/connect_texts.dart`, `lib/l10n/app_en.arb`; Create `test/s3_connect_texts_test.dart`

**Interfaces — Produces:** `ConnectS3FieldMissing(S3Field)`, `ConnectS3FieldInvalid(S3Field)` with `enum S3Field { endpoint, region, bucket, folder, accessKeyId, secretAccessKey }`; `ConnectS3VirtualHostUnsuitable(S3VirtualHostProblem)`; `ConnectS3KeyRejected(S3KeyRejection)`; `ConnectS3TlsTryHttp(host, detail)`; `ConnectS3KeyReadOnly(detail?)`; `ConnectS3KeyCannotDelete(detail?)`; `ConnectS3MarkerUnreadable(detail)`; `ConnectS3OtherVault()`.

- [x] English text test for each; implement; commit `feat(s3): name what stops an S3 vault from connecting`

### Task 7: `S3ConnectController` (done)

**Files:** Create `lib/src/providers/s3_connect_controller.dart` (+ `.g.dart` by `dart run build_runner build`), `test/s3_connect_controller_test.dart`

**Interfaces — Produces (as built):** `s3ApiFactoryProvider` (`S3ApiFactory`: `S3Api Function({required S3Settings settings, required String secret})`); `S3ConnectController({required S3ApiFactory apiFactory, S3Settings? existing})`, a `ChangeNotifier`, with fields `endpoint, region, addressing, bucket, folder, accessKeyId, certFingerprint` and setters `setEndpoint`, `setRegion`, `setAddressing`, `setBucket`, `setFolder`, `setAccessKeyId` that drop the connection (and the pin and offer when the request host changes); `bool prefillRegion()`; `Future<void> connect(String secret)` and `Future<void> verifyReplacementKey(String secret)` (both do nothing while `busy`; the replacement's key ID comes from `setAccessKeyId`); `Future<S3Settings?> prepareCreate()` (lists again, adopts or writes the marker; null with `connectError` set on failure); `S3Settings editedSettings()` (the edit form's Save: the stored settings with the new key ID, findings and pin); `Future<void> fetchCurrentCertificate(String storedSecret)`; `Future<void> trustCertificate()`; `void dismissCertificate()`; state `busy`, `connected`, `secret`, `connectError`, `pendingCertificate`, `folderCheck`, `otherFileCount`, `suggestedName`, `conditionsHonoured`, `canSave`, `keyReplaced`.

- [x] Tests per spec section 8 controller list, probe tables against FakeS3 in honoured / ignored / refused modes, read-only and no-delete keys via `denied`, cleanup after a failure, marker make / adopt / race, replacement key seeing another vault
- [x] Run, FAIL, implement, PASS; commit `feat(s3): connect, probe and create an S3 vault`

### Task 8: Form, vault kind, layout stop (done)

**Files:** Create `lib/src/views/s3_vault_form.dart`, `test/s3_vault_form_test.dart`; Modify `lib/src/views/vault_kinds.dart`, `test/translated_layout_test.dart`, `lib/l10n/app_en.arb`

**Interfaces — Consumes:** Task 7. **Produces:** `S3VaultForm({existing})`, `s3VaultKind` appended to `vaultKinds`.

- [x] Widget tests per spec section 8; layout stop that connects against FakeS3 so every line shows
- [x] Run full `flutter test test/translated_layout_test.dart` and the form test; commit `feat(s3): add the S3-compatible storage form`

### Task 9: Integration target (done)

**Files:** Create `tool/integration/compose.s3.yaml`, `tool/integration/s3.sh`, `tool/integration/garage.toml`, `test/integration/support/s3_servers.dart`, `test/integration/s3_store_test.dart`, `test/integration/s3_connect_test.dart`; Modify `tool/integration/run.sh`, `tool/integration/README.md`

- [x] `flock /tmp/flatplan-it.lock tool/integration/run.sh s3` green on both servers (45 tests, 2026-12-24); the store's listing takes a test-only `listPageSize` (`max-keys`) for the 120-over-50 test; commit `test(s3): run the S3 provider against Garage and SeaweedFS`

### Task 10: Documentation and verification (done)

**Files:** `CHANGELOG.md`, `AGENTS.md`, `README.md`, `PRIVACY.md`, `doc/01_storage_models.md`, `doc/02_architecture.md`, `doc/05_implementation_plan.md`

- [x] Docs per spec section 10; `flutter analyze` clean; full `flutter test` green; `dart run tool/l10n/check.dart` no bugs; running app with its own `XDG_DATA_HOME` against Garage and SeaweedFS; commit `docs: describe the S3 vault provider`

### Task 11: Branch review fixes (done)

**Files:** every file the findings of the spec's Appendix C name.

- [x] A Fable review of the whole branch; each finding fixed with a test that fails on the old code (Appendix C); analyze, full test, the l10n check and `run.sh s3` again; commit `fix(s3): settle the branch review`
