# Bounded answers and shared remote code

Date: 2026-12-25
Status: approved design (design approval delegated to the session by the
author)

## Summary

Two follow-ups to the S3 and WebDAV providers, in one PR:

1. **Every answer of a server is read up to a limit.** S3, GitLab, Gitea /
   Forgejo and GitHub read whole answers into memory with no limit, so a
   broken or hostile server can fill it. WebDAV already stops, but its limit
   can be bypassed (below). All five now go through one function,
   `boundedExchange`.
2. **What S3 and WebDAV share is written once:** the exchange with its
   deadline, the stale check of a push, the running of a connect action, and
   the trust dialog of the forms.

Apart from the limits nothing changes: no stored setting, vault kind, journal
field, problem kind or text, and nothing on the wire.

## Decisions

| Question | Decision | Why |
|---|---|---|
| Where does the limit live? | **One function for all five providers**, `boundedExchange` in `lib/src/sync/http/bounded_exchange.dart`. It holds the deadline, the reading and the mapping of connection failures. | The deadline and the reading cannot be separated: an answer still arriving when the deadline passes must stop being read, or timed-out requests pile up in memory one per sync. The five `catch` lists for connection failures were the same code. |
| What counts against a limit? | **The bytes the app holds**, after `dart:io` has unpacked gzip. | A small gzip body can unpack to a thousand times its size. |
| How are chunks kept? | **Copied into one buffer.** | WebDAV keeps each chunk as an object of its own. Measured: 16 MiB sent one byte at a time costs about 930 MiB that way and about 20 MiB copied. |
| A declared length over the limit? | **Refused before the body is read.** | As WebDAV today. |
| Error answers? | **A limit of their own, 16 MiB, whatever the request's limit is.** Over it, the answer is an unexpected answer. | The marker's small limit must not cut an error body: `NoSuchKey` is read from it. An oversized error is never read by its status alone, because a 404 can mean "the folder is empty". |
| Is a git request aborted at the deadline? | **No.** Only S3 and WebDAV abort, as today. A git request that has no answer yet runs on; a late answer is dropped unread. | A commit whose upload outlives 30 seconds on a slow line lands today, and the next pull adopts it. Aborting would make every such push fail for good. |
| Which problem does an oversized answer raise? | **Existing ones only.** `RemoteUnexpectedAnswer` with the detail WebDAV uses ("an answer of more than N bytes"); `S3ObjectTooLarge` for an S3 object; `WebDavFileUnusable(tooLarge)` for a WebDAV file; `S3PartialListing` for an S3 listing too long in all. | No new text, so nothing for the parallel translation PR to catch up with. |

## 1. `boundedExchange`

```dart
Future<http.Response> boundedExchange(
  http.Client client,
  http.BaseRequest request, {
  required Duration timeout,
  required int maxBytes,
  Completer<void>? abort,
  CertificateRejected? Function()? takeRejectedCertificate,
});
```

It sends `request` and reads its answer within one deadline, and throws:

- `AnswerTooLarge(limit, size, statusCode)`: a 2xx answer over `maxBytes`, or
  any other over `maxErrorAnswerBytes` (16 MiB). `size` is the declared length,
  or the bytes that had arrived when reading stopped.
- `CertificateRejected`, when the handshake failed over a certificate the
  pinned client recorded;
- `RemoteUnreachable` with `tls`, `timeout` or `network`, as each provider
  mapped them before.

However it ends, nothing of the answer is read afterwards. Cancelling the read
makes `dart:io` close the connection. `abort` is completed at the end: a
caller that built its request with `abortTrigger: abort.future` has it aborted
at the deadline.

Reading uses a listener rather than `await for`. One compressed chunk can
unpack into many pieces; `await for` would queue all of them before the check
runs, while a listener sees each one and can stop at once.

The status of the answer stays each provider's own business, as does turning
`AnswerTooLarge` into a problem.

## 2. The limits

A limit must never stop a vault that works today, so each is above anything
the provider can legitimately answer.

