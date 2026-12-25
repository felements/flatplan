# Bounded Answers and Shared Remote Code Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

> **As built:** the review of the design changed Task 2. The git hosts share one
> `gitHostExchange` with three limits (an answer 16 MiB, a file or folder
> 160 MiB, a listing 512 MiB) in `git_host_exchange.dart`, abort their reads,
> and GitLab's listing refuses a next page that leads nowhere. The S3 listing
> limit is 512 MiB. `useCertificateOffer` takes the offer and two callbacks and
> serves the GitLab and Gitea forms too. The design says why.

**Goal:** Read every answer of a sync server up to a limit, from one shared
function, and write the code that S3 and WebDAV duplicate once.

**Architecture:** `boundedExchange` in `lib/src/sync/http/` sends a request,
reads its answer within one deadline and one byte limit, and maps connection
failures; the five API classes call it. A few small helpers and one base
class for the S3 and WebDAV connect controllers take the remaining
duplicates.

**Tech Stack:** Flutter 3.50, Dart, `http` 1.7 (`AbortableRequest`),
Riverpod 3, `flutter_hooks`; Docker for the integration targets.

**Spec:** `docs/superpowers/specs/2026-12-25-shared-remote-code-design.md`

## Global Constraints

- Apart from the limits, no change a user or a server can see: stored
  settings, vault kinds, journal and problem kinds, texts and requests stay.
- No edit to `lib/l10n/*.arb`, `translation_state.json` or generated l10n.
- Edits in `lib/src/views/` and `lib/src/components/` only replace a
  duplicate; no layout change.
- Limits: git hosts 160 MiB an answer and a listing; GitLab avatar 1 MiB; S3
  object 4 MiB, marker 64 KiB, other answers 32 MiB, a listing 256 MiB; WebDAV
  file 4 MiB, other answers 16 MiB; error answers 16 MiB.
- `RemoteUnexpectedAnswer` detail for an oversized answer: `an answer of more
  than <limit> bytes`.
- Existing tests change only where a name moved.
- Never `git stash`; commits end with `Co-Authored-By: Claude Opus 5.6
  <noreply@anthropic.com>`.
- Integration only as `flock /tmp/flatplan-it.lock tool/integration/run.sh
  <target>`, never `github`.

## Review Focus

1. **A gzip answer that unpacks far past the limit** must be cut off by its
   unpacked size (Task 1, loopback).
2. **An error answer to the marker read** (`NoSuchKey`, over 64 KiB or not)
   must still read as "marker missing", not as another vault's marker (Task 3).
3. **A git commit whose answer comes after the deadline** must still reach
   the server whole (Task 1, loopback).
4. **A listing of many pages, each under the limit**, must end in an error,
   never in a shorter list (Tasks 2 and 3).
5. **The probe's copy of `S3Api`** must keep the limits (Task 3).

---

### Task 1: `boundedExchange`

**Files:**
- Create: `lib/src/sync/http/bounded_exchange.dart`
- Move: `lib/src/sync/git_host/pinned_client.dart` →
  `lib/src/sync/http/pinned_client.dart`, with its importers
- Test: `test/sync/http/bounded_exchange_test.dart`,
  `test/sync/http/bounded_exchange_loopback_test.dart`

**Interfaces — Produces:**

```dart
const maxErrorAnswerBytes = 16 * 1024 * 1024;

class AnswerTooLarge implements Exception {
  final int limit;
  final int size;       // declared, or the bytes that had arrived
  final int statusCode;
  bool get isSuccess;   // 2xx
}

RemoteUnexpectedAnswer answerTooLarge(RemoteProvider provider, int limit);

Future<http.Response> boundedExchange(
  http.Client client,
  http.BaseRequest request, {
  required Duration timeout,
  required int maxBytes,
  Completer<void>? abort,
  CertificateRejected? Function()? takeRejectedCertificate,
});
```

