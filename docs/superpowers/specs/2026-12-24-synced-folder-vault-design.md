# A dependable synced folder

Date: 2026-12-24
Status: design approved by delegation (the author handed design approval for
this stream to the session; see the storage handoff), reviewed by Fable,
awaiting the plan

## Summary

A local vault is often a folder that something else also writes: Syncthing,
Dropbox, Google Drive, OneDrive, iCloud or Nextcloud keeps it in step with a
second computer, or the user edits a file by hand. FlatPlan loses data there
today. A throwaway test on 2026-12-24 put two app instances over one folder and
showed two faults:

- **Overwrite.** The app reads a period once and never again. Another writer
  added an expense, then the open app added its own, and the first expense was
  gone from disk with no copy.
- **Duplicates.** `PeriodRepository.isConflictFile` knows only FlatPlan's own
  `.conflict-` files. A Syncthing `.sync-conflict-…` copy and a Dropbox
  "conflicted copy" each loaded as a period, so one period was listed three
  times.

This design makes every local vault safe to share with a sync client, with no
new vault kind and no setting:

1. Every period save checks that the file still holds a version the saved
   period was made from (or no file at all). If it holds anything else, the
   existing `ConflictPolicy` decides: the newest `last_modified` stays in the
   file, the other version is kept in a `.conflict-` side file.
2. The app notices outside changes: it watches the folder, checks again when
   the window regains focus, and re-reads what changed. Its own writes do not
   count. An edit not yet on disk is never replaced by a re-read.
3. Two files with the same period `id` are one period and a copy, whatever the
   sync client named the copy. The main file is chosen by a fixed rule, saves
   go to it, and the copies are announced with what to do. FlatPlan never
   deletes, renames or merges a copy.
4. Files are written atomically: a temporary file, then a rename.

The save check and the copy rules sit in the repository, under every vault, so
the mirror of a remote vault gets them too.

## Decisions

### Settled by the author or the handoff

| Question | Decision |
|---|---|
| Google Drive or iCloud providers? | None. Their desktop clients sync a folder, so a dependable folder vault covers them. |
| Conflict copies | Hidden and announced, never merged. Automatic merging of expenses is separate work. |
| Which version wins a conflict | The existing `ConflictPolicy`: newest `last_modified` wins, a missing timestamp means the app's version wins, the loser is kept as `<stem>.conflict-<yyyy-MM-dd-HHmm>.yaml`. |
| Scope | Every local vault. No new vault kind, no setting. |
| Mobile | Every choice must hold on Android and iOS. Change detection stays behind `VaultWorkspace`, so a later Android workspace over a content URI supplies its own. |

### Calls made in this design, open to correction

Each picks the option that cannot lose data.

1. **A save is checked against the versions the saved period descends from,
   not against "whatever the app read last".** See "Approaches considered": the
   simpler check overwrites an outside change whenever a list reload reads the
   file before the editor does.
2. **Waiting edits live in the repository, not in the notifiers.** The 500 ms
   debounce moves there, a failed save stays waiting and is retried, and every
   read of the vault first saves what is waiting and then puts back any edit
   still not on disk. A notifier cannot do this: `periodProvider(id)` is
   auto-disposed when the category screen closes, and its timer then fires
   on a disposed `ref`; and a reload has no way to reach another holder's
   timer.
3. **Edits merge fields into the period on screen.** The category and planned
   payment dialogs today pass a whole object captured when the dialog opened.
   Once the screen can reload under an open dialog, that would write the old
   expense lists back. `updateCategory` and `updatePlannedExpense` take only
   the fields a dialog edits; expense lists and check-offs come from the
   period on screen.