| Provider | Answer | Limit | Largest legitimate answer |
|---|---|---|---|
| GitLab, Gitea / Forgejo, GitHub | any 2xx answer | 160 MiB (`gitHostMaxAnswerBytes`) | A file. GitHub's blob API serves files up to 100 MB, and gitlab.com takes files up to 100 MiB. GitHub and Gitea send them as base64 with a line break every 60 characters, each two bytes in JSON: 100 MiB becomes 137.8 MiB. Next is a listing without pages: Gitea answers a whole folder at once, with about 1.5 KB of links per file, so 160 MiB holds some 100,000 files. GitHub cuts a tree at 100,000 entries itself. A Gitea push echoes the pushed files in base64. |
| the same | the pages of one listing together | 160 MiB | GitLab lists a folder 100 files a page and names the next page itself, so without this a server could go on for ever. At about 300 bytes a file this is over 500,000 files in one folder. The branches of Gitea (100 pages at most) and GitHub (10) count the same way. |
| GitLab | a project's avatar | 1 MiB | GitLab accepts avatars up to 200 KiB. The picker loads one per listed project at once. An avatar over the limit shows the initial, as one that fails to load does today. |
| S3 | an object | 4 MiB (`s3MaxObjectBytes`) | The listing already refuses a larger object, so only one that grew after the listing, or a false size, is cut. |
| S3 | the marker | 64 KiB (`s3MaxMarkerBytes`) | The marker is 33 bytes. |
| S3 | a listing page, and any other 2xx answer | 32 MiB | S3 allows 1000 keys a page of up to 1024 bytes each. With every byte escaped as `&quot;` and about 500 bytes of other fields, that is 6.7 MB. Old MinIO releases send up to 50,000 keys a page, about 18 MiB at 380 bytes a key. |
| S3 | the pages of one listing together | 256 MiB | About 700,000 keys. The existing limit of 1000 pages allows 32 GiB on its own. |
| WebDAV | a file; any other answer | 4 MiB; 16 MiB | Unchanged. |
| all | an error answer | 16 MiB | Error bodies are a few kilobytes. |

The limits of the git APIs are far above any budget file. The git stores have
no size limit of their own, so a repository folder that also holds a 20 MB
text file syncs today and has to go on doing so.

What an oversized answer becomes:

- **S3 object:** `S3ObjectTooLarge(bucket, key, size)`, as when the listing
  shows it.
- **S3 marker, at sync:** `S3FolderChanged(markerReplaced)`. A marker that long
  is not this vault's, which is what other content means today.
- **S3 marker, at connect:** `ConnectS3MarkerUnreadable`, as for any
  `.flatplan-vault` FlatPlan did not write. The text quotes how the file
  begins, and quotes "…" here since nothing of it was kept.
- **S3 listing, all pages:** `S3PartialListing`, whose text already advises a
  folder with fewer files.
- **WebDAV file:** `WebDavFileUnusable(tooLarge)`, as before. A new detail: an
  *error* answer to a GET that is over the limit used to read as "the file is
  too large" and is now an unexpected answer.
- **Everything else:** `RemoteUnexpectedAnswer`.

None of these deletes or overwrites anything: a pull that throws leaves the
mirror as it is. When the oversized answer is to a write, the write may have
landed. The sync then reports a failure, the files stay dirty, and the next
pull adopts what landed by its content, as after a lost connection.

## 3. What S3 and WebDAV share

| Code | Goes to | Used by |
|---|---|---|
| Deadline, abort, connection failures | `boundedExchange` | all five |
| `PinnedClient`, `certificateFingerprint`, `buildPinnedClient` | `lib/src/sync/http/pinned_client.dart` (from `git_host/`) | GitLab, Gitea, S3, WebDAV |
| `resolveLocation` (a `Location` made absolute) | `lib/src/sync/http/redirect_location.dart` | Gitea, GitHub, S3, WebDAV |
| `staleNames(changes, current)`: the changes of a batch whose expected version is not the listed one | `remote_store.dart`, beside the contract it checks | all five stores |
| `ConnectActions`: an action's busy counter, dropped stale answers, the certificate offer, trust and dismiss, silence after disposal; and `ConnectStop` | `lib/src/providers/connect_actions.dart` | S3, WebDAV controllers |
| `periodNamesIn(names)` and `periodRange(first, last)`: which files are period files, and how the first and last are shown | `remote_connect.dart` | `FolderCheck`, `WebDavFolderState`, the S3 and GitLab controllers |
| `useCertificateOffer(context, offer, trust:, dismiss:)`: opens the trust dialog when a controller records an offer | `remote_vault_form_parts.dart` | GitLab, Gitea, S3, WebDAV forms: the block was the same in all four |