- [ ] **Step 1: Write the failing tests over fakes.** Tests, by name: a body
  at the limit is read whole with status, headers and reason; one byte over is
  `AnswerTooLarge(limit, size > limit, 200)` and reading stops; a declared
  length over the limit reads nothing and reports it as `size`; a small
  `maxBytes` does not cut a 404 body; an error over 16 MiB is `AnswerTooLarge`
  with `isSuccess` false though `maxBytes` is larger; `HandshakeException` is
  the recorded certificate, else `tls`; `ClientException`, `SocketException`
  and `HttpException` are `network` with their message; no answer in time is
  `timeout` with the seconds; a body still arriving at the deadline is
  `timeout` and its stream is cancelled; an answer that arrives after the
  deadline is never read; `abort` is completed after success, after a refusal
  and at the deadline, and not before the answer was read.
- [ ] **Step 2: Run them; they fail to compile.** `flutter test
  test/sync/http/bounded_exchange_test.dart`
- [ ] **Step 3: Implement.** Read with `stream.listen`, copying into a
  `BytesBuilder()`; `Future.timeout` for the deadline; in `finally` mark the
  exchange over, cancel the subscription and complete `abort`. An answer whose
  headers arrive when the exchange is over, or that is refused unread, is
  dropped with `stream.listen(null).cancel()` unless `abort` does it.
- [ ] **Step 4: Run them; they pass.**
- [ ] **Step 5: Write the loopback tests** with `IOClient(HttpClient())` and a
  raw `ServerSocket`, and watch each connection close: an endless body; a
  declared length over the limit whose body never comes; gzip of 64 MiB of
  zeros under a 1 MiB limit (`size` well under 64 MiB); a plain `POST` whose
  upload is still running at the deadline arrives whole and its late answer
  closes the connection. Run; they pass (they check the fakes' claims against
  `dart:io`).
- [ ] **Step 6: Move `pinned_client.dart`** with `git mv`, fix the imports in
  `lib/` and `test/`, run `flutter analyze`.
- [ ] **Step 7: Commit** `feat: read a server's answer up to a limit`.

### Task 2: The git hosts