4. **The main file of a period with copies is the one with the shortest name,
   then the first in code-unit order.** Every sync client we know of makes its
   copy by adding to the original name (Syncthing `.sync-conflict-…`, Dropbox
   and Nextcloud `(… conflicted copy …)`, Google Drive ` (1)`, OneDrive
   `-<computer>`, iCloud ` 2`, FlatPlan `.conflict-…`), so the original wins,
   whatever language the client writes in. It also holds for an old
   `<id>.yaml` name and its copies. A hand-made copy with a shorter name, such
   as `dec.yaml` beside `2026-12-december.yaml`, does become the main file; the
   announcement then names the longer file as the copy, and both stay on disk.
   A lone `.conflict-` file loads as the period: its data stays on screen
   rather than hidden.
5. **The automatic delete of a legacy `<id>.yaml` file is removed.** Next to a
   current file it is a copy, and FlatPlan never deletes a copy. Alone it is
   the period's file, and saves already go to it.
6. **A side file never replaces another file.** New files are created
   exclusively; if the minute-stamped side name is taken, `-2`, `-3`, … is
   appended. The sync engine gets the same fix: today two conflicts on one file
   within a minute overwrite the first side file.
7. **The conditional write is part of `VaultWorkspace`** (`writeStringIf`):
   the file is compared with what the check read right before the rename, and
   in a remote vault's mirror under the lock the sync engine takes.
8. **A file that does not read as a period is never resolved by the policy.**
   It may be another program's write in progress. FlatPlan reads it again a
   few times; if it stays unreadable, the file is left alone and the app's
   version goes to a side file.
9. **A missing user-picked folder is "vault unavailable", never "empty".** The
   workspace does not recreate it, the check re-resolves the vault so the
   existing "folder missing" screen shows, and the vault reopens by itself when
   the window regains focus with the folder back. If every period file vanishes
   at once from a folder that is still there (an empty mount point), the check
   keeps what is on screen rather than reloading an empty vault.
10. **A leftover temporary file is never deleted automatically, and it is
    announced.** It exists only after a crash in the middle of a write and may
    hold the newest version. Listings skip it; the copy list names it once it
    is a minute old.
11. **The check on focus also runs for remote vaults' mirrors**, and remote
    pulls reuse the same reload, which now also refreshes the category screen.
    The folder watch runs only for local vaults: only the sync engine writes a
    mirror, and it reports what it wrote.
12. **Waiting edits are written when the app loses focus, goes to the
    background or is asked to quit**, so a phone killing the app or a window
    closed within 500 ms of an edit loses nothing.

## Approaches considered

### Detecting a stale save

**A. Compare with what the repository last read or wrote of the file.** One
map of content hashes in `PeriodRepository`. Rejected: the repository is read
by several providers. When an outside change arrives, the period list reloads
and records the new content, while the category screen still holds the old
period with an edit pending. The pending save then matches the map and writes
the old period plus its edit over the other writer's expense: the original
fault, narrowed but not gone.

**B. Keep the base version in the notifier.** Each `PeriodNotifier` remembers
the hash of the file version it loaded and passes it to `savePeriod`.
Rejected: a reload refreshes the notifier's base while an edit made before the
reload is still waiting, and that edit then saves against the new base. There
are also two holders of a period (`currentPeriodProvider` and
`periodProvider(id)`), each with its own idea of the base. (Riverpod 3.5 keeps
a notifier across rebuilds, CHANGELOG 3.0.0-dev.16; the auto-disposed category
notifier still dies when its screen closes.)

**C. Lineage on the period value (chosen).** The repository tags each period it
reads with the revision it came from. An edit in a notifier records that the
new period was made from the one on screen. A save is clean when the file holds
the revision of the saved period or of one of its ancestors, or does not exist:
writing it then loses nothing. The check follows the value wherever it travels:
an edit made while a reload runs, a timer that fires after its screen closed, a
second holder of the same period. A period with no recorded origin (a new
period from the rollover) is clean only when its file does not exist yet.

### Noticing outside changes

**Polling every few seconds.** Simple and reliable on network mounts, but it
reads the vault forever while the app is open, and on a phone it costs battery.
Rejected as the only mechanism.

