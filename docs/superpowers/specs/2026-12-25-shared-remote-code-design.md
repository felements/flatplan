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
field, problem kind or text, and nothing on the wire. One exception, for the
data's sake: a GitLab listing that names a next page FlatPlan cannot follow is
now an error (section 2, "Listings that never end").

## Decisions

| Question | Decision | Why |
|---|---|---|
| Where does the limit live? | **One function for all five providers**, `boundedExchange` in `lib/src/sync/http/bounded_exchange.dart`. It holds the deadline, the reading and the mapping of connection failures. | The deadline and the reading cannot be separated: an answer still arriving when the deadline passes must stop being read, or timed-out requests pile up in memory one per sync. The five `catch` lists for connection failures were the same code. |
| What counts against a limit? | **The bytes the app holds**, after `dart:io` has unpacked gzip. | A small gzip body can unpack to a thousand times its size. |
| How are chunks kept? | **Copied into one buffer.** | WebDAV keeps each chunk as an object of its own. Measured: 16 MiB sent one byte at a time costs about 930 MiB that way and about 20 MiB copied. |
| A declared length over the limit? | **Refused before the body is read.** | As WebDAV today. |
| Error answers? | **A limit of their own, 16 MiB, whatever the request's limit is.** Over it, the answer is an unexpected answer. | The marker's small limit must not cut an error body: `NoSuchKey` is read from it. An oversized error is never read by its status alone, because a 404 can mean "the folder is empty". |
| Is a git request aborted at the deadline? | **A read is, a write is not.** S3 and WebDAV abort both, as today. | A commit whose upload outlives 30 seconds on a slow line lands today, and the next pull adopts it; aborting would make every such push fail for good. A read cannot land anything, and has to be aborted: `dart:io` reads a run of `100 Continue` answers, and the body of a redirect it follows (GitLab's, until they were followed by hand), to their end before there is an answer to count. Measured: such a read went on taking 80 MiB a second after its timeout. |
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

The three git hosts send through `gitHostExchange`
(`lib/src/sync/git_host/git_host_exchange.dart`): it builds the request, makes a
read abortable, and turns an oversized answer into an unexpected one that names
the file, when one was asked for: "budget/export.yaml: an answer of more than …".

## 2. The limits

A limit must never stop a vault that works today, so each is above anything
the provider can legitimately answer.

| Provider | Answer | Limit | Largest legitimate answer |
|---|---|---|---|
| GitLab, Gitea / Forgejo, GitHub | a file; a folder listed without pages; the answer to a push where it repeats the files (Gitea) or lists the tree (GitHub) | 160 MiB | GitHub's blob API serves files up to 100 MB, and the free tier of gitlab.com takes files up to 100 MiB. GitHub and Gitea send them as base64 with a line break every 60 characters, each two bytes in JSON: 100 MiB becomes 137.8 MiB. Gitea answers a whole folder at once with about 1.5 KB for each file, so 160 MiB holds some 100,000 files, and answers a push with the files it was sent. GitHub cuts a tree at 100,000 entries itself. |
| the same | any other 2xx answer | 16 MiB | A page of at most 100 projects, branches or files, or one commit. A branch comes with its commit's message: there is room for 100 of 160 KB each. |
| the same | the pages of one listing together | 512 MiB | A million files at GitLab's 300 bytes for each. |
| GitLab | a project's avatar | 1 MiB | GitLab accepts avatars up to 200 KiB. The picker loads one per listed project at once. An avatar over the limit shows the initial, as one that fails to load does today. |
| S3 | an object | 4 MiB (`s3MaxObjectBytes`) | The listing already refuses a larger object, so only one that grew after the listing, or a false size, is cut. |
| S3 | the marker | 64 KiB (`s3MaxMarkerBytes`) | The marker is 33 bytes. |
| S3 | a listing page, and any other 2xx answer | 32 MiB | S3 allows 1000 keys a page of up to 1024 bytes each. With every byte escaped as `&quot;` and about 500 bytes of other fields, that is 6.7 MB. Old MinIO releases send up to 50,000 keys a page, about 18 MiB at 380 bytes a key. |
| S3 | the pages of one listing together | 512 MiB | The million keys the existing limit of 1000 pages allows, at up to 530 bytes for each. That limit alone allows 32 GiB. |
| WebDAV | a file; any other 2xx answer | 4 MiB; 16 MiB | Unchanged. |
| all | an error answer | 16 MiB | Error bodies are a few kilobytes. |

The git hosts' limit for a file is far above any budget file. The git stores
have no size limit of their own, so a repository folder that also holds a 20 MB
text file syncs today and has to go on doing so.

**Listings that never end.** GitLab names the next page itself, and FlatPlan
followed it for as long as it came. A host that answers nearly empty pages would
hardly ever reach a limit in bytes, while the vault can neither sync, switch nor
be removed. So a next page must come after the current one, and page 10,000 is
the last: a million files. That bounds the requests, not the time (section 6). A
next page that is no number used to end the listing quietly. It is an error now:
the pull deletes from the local copy what a listing leaves out, so a listing cut
short must never pass for a whole one.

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
- **Everything else:** `RemoteUnexpectedAnswer`, naming the file for a git
  host's file.

None of these deletes or overwrites anything: a pull that throws leaves the
mirror as it is. When the oversized answer is to a write, the write may have
landed. The sync then reports a failure, the files stay dirty, and the next
pull adopts what landed by its content, as after a lost connection.

## 3. What S3 and WebDAV share

| Code | Goes to | Used by |
|---|---|---|
| Deadline, abort, connection failures | `boundedExchange` | all five |
| `PinnedClient`, `certificateFingerprint`, `buildPinnedClient` | `lib/src/sync/http/pinned_client.dart` (from `git_host/`) | GitLab, Gitea, S3, WebDAV |
| `resolveLocation` (a `Location` made absolute) | `lib/src/sync/http/redirect_location.dart` | GitLab, Gitea, GitHub, S3, WebDAV |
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
| The order of a batch | S3 sends puts before deletes, and period files last among the puts, so that a batch that stops halfway is less likely to leave a conflict copy. WebDAV sends in the engine's order, where the same could help it. That would change its behaviour, so this PR leaves it and names it as a follow-up. |
| Hidden names in a batch | S3 filters before it lists and may send nothing; WebDAV lists first in any case. |
| `FolderCheck` and `WebDavFolderState` | "Missing" means opposite things: created on first sync, or an error. |
| The `save()` of the forms, the reading of the stored secret | Each form does its own steps in between. |
| The suggested name in the forms | The same few lines in each, but the translation PR may be editing these files, and they are not worth a conflict. |
| `_run` of the git controllers | GitLab's keeps the previous error and drops no stale answer, so one base for all five would change it. Gitea's and GitHub's could move onto `ConnectActions`, Gitea's with a second rule for what is stale (the server changed). They work, and this PR is about S3 and WebDAV, so they stay. |
| Random ids | Five lines each, one counting bytes and one digits. |

## 5. Tests

- `boundedExchange` over fakes: a body at the limit and one byte over; a
  declared length over it (nothing read); the error limit in both directions
  (a small `maxBytes` does not cut an error, a large one does not raise the
  error's); each connection failure; a deadline before the answer and during
  it, after which nothing more is read; `abort` completed however it ends.
- `boundedExchange` over a loopback server and a real `IOClient`, each ending
  with the connection closed: an endless body, a gzip body that unpacks past the
  limit, a declared length over it, a stalled answer, no answer at all (the
  upload is cut), a redirect with an endless body. A plain write past
  its deadline still reaches the server whole, and its late answer is dropped.
- Each git host: the three limits, the file named, a read aborted at the deadline
  and a write not; GitLab's next page named again, unreadable, or without end.
- S3: an object, a page and a listing over their limits; `NoSuchKey` still read
  on the marker; an oversized marker at sync and at connect; the probe's client
  keeps the limits.
- All five providers through the sync engine: an oversized answer to a listing,
  with the status that means "nothing there yet", deletes nothing; one to a write
  that landed keeps the edit waiting, and the next sync takes it as done without
  a conflict copy.
- `staleNames`: an update, a create and a delete against a listing that moved on.
  `ConnectActions` with a small subclass.
- The existing provider, store, controller and form tests stay as they are and
  prove that nothing else changed. Edited in them: names that moved, and the
  GitLab test that pinned the quiet end of a listing (section 2).
- The integration targets for Gitea, Forgejo, GitLab, S3 and WebDAV.

## 6. Known limits

- A parsed answer takes more memory than its bytes. Measured: about 17 times
  for the worst JSON and 75 times for the worst XML. The limits bound it;
  they do not make it small.
- The limit of a git host's file is generous because a hostile answer and a large
  legitimate file look the same until they are read.
- A self-managed GitLab or Gitea, or a paid group on gitlab.com, can hold files
  over 100 MiB. A text file in a vault's folder over 160 MiB on GitLab, or over
  about 116 MiB on Gitea, now stops that vault's sync and is named.
- A git write that never gets an answer keeps its connection, as before. What
  the server sends into it is dropped, not kept.
- Unpacking cannot be stopped inside one read of the socket: 1 MiB of gzip that
  arrives at once holds the app for about 0.4 seconds, though nothing of it is
  kept past the limit.
- A listing has an end, but no deadline of its own: each of its pages has 30
  seconds. A host that uses them all holds a GitLab listing for up to 83 hours,
  and an S3 listing, as before, for 8. One deadline for the whole listing would
  stop a slow vault that syncs today.
- An S3 object that declares no length is named with the size read so far, so
  the text can say 5 MB for a larger one.

## Sources

GitHub: [Get a blob](https://docs.github.com/en/rest/git/blobs),
[Get a tree](https://docs.github.com/en/rest/git/trees). GitLab:
[file limit on gitlab.com's free tier](https://docs.gitlab.com/user/free_push_limit/),
[avatar limit](https://gitlab.com/gitlab-org/gitlab/-/issues/554628). MinIO's
page of 50,000 keys: `maxObjectList` in old copies of its
`cmd/api-response.go`. The memory figures were measured on 2026-12-25 with
Dart 3.14.3 on Linux.