**Files:**
- Create: `lib/src/sync/git_host/answer_limit.dart`
- Modify: `gitlab_api.dart`, `gitea_api.dart`, `github_api.dart` (`_send`;
  GitLab's `projectAvatar` and `tree`)
- Test: the three `*_api_test.dart`

**Interfaces — Produces:** `const gitHostMaxAnswerBytes = 160 * 1024 * 1024;`
and on each API class `final int maxAnswerBytes` (default
`gitHostMaxAnswerBytes`); `GitLabApi.maxAvatarBytes = 1024 * 1024`.

- [ ] **Step 1: Write the failing tests**, for each API: an answer over
  `maxAnswerBytes` throws `RemoteUnexpectedAnswer` with the provider and the
  detail; the default is 160 MiB, and a declared length of exactly that is
  read while one byte more is refused. GitLab: a tree whose pages pass the
  limit together throws `RemoteUnexpectedAnswer`; an avatar over 1 MiB throws
  while a 2 MiB file reads.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement** through `boundedExchange` without `abort`.
- [ ] **Step 4: Run the three files; they pass. Commit** `fix: bound the
  answers of the git hosts`.

### Task 3: S3

**Files:**
- Modify: `s3_api.dart`, `s3_remote_store.dart`, `s3_connect_controller.dart`
- Test: `s3_api_test.dart`, `s3_remote_store_test.dart`,
  `s3_connect_controller_test.dart`

**Interfaces — Produces:** in `s3_api.dart` `const s3MaxObjectBytes` (moved),
`const s3MaxMarkerBytes = 64 * 1024`; `S3Api({int maxAnswerBytes = 32 MiB, int
maxListingBytes = 256 MiB})`, both copied by `forProbe()`;
`getObject(String key, {int maxBytes = s3MaxObjectBytes})`, which throws
`S3ObjectTooLarge(bucket, key, size)`.

- [ ] **Step 1: Write the failing tests.** API: an object over the limit,
  declared and undeclared; `getObject(marker, maxBytes: 64 KiB)` answered 404
  `NoSuchKey` with a 100 KiB body is `S3NoSuchKey`; a page over
  `maxAnswerBytes` is `RemoteUnexpectedAnswer(s3)`; pages over
  `maxListingBytes` together are `S3PartialListing`; `forProbe()` keeps both.
  Store: an oversized marker is `S3FolderChanged(markerReplaced)`. Controller:
  it is `ConnectS3MarkerUnreadable`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement** with `boundedExchange(abort: …)`.
- [ ] **Step 4: Run the S3 tests; they pass. Commit** `fix: bound the answers
  of an S3 server`.

### Task 4: WebDAV

**Files:** Modify `webdav_api.dart`; Test `webdav_api_test.dart`

- [ ] **Step 1: Write the failing test:** a GET answered 500 with an error
  body over 16 MiB is `RemoteUnexpectedAnswer`, not `DavAnswerTooLarge`; one
  answered 500 with a body over `maxBytes` but under 16 MiB is
  `RemoteRequestFailed(500)`.
- [ ] **Step 2: Run; it fails. Step 3: Implement**; delete `_receive` and
  `_AnswerTooLarge`. **Step 4: Run the WebDAV tests; they pass. Commit**
  `refactor: send WebDAV requests through the shared exchange`.

### Task 5: `resolveLocation` and `staleNames`

**Files:** Create `lib/src/sync/http/redirect_location.dart`; modify
`remote_store.dart`, the four APIs and the five stores. Test:
`test/sync/http/redirect_location_test.dart`,
`test/sync/remote_store_test.dart`

**Interfaces — Produces:** `String? resolveLocation(Uri request, String?
location)`; `List<String> staleNames(Iterable<RemoteChange> changes,
Map<String, String> current)`.

- [ ] **Step 1: Write the failing tests.** Location: null; relative;
  absolute; not a URI, kept as sent. Stale: a create over a live file; an
  update of a moved or a missing file; a delete of a moved or a missing file;
  matching ones are not stale; the order is the batch's.
- [ ] **Step 2: Run; they fail. Step 3: Implement** and replace the copies.
  WebDAV filters unsynced names first. **Step 4: Run `flutter test test/sync`;
  it passes. Commit** `refactor: share the stale check and the redirect
  target`.

### Task 6: The connect controllers and forms

**Files:** Create `lib/src/providers/connect_actions.dart`; modify the S3 and
WebDAV controllers, `remote_connect.dart`, `remote_vault_form_parts.dart`, the
S3 and WebDAV forms. Test: `test/connect_actions_test.dart`,
`test/remote_connect_test.dart`

**Interfaces — Produces:** `ConnectStop(ConnectProblem problem)`,
`ConnectActions` as in the design's section 3, `List<String>
periodNamesIn(Iterable<String> names)` (sorted, without `.yaml`), `String?
periodRange(String? first, String? last)`, `void
useCertificateOffer(BuildContext context, ConnectActions controller)`.

- [ ] **Step 1: Write the failing tests** with a small subclass: busy during
  an action and over two; the error is cleared at the start; a stop, a
  rejected certificate and another error land where they belong; a stale
  failure is dropped; nothing notifies after `dispose` and no action starts;
  trust pins and reruns `retry`; an offer for another host is dropped without
  a pin; dismiss clears it.
- [ ] **Step 2: Run; they fail. Step 3: Implement** and move both controllers
  onto it. **Step 4: Run the controller and form tests; they pass. Commit**
  `refactor: share how the S3 and WebDAV forms run an action`.

### Task 7: Documents

- [ ] `CHANGELOG.md` (Fixed), `AGENTS.md` (`sync/http/`, `git_host/`, the
  limits, `connect_actions.dart`), `doc/02_architecture.md`,
  `doc/05_implementation_plan.md`. Commit `docs: …`.

### Task 8: Verification

- [ ] `flutter analyze`, `flutter test`, `dart run tool/l10n/check.dart`.
- [ ] Whole-branch review on Fable; fix every finding; run them again.
- [ ] Merge `origin/main`; run them again.
- [ ] `flock /tmp/flatplan-it.lock tool/integration/run.sh gitea forgejo
  gitea-min forgejo-min gitlab s3 webdav` on the final code.
- [ ] Push, open the PR, wait for CI.