**Comparing modification times.** Cheap, but some file systems keep a 2 s
resolution, and a sync client may restore the original time. Rejected.

**Watching the folder for hints, checking on focus, and comparing content
(chosen).** `dart:io` watching uses inotify, FSEvents or ReadDirectoryChangesW
and works on desktop and in an Android app's own folders. Network mounts do not
report changes, so the app also checks when the window regains focus, which is
when a person on another computer has just finished. A hint only starts a
check; the check reads every period file (a vault holds a dozen small files)
and compares content hashes with what the app last noticed. The app's own
writes update that record when they land, so they never count.

### Recognizing copies

**By name patterns of each sync client.** Rejected: the list is open-ended,
Dropbox and others translate the words into the user's language, and
OneDrive's suffix is a machine name.

**By content (chosen).** Two files with the same period `id` are one period and
a copy. It needs no list and works in any language. Ids are UUIDs, so two real
periods never share one.

## Design

### 1. Workspace

`lib/src/storage/vault_workspace.dart`. Three new methods on `VaultWorkspace`:

```dart
/// Writes [content] to [name] only if the file holds exactly [expected]
/// right before it is replaced; null means the file must not exist, and the
/// name is then taken exclusively. Returns false and writes nothing otherwise.
Future<bool> writeStringIf(String name, String content, {required String? expected});

/// Hints that files may have changed. A hint is not a list of changes, and
/// it may also follow this workspace's own writes. It may never fire: some
/// file systems cannot be watched, and the app checks on focus as well.
Stream<void> watch();

/// Files a write left behind when the app stopped in the middle of it,
/// older than [age]. They never appear in [listFiles].
Future<List<String>> listInterruptedWrites({Duration age = const Duration(minutes: 1)});
```

`DirectoryWorkspace(path, {changeListener, lock, createFolder = true})`:

- `createFolder: false` for a user-picked folder (the resolver knows: the path
  is outside the app's own area). Then a missing folder is an error,
  `WorkspaceFolderMissing(path)`, from `listFiles` and every write, instead of
  an empty list and a new folder.
- `writeString` and `writeStringIf` write `.flatplan-<random>.tmp` in the
  vault folder, flush it, and rename it over the target. On Linux, macOS,
  Android and iOS the rename is atomic on one file system (POSIX `rename`); on
  Windows Dart's `File.rename` replaces the target in one call, which this
  session cannot test (the registry's `vaults.json` write already relies on
  it). `writeStringIf` reads the target after the temporary file is written;
  with `expected: null` it creates the target exclusively
  (`File.create(exclusive: true)`) instead. On a match it calls the change
  listener, then renames; on a mismatch it deletes its temporary file and
  returns false. A failed rename deletes the temporary file (and an empty
  target it created) and rethrows; on Windows it is retried twice after 50 and
  100 ms first, because a sync client reading the file can hold it open. All of
  it runs under the vault's `Lock` when one is given, as writes do today.
- `listFiles` skips `.flatplan-*.tmp`. A temporary name never ends in `.yaml`,
  so it never loads as a period, and the sync engine never pushes one.
- `watch` maps `Directory.watch()` to hints, swallows its errors, and is empty
  when `FileSystemEntity.isWatchSupported` is false or the folder does not
  exist. The stream ends if the folder goes away; the monitor (section 4)
  subscribes again on the next check.

`MemoryWorkspace` compares in memory, emits a hint after every write and
delete, as a real watcher would, and has `notifyChanged()` for a test that
changes `files` directly. It has no interrupted writes.

### 2. Lineage

New `lib/src/storage/period_lineage.dart`, provider-free:

```dart
/// A version of a period file: where it was ([location], the vault's display
/// path, and [fileName]) and its content hash.
class PeriodRevision { final String location; final String fileName; final String hash; }

void markRead(Period period, PeriodRevision revision);
Period markEdited(Period original, Period edited);   // returns [edited]
void markWritten(Period period, PeriodRevision revision);
Iterable<PeriodRevision> revisionsOf(Period period); // nearest first
bool descendsFrom(Period later, Period earlier);
```

An `Expando` attaches a small node to each period object: its revision, if it
was read or written, and the node of the period it was made from. Identity, not
`==`, keys it, so two equal periods keep separate histories. `markEdited(p, p)`
does nothing. When a node is written, its link to older nodes is cut: a later
save of a descendant finds that revision first, and if the file has meanwhile
gone back to an older version of ours, someone reverted it, and treating that
as a conflict keeps both. Memory stays bounded by the edits since the last
save. The repository only accepts revisions of its own `location`, so a period
of one vault never counts as clean in another.

The invariant the notifiers keep: a period passed to `updatePeriod` is built
from `state.value` in the same synchronous turn, and `updatePeriod` records it
with `markEdited(state.value, updated)`. `updateDetails` and the
`CurrentPeriod` edit methods do the same. `updateCategory(Category)` copies
`name`, `description`, `type`, `limit`, `isDailyAllowance` and
`bigPurchaseThreshold` onto the category on screen, keeping its payments;
`updatePlannedExpense(categoryId, PlannedExpense)` copies `description`,
`amount` and `dueDate`, keeping `isCompleted`.

### 3. Repository

**One queue.** `PeriodRepository` runs all its disk work as tasks on one serial
queue: loads, saves, change checks. A task never waits for another task; work
that needs saving and reading does both inside one task.

**Waiting edits.** Per period id, an ordered list of edits not yet on disk.

- `saveLater(period, {delay = 500 ms})` registers synchronously. If the last
  waiting edit of that period is an ancestor of `period`, `period` replaces it
  and its timer restarts; otherwise `period` waits after it, and both are saved
  in order (the later one then meets the earlier one's file and is checked
  against it). Returns a future that completes when its edit, or the edit that
  replaced it, is first saved or first fails.
- `savePeriod(period)` registers the same way with no delay, queues a save
  task, and returns its outcome (`Future<PeriodSaveConflict?>`). An immediate
  save of a descendant (`updateDetails` builds on the waiting edit) replaces
  the waiting edit.
- A save task saves the waiting edits in order. A failed save stays waiting,
  is announced once (`PeriodSaveFailed`), and is retried after 2 s, 5 s, 15 s,
  then every 30 s, and on every flush, load and check.
- `flushPending()` is one queued task that saves every waiting edit; it
  completes with that task.

**Loading** (`loadAll`). One task: save every waiting edit, read, then put back
every edit still waiting (one registered while the task read, or one whose save
failed) in place of what the file said. A reload therefore never replaces a
period whose edit is not on disk. Loads queued together share one task and one
result, so a reload that invalidates the list, the current period and each open
category screen reads the vault once.

Reading: every `.yaml` file is read and parsed; `.conflict-` files are no
longer skipped by name. Parsed periods are grouped by `id`; the main file of
each group is chosen by call 4, and the others become copies:

```dart
class PeriodCopy {
  final String fileName;        // the copy
  final String location;        // display path + file name
  final String? mainFileName;   // the file FlatPlan shows and saves to; null for an interrupted write of no loaded period
  final String? periodId;
  final String? periodName;     // the name in the main file
  final DateTime? copyLastModified;
  final DateTime? mainLastModified;
  final bool sameAsMain;        // the two parse to equal periods
  final bool interruptedWrite;  // a `.flatplan-*.tmp` left by a crash
}
```

`PeriodLoadResult` gains `copies` (sorted by file name) and `unsaved`
(`PeriodSaveFailure(periodId, periodName, problem)` for each edit whose last
save failed). Files that do not parse stay `PeriodLoadFailure`s, reserved as
today. Each loaded period is tagged with `markRead`.

**Saving one edit** (a round; at most three rounds, plus three re-reads of an
unreadable target):

1. **Pick the target.** The file of the nearest revision of the period; else
   the file this repository last loaded or saved it in; then the file holding
   its id under the main-file rule; else a free new name. A candidate is
   skipped when it is reserved after a failed load or now holds another
   period's id.
2. **Read the target.**
   - Missing: clean. For a period that has a revision this re-creates a
     deleted file, which keeps the edit and loses nothing (the sync engine
     treats "deleted there, edited here" the same way).
   - Its hash is among `revisionsOf(period)`, or it already holds exactly the
     new content: clean.
   - It reads as a period with another id: back to step 1.
   - It cannot be read, or does not parse as a period: wait 200 ms and read
     again, up to three times. If it stays so, leave the file alone, write the
     app's version to a free side file, and report a conflict where the file's
     version stays.
   - Otherwise: a conflict (step 4).
3. **Clean:** `writeStringIf(target, content, expected: what was read)`; on
   success `markWritten`, record the hash (section 4), report `PeriodSaved`.
   If the file changed in between, back to step 1.
4. **Conflict.** `ConflictPolicy.theirsWin(name, mine, theirs)`, a new method
   holding the rule the engine uses today (and the engine calls it too),
   compares the two `last_modified` values.
   - **The app's version wins:** the file's content goes to a free side file
     (`writeStringIf(side, theirs, expected: null)`, the next free name if it
     returns false), then the period goes to the target with
     `writeStringIf(target, content, expected: theirs)`, then `markWritten`.
     If the target changed yet again, back to step 1; the side file already
     holds the version it replaced.
   - **The file's version wins:** the period goes to a free side file and the
     target is left alone. The period's lineage is not moved to the side file,
     so a later save of the same edit history is checked against the target
     again.
   - Either way the repository reports `PeriodSaveConflict(periodId,
     periodName, fileName, sideFileName, kept: mine | theirs)` and returns it.
5. **Three rounds** with the target changing under the save: the app's version
   goes to a free side file and the outcome is a conflict where the file's
   version stays. The edit is always on disk somewhere.

Every outcome is an event on `PeriodRepository.events`
(`PeriodSaved(periodId, debounced)`, `PeriodSaveConflict`, `PeriodSaveFailed`),
a sealed type the providers listen to. The legacy `<id>.yaml` delete goes
(call 5).

### 4. Noticing changes

**The record.** The repository keeps the content hash of every `.yaml` file as
the app last noticed it: set by the first load, updated by each change check
and by every write the repository makes (main and side files). Later loads do
not update it, so a change that a list reload happened to read first is still
reported to the editors.

**The check.** `changedFiles()` is a queue task. It saves waiting edits, reads
every `.yaml` file, returns the names added, removed or changed against the
record, and updates the record. A file that cannot be read counts by a marker,
so one that becomes readable is reported. Two outcomes are not changes: a
missing folder (`WorkspaceFolderMissing`, reported to the caller as
`VaultFolderGone`) and every recorded file gone at once from a folder that is
still there (the record is kept and nothing is reported).

**The monitor.** New `lib/src/storage/vault_change_monitor.dart`,
provider-free: subscribes to the workspace's hints. A hint starts a 300 ms
settle timer that each further hint restarts, but never past 2 s after the
first one. When it fires, or on `checkNow()`, it runs `changedFiles()`, one
check at a time with at most one queued. Changes call `onChanged`; a missing
folder calls `onFolderGone`. If the hint stream has ended, `checkNow()`
subscribes again.

**The reload** (`reloadPeriods(container)`, `lib/src/providers/period_reload.dart`):
invalidate `periodLoadResultProvider`, `currentPeriodProvider` and the whole
`periodProvider` family. Every load saves what is waiting and puts back what is
not yet on disk, so the reload needs no flush of its own.

**Where it runs.**

- `periodRepositoryProvider` listens to the repository's events: a debounced
  `PeriodSaved` invalidates `periodLoadResultProvider` and
  `currentPeriodProvider` (the notifiers did this before, and failed when the
  category screen had closed); `PeriodSaveConflict` runs `reloadPeriods` and
  sets `saveNoticeProvider`; `PeriodSaveFailed` invalidates the list and sets
  `saveNoticeProvider`. It calls `flushPending()` on dispose.
- `vaultChangeMonitorProvider` builds a monitor for the open vault's
  repository, with the workspace's hints for a local vault and none for a
  remote one. `onChanged` runs `reloadPeriods`; `onFolderGone` invalidates
  `openVaultProvider`, whose resolver then reports `VaultFolderMissing`.
- `SyncLifecycleBridge` keeps the monitor alive. `onResume` (desktop Flutter
  sends it when the window regains focus, mobile when the app returns) calls
  `checkNow()`, or re-resolves the vault when it is open with
  `VaultFolderMissing`. `onInactive`, `onHide` and `onPause` call
  `flushPending()` before the remote push; `onExitRequested` awaits
  `flushPending()` (at most 2 s) and then lets the app quit.
- The remote mirror's `onMirrorChanged` calls `reloadPeriods`, replacing
  today's `_reloadPeriods`, which kept the open period stale whenever another
  file changed and never refreshed the category screen. Only that callback and
  the private function change in `open_vault_provider.dart`; its imports of
  providers and the registry block stay as they are.

### 5. Announcing

- **Copies, dashboard:** `PeriodCopiesBanner`, laid out as `PeriodLoadBanner`
  in the tertiary container colours (a notice, not an error): "1 period file
  has a copy in the vault" with "View details", which opens Settings.
- **Copies, Settings, under the vault card:** `PeriodCopyList`. A hint says
  what the copies are and what to do. For a local vault: compare the copy with
  the period, enter anything missing in FlatPlan, then delete the copy from the
  vault folder. For a remote vault: delete it in the repository, and FlatPlan
  removes it here at the next sync. Each copy shows its file name (monospace)
  and "Copy of “December 2026”, changed Dec 24, 2:32 PM · FlatPlan shows
  2026-12-december.yaml, changed Dec 24, 2:05 PM", and, when the two hold the
  same data, "Holds the same data as the period: you can delete it." An
  interrupted write reads "A save of “December 2026” stopped half-way and left
  this hidden file. It may hold a newer version than the period."
- **Unsaved edits, dashboard:** `PeriodSaveFailureBanner` in the error colours,
  one line per period: "Changes to “December 2026” are not saved yet: the
  vault folder is missing. FlatPlan keeps trying."
- **At the moment it happens:** a SnackBar from `AppShell`, which listens to
  `saveNoticeProvider`. Conflict, the app's version kept: "“December 2026” was
  also changed elsewhere. Your version is saved; the other one is kept in
  2026-12-december.conflict-2026-12-24-1432.yaml." The other version kept:
  "“December 2026” was changed elsewhere more recently, and that version is
  shown. Your change is kept in …". A failed save: "Changes to “December 2026”
  could not be saved: …". These are the cases where an edit the person just
  made may leave the screen, so they are said there and then.

All texts go into `app_en.arb`; dates go through `AppFormats.dateTime()`. The
save problems are typed (`PeriodSaveProblem`: `PeriodSaveFolderMissing(path)`,
`PeriodSaveFailedWith(detail)`, in `lib/src/storage/period_save_problem.dart`)
and named by `periodSaveProblemText` in `period_texts.dart`. `errorText` names
`WorkspaceFolderMissing` with the existing folder-missing text.

## Remaining gaps

- **The instant between comparison and rename.** A program that replaces an
  existing file in the microseconds between `writeStringIf`'s comparison and
  its rename loses its write. File systems offer no compare-and-swap for
  replacing, and sync clients take no locks; new files and side files are
  created exclusively and have no such gap. Every sync client named above keeps
  its own file history.
- **A hand edit that does not touch `last_modified`** loses the conflict to an
  app edit made after it and is kept as the side file. It only conflicts when
  the app saved between the hand edit and the next check.
- **`last_modified` is local wall time without an offset**, so across time
  zones or a daylight-saving change "newest" is by wall clock. Both versions
  are kept either way.
- **`current_stats.md`** is rewritten by each device that reloads a period on
  another day than the file was generated; on the same day the content differs
  only in its "Generated" line and is not rewritten. A sync client may then
  keep copies of it. It is derived, never a period, and not announced.
- **Edits pending while a user-picked folder vanishes** stay in the memory of
  that vault's repository and are retried until the folder returns; if the app
  quits first they are lost. The dashboard says they are not saved.
- **iOS:** `dart:io` watching may be unsupported; then only the focus check and
  the save check remain. A picked iCloud folder will need a security-scoped URL
  and file coordination; on older systems an evicted file is a
  `.name.yaml.icloud` stub, so the period vanishes until downloaded, and a save
  meanwhile re-creates it; iCloud then keeps two files, which are recognized
  as one period and a copy.
- **Android content URIs** need their own workspace: `watch` through a content
  observer, and a write of their own, since the Storage Access Framework cannot
  rename over a file.
- **Parallel branches:** `VaultWorkspace` gains abstract methods, so a
  workspace implementation or fake added on another branch must implement them
  after the merge. This tree has only `DirectoryWorkspace` and
  `MemoryWorkspace`, and every test fake extends the latter.

## Testing

- **Workspace contract**, both implementations: `writeStringIf` writes only on
  a match and creates only when `expected` is null; the change listener is not
  called on a mismatch. Directory: no temporary file is left or listed; a
  leftover is listed by `listInterruptedWrites` once old enough; `watch`
  reports a file written by another handle; a missing user-picked folder throws
  `WorkspaceFolderMissing` on list and write and is not created.
- **Lineage:** descendants, siblings, cut on write, equal but distinct periods,
  `markEdited(p, p)`, another location.
- **Repository, copies:** Syncthing, Dropbox (English and Russian), Nextcloud,
  Google Drive and OneDrive names, in any listing order; an old `<id>.yaml`
  beside its Syncthing copy stays the main file; a lone `.conflict-` file
  loads; an unparseable copy is a load failure; an interrupted write is listed.
- **Repository, saves:** clean after load, after its own earlier save, for an
  edit of an edit made while the first save ran; conflict with the app newer,
  older, or a timestamp missing; a target that cannot be read, that is empty,
  that is cut off and then completes within the re-reads; identical content is
  no conflict; a taken side name gets `-2`; a target changed between check and
  write; three changes in a row end with the app's version in a side file; a
  target holding another id is re-picked; a deleted file is re-created.
- **Repository, waiting edits:** `saveLater` replaces a waiting ancestor, waits
  behind a non-ancestor; `savePeriod` of a descendant replaces it; a failed
  save stays waiting, is retried, and is put back by `loadAll`; an edit
  registered while `loadAll` reads is in its result; loads queued together
  read once; no task waits on the queue it runs on.
- **Repository, changes:** own writes are not reported; outside writes, new
  and removed files are; a list reload in between does not hide a change; a
  missing folder reports `VaultFolderGone`; every file gone at once reports
  nothing and keeps the record.
- **The handoff's scenario as a regression test:** two repositories over one
  real temporary folder. A loads; B adds an expense; A adds its own: both
  expenses are on disk, one in a side file. With the monitor, A's screen shows
  B's expense before A edits.
- **Sync engine:** two conflicts on one file within a minute keep both side
  files.
- **Providers:** a hint or a resume check reloads the open period; an edit
  made while its period reloads stays on screen and on disk, and so does a
  second edit within 500 ms; a category dialog opened before an outside change
  keeps the expense that change added; `flushPending` on inactive and exit; a
  missing folder re-resolves to `VaultFolderMissing` and back on resume; a
  conflict and a failed save reach `saveNoticeProvider`.
- **Widgets:** the copies banner and list (local and remote hints, the
  same-data line, an interrupted write), the unsaved banner, the SnackBars; the
  translated layout sweep draws the banners and the list in every language at
  both window sizes.

## File map

New: `lib/src/storage/period_lineage.dart`,
`lib/src/storage/period_save_problem.dart`,
`lib/src/storage/vault_change_monitor.dart`,
`lib/src/providers/period_reload.dart`,
`lib/src/providers/vault_change_monitor_provider.dart`,
`lib/src/providers/save_notice_provider.dart`,
`lib/src/components/period_copies.dart` (copies banner and list, unsaved
banner).

Changed: `vault_workspace.dart`, `vault_resolver.dart` (`createFolder`),
`period_repository.dart`, `conflict_policy.dart` (`theirsWin`, free side
names), `sync_engine.dart` (`_resolveConflict` uses both),
`current_period_provider.dart`, `period_notifier_provider.dart`,
`repository_provider.dart`, `all_periods_provider.dart` (copies and unsaved),
`open_vault_provider.dart` (the mirror callback only),
`sync_lifecycle_bridge.dart`, `period_texts.dart`, `error_texts.dart`,
`category_dialog.dart` and `planned_expense_dialog.dart` (unchanged calls, new
semantics), `app_shell.dart`, `dashboard_view.dart`, `settings_view.dart`,
`app_en.arb`, and the docs listed in the handoff's step 4.

## Design review

A Fable subagent reviewed the first draft on 2026-12-24 and found three ways to
lose data, five major and eight minor problems. All are resolved above:

| # | Finding | Resolution |
|---|---|---|
| 1 | A dialog opened before a reload writes its stale category back, and the save counts as clean. | Call 3: field-level `updateCategory` and `updatePlannedExpense`; the invariant in §2. |
| 2 | An edit made while a reload reads leaves the screen; a second edit within 500 ms erases it. | §3: `saveLater` replaces only an ancestor; `loadAll` puts waiting edits back; synchronous registration. |
| 3 | A failed save is forgotten and the next reload discards the edit. | §3: failed saves stay waiting and are retried; loads put them back; §5 announces them. |
| 4 | The serial queue as written deadlocks. | §3: a task never waits on the queue; flush and read in one task. |
| 5 | A vanished folder reads as every period deleted, and a save recreates the folder. | Call 9, §1 `createFolder`, §4 `VaultFolderGone`. |
| 6 | An old `<id>.yaml` loses the main-file rank to its own sync-client copies. | Call 4: shortest name only. |
| 7 | An unreadable or half-written target has no defined path, and the policy overwrites a write in progress. | Call 8, §3 step 2; exclusive create for new files. |
| 8 | The Riverpod premise was wrong for 3.5: notifiers are kept across rebuilds. | Call 2 and approach B reworded. |
| 9 | No flush when the app leaves the foreground or quits. | Call 12, §4. |
| 10 | Restart points, skipped candidates, `markWritten` after the app wins, `markEdited(p, p)`. | §3 steps, §2. |
| 11 | Nobody refreshes the other holders after a save made after the screen closed. | §4: the repository provider listens to `PeriodSaved`. |
| 12 | A leftover temporary file is an unannounced copy. | Call 10, §1 `listInterruptedWrites`, §5. |
| 13 | Every device rewrites `current_stats.md` after a reload. | Remaining gaps: only on another day than the file was generated. |
| 14 | One hint costs a read per provider; the settle timer may starve. | §3: queued loads share one read; §4: settle capped at 2 s. |
| 15 | Mobile and policy notes missing; lineage is global. | Remaining gaps; §2 scopes revisions to a location. |
| 16 | Shared files: keep the `open_vault_provider.dart` change to the callback. | §4 "Where it runs". |