`ConnectActions` is the only new abstraction. A controller says when an action
is stale, which host its form points at and what an error means; the base
runs the action:

```dart
abstract class ConnectActions extends ChangeNotifier {
  ConnectProblem? connectError;
  CertificateRejected? pendingCertificate;
  String? certFingerprint;
  bool get busy;
  Future<void> trustCertificate();   // pins the offer, reruns `retry`
  void dismissCertificate();

  @protected Future<void> Function()? retry;
  @protected String? get requestHost;                 // the host the form points at
  @protected ConnectProblem problemOf(Object error);  // what an error means here
  @protected Future<void> run(Future<void> Function() action, {required bool Function() stale});
  @protected void notify();
}
```

Each controller still takes its own snapshot of the settings and decides
itself when an answer is stale. S3 counts field changes, since every field is
live; WebDAV counts actions, since it takes the user name and password only
when an action starts.

## 4. What stays apart

| Code | Why |
|---|---|
| Marker names and identity | S3 has one fixed name with an id inside, WebDAV puts the id in the name. Existing vaults depend on both. |
| The probes | They ask different questions: S3 records which conditions work and goes on without the others; WebDAV refuses a server that lacks one. |
| How a version becomes trusted | An S3 answer carries the version it will list. A WebDAV tag has to settle and is read back. |
| S3's conditions | A 501 turns one condition off for S3; WebDAV never writes without one. |
| The order of a batch | S3 sends puts before deletes and period files last. WebDAV sends in the engine's order. Moving WebDAV to S3's order would change its behaviour, so it is only noted here. No FlatPlan action needs it today: a save under a new name no longer deletes the old file. |
| Hidden names in a batch | S3 filters before it lists and may send nothing; WebDAV lists first in any case. |
| `FolderCheck` and `WebDavFolderState` | "Missing" means opposite things: created on first sync, or an error. |
| The `save()` of the forms, the reading of the stored secret, the suggested name | Each form does its own steps in between, and the translation PR may be editing these files. |
| `_run` of the git controllers | GitLab's keeps the previous error and drops no stale answer. One base for all five would change that. |
| Random ids | Five lines each, one counting bytes and one digits. |

## 5. Tests

- `boundedExchange` over fakes: a body at the limit and one byte over; a
  declared length over it (nothing read); the error limit in both directions
  (a small `maxBytes` does not cut an error, a large one does not raise the
  error's); each connection failure; a deadline before the answer and during
  it, after which nothing more is read; `abort` completed however it ends.
- `boundedExchange` over a loopback `HttpServer` and a real `IOClient`: an
  endless body, a gzip body that unpacks past the limit and a declared length
  over it each end with the connection closed; a plain request past its
  deadline still reaches the server whole; its late answer is dropped.
- Each provider: a file or object over its limit, the problem it becomes, and
  the pages of a listing together. S3: `NoSuchKey` still read on the marker;
  an oversized marker at sync and at connect; the probe's client keeps the
  limits.
- `staleNames`: an update, a create and a delete against a listing that
  moved on. `ConnectActions` with a small subclass.
- The existing provider, store, controller and form tests stay as they are and
  prove that nothing else changed. Only names that moved are edited in them.
- The integration targets for Gitea, Forgejo, GitLab, S3 and WebDAV.

## 6. Known limits

- A parsed answer takes more memory than its bytes. Measured: about 17 times
  for the worst JSON and 75 times for the worst XML. The limits bound it;
  they do not make it small.
- The limit of a git host is generous because a hostile answer and a large
  legitimate file look the same until they are read.
- A self-managed GitLab or Gitea can be set up to take files over 100 MiB.
  Such a file in a vault's folder now stops its sync with an unexpected
  answer.
- The git providers still leave a timed-out request running (section
  "Decisions").

## Sources

GitHub: [Get a blob](https://docs.github.com/en/rest/git/blobs),
[Get a tree](https://docs.github.com/en/rest/git/trees). GitLab:
[file limit on gitlab.com](https://docs.gitlab.com/user/free_push_limit/),
[avatar limit](https://gitlab.com/gitlab-org/gitlab/-/issues/554628). MinIO's
page of 50,000 keys: `maxObjectList` in old copies of its
`cmd/api-response.go`. The memory figures were measured on 2026-12-25 with
Dart 3.14.3 on Linux.
