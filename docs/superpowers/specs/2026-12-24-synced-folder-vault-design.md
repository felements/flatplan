# A dependable synced folder

Date: 2026-12-24
Status: design approved by delegation (the author handed design approval for
this stream to the session; see the storage handoff), reviewed by Fable,
implemented on `feat/synced-folder-vault` (see "Changed during
implementation"), and the whole branch reviewed by Fable ("Branch review")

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
3. **A dialog's edit is applied as the fields the person changed.** The
   category and planned payment dialogs today pass a whole object captured
   when the dialog opened. Once the screen can reload under an open dialog,
   that would write the old expense lists, and any field another device
   changed meanwhile, back. `updateCategory` and `updatePlannedExpense` take
   the dialog's snapshot and its result, and copy onto the category on screen
   only the fields that differ between the two; expense lists and check-offs
   always come from the period on screen. If the category or payment was
   deleted elsewhere meanwhile, the edit is not applied, and a message says
   so when the dialog closes.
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
9. **A user-picked folder that is missing, or whose period files all vanished
   at once, is "unavailable", never "empty".** An unplugged disk leaves no
   folder; an unmounted share often leaves an empty directory, the mount point.
   In both states nothing is written into the folder: saves wait, loads report
   the vault unavailable, and the check does not save first. The repository is
   not rebuilt, so what waits stays with it, and the vault comes back by itself
   once a check sees its files again. "Has held period files" is kept in the
   app's own area per vault, so the rule holds across a restart; and an edit
   made from a file is never saved into a user-picked folder that has no
   period file at all. A vault emptied on purpose looks the same; its
   unavailable view offers "Use this folder as it is", which forgets that the
   folder held period files and lets saves go ahead.
10. **A temporary file a crash left behind is kept as a side file.** It may
    hold the newest version of a period. Its name carries the name of its
    target, and once it is a minute old a load acts on it before saving
    anything: when the target is empty (the crash came between creating the
    file and renaming the content over it) the write is finished; when some
    period file already holds the same content, the temporary file is just
    removed; otherwise its content goes to a `.conflict-` side file first and
    the temporary file is removed after, so it is announced like any other
    copy and, in a remote vault, reaches the remote where the person can
    delete it. A leftover that does not read as a period is left alone and
    stays hidden. The age is the file's modification time, which a sync client
    may carry over from another device with another clock; acting on a live
    temporary file of another instance costs that instance one failed rename,
    which it retries, and a spare copy, never data.
11. **The check on focus also runs for remote vaults' mirrors**, and remote
    pulls reuse the same reload, which now also refreshes the category screen.
    The folder watch runs only for local vaults: only the sync engine writes a
    mirror, and it reports what it wrote.
12. **Waiting edits are written when the app loses focus, goes to the
    background or is asked to quit**, so a phone killing the app or a window
    closed within 500 ms of an edit loses nothing.
13. **An edit that may not reach the vault is kept in the app's own area**,
    one file per edit (`<app support>/vaults/<vault id>/unsaved-<key>.json`),
    with the name and hash of the file version it was made from (never a
    path: the adopting repository supplies its own location, so a disk that
    remounts elsewhere still takes its edits). It is written when a save
    fails, when the vault stops answering, when the app loses focus, goes to
    the background or is asked to quit, and when the repository is disposed;
    it is removed once the edit is saved. Every repository of the vault adopts
    the files it does not hold yet: at its first task, and whenever another
    repository of the vault (one being disposed, or one an edit reached after
    its disposal) writes one. An adopted edit is saved like any other:
    cleanly if the file still holds the version it was made from or the
    edit's own content, with a side file otherwise. Edits that reach a
    disposed repository one after another are each kept under their own key,
    the later one recorded as made from the earlier one's content, and are
    adopted oldest first, after the edits adopted earlier and before the
    live repository's own: the chain is saved in order with no side file
    between its links, and a newer link is never dropped as already held.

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
/// older than [age]. They never appear in [listFiles]; readString and delete
/// accept them.
Future<List<String>> listInterruptedWrites({Duration age = const Duration(minutes: 1)});

/// The file an interrupted write was meant for, when its name says.
String? targetOfInterruptedWrite(String name);

/// True when the folder can vanish under the app (a user-picked folder on a
/// removable disk or a share), so an empty listing may be a missing mount.
bool get mayVanish;
```

(The last two were added in the branch review, so the repository asks the
workspace instead of knowing `DirectoryWorkspace`.)

`DirectoryWorkspace(path, {changeListener, lock, createFolder = true})`:

- `createFolder: false` for a user-picked folder (the resolver knows: the path
  is outside the app's own area). Then a missing folder is an error,
  `WorkspaceFolderMissing(path)`, from `listFiles` and every write, instead of
  an empty list and a new folder.
- `writeString` and `writeStringIf` write `.flatplan-<random>~<target>.tmp`
  in the vault folder (without `~<target>` when the name would pass 200
  characters), flush it, and rename it over the target.
  `DirectoryWorkspace.targetOfTemporary(name)` reads the target back. On Linux, macOS,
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
  subscribes again on the next check, and when a check finds a folder back
  that was gone. Cancelling the stream cancels the folder watch.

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
of one vault never counts as clean in another, and it refuses to save a period
whose revisions all belong to another vault (a programming error, raised at
once). Each notifier keeps the repository its state was loaded from and
registers edits there, so an edit made in the instant after a vault switch goes
to the vault it was made in.

The invariant the notifiers keep: a period passed to `updatePeriod` is built
from `state.value` in the same synchronous turn, and `updatePeriod` records it
with `markEdited(state.value, updated)`. `updateDetails` and the
`CurrentPeriod` edit methods do the same. `updateCategory(before, after)`
copies onto the category on screen each of `name`, `description`, `type`,
`limit`, `isDailyAllowance` and `bigPurchaseThreshold` that differs between
the dialog's snapshot and its result, keeping the payments on screen;
`updatePlannedExpense(categoryId, before, after)` does the same for
`description`, `amount` and `dueDate`, keeping `isCompleted`. Both return
false, and change nothing, when the category or payment is no longer there.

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
- A save task saves the waiting edits in order, per period stopping at the
  first that fails. A failed save stays waiting, is announced
  (`PeriodSaveFailed`) when a period goes from saved to failing, and is retried
  after 2 s, 5 s, 15 s, then every 30 s, and on every flush, load and check.
  Every failing edit is also written to the vault's kept edit files (call 13)
  and removed from them once saved. A new repository adopts what those files
  hold before its first task, with the recorded file version as the edit's
  origin.
- A finished save removes exactly the edit it saved, by identity; an edit that
  replaced it while it was being written stays waiting.
- `flushPending()` is one queued task that saves every waiting edit; it
  completes once that task and the writes and removals of kept edit files
  it caused are done, since the app may quit right after it.
- `unsaved` lists the periods whose last save failed, with their problem, and
  each change of it is an event, so the views show it even while the vault
  cannot be read.
- A call to the vault that takes longer than 5 s (a hung network mount)
  raises `VaultNotResponding`, once per task; edits keep waiting meanwhile.
  Each call is timed, not the task, so a long load of a large vault on a slow
  share raises nothing while every read answers.

**Loading** (`loadAll`). One task: list the folder (a missing or emptied
user-picked folder ends the task with `WorkspaceFolderMissing` or
`VaultFolderEmptied` before anything is written), save every waiting edit,
promote old interrupted writes to side files (call 10), read, then put back
every edit still waiting (one registered while the task read, or one whose save
failed). The edit put back is the waiting period object itself, the last for its
id, so the next edit descends from it; it replaces the loaded period of that id,
or is added when no file holds it yet. A reload therefore never replaces a
period whose edit is not on disk. Loads requested before a queued load starts
join it and share its result, so a reload that invalidates the list, the
current period and each open category screen reads the vault once; a load
requested once it has started is queued after it.

Reading: every `.yaml` file is read and parsed; `.conflict-` files are no
longer skipped by name. Parsed periods are grouped by `id`; the main file of
each group is chosen by call 4, and the others become copies:

```dart
class PeriodCopy {
  final String fileName;        // the copy
  final String location;        // display path + file name
  final String mainFileName;    // the file FlatPlan shows and saves to
  final String periodId;
  final String periodName;      // the name in the main file
  final DateTime? copyLastModified;
  final DateTime? mainLastModified;
  final bool sameAsMain;        // the two parse to equal periods
}
```

`PeriodLoadResult` gains `copies` (sorted by file name). Files that do not
parse stay `PeriodLoadFailure`s, reserved as today; empty files are still
skipped (a crash between creating a file and renaming its content over it
leaves one). Each loaded period is tagged with `markRead`.

**Saving one edit** (a round; at most three rounds, plus three re-reads of an
unreadable target):

1. **Pick the target.** The file of the nearest revision of the period; else
   the file this repository last loaded or saved it in; then the file holding
   its id under the main-file rule; else a free new name. A candidate is
   skipped when it now holds another period's id. A file reserved after a
   failed load is skipped only while looking for another file (by id, or a
   new name): when it is the period's own file, it stays the target, and
   step 2 finds it unreadable and saves the edit beside it, so the edit never
   lands in an unrelated file.
2. **Read the target.**
   - Missing, in a user-picked folder whose period files are all gone, or
     that has no period file while the edit was made from one: not saved; the
     edit waits with `PeriodSaveVaultEmptied` (call 9).
   - Missing otherwise: clean. For a period that has a revision this
     re-creates a deleted file, which keeps the edit and loses nothing (the
     sync engine treats "deleted there, edited here" the same way).
   - Its hash is among `revisionsOf(period)`, or it already holds exactly the
     new content: clean.
   - It reads as a period with another id: back to step 1.
   - Empty: wait 200 ms and read again, up to three times (a sync client may
     be writing it); if it stays empty, another program may still be about to
     fill it, so it is left alone and the edit is saved aside. (The empty file
     a crash of FlatPlan leaves is finished by the load before, call 10.)
   - It cannot be read, or does not parse as a period: re-read the same way.
     If it stays so, leave the file alone, write the app's version to a free
     side file, and report the edit as saved aside.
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
     periodName, fileName, sideFileName, kind)` and returns it, with `kind`
     `keptMine` or `keptTheirs`.
5. **Three rounds** with the target changing under the save: the app's version
   goes to a free side file, and the outcome is `savedAside`, as for an
   unreadable target. The edit is always on disk somewhere. After a reload the
   side file is the period's only readable file when the target is unreadable,
   so the edit stays on screen; once the target reads again, it is the main
   file again and the copy list names the side file holding the edit.

Every outcome is an event on `PeriodRepository.events` (`PeriodSaved`,
`PeriodSaveConflict`, `PeriodSaveFailed`, `PeriodUnsavedChanged`,
`VaultNotResponding`), a sealed type the providers listen to. The legacy `<id>.yaml` delete goes
(call 5).

### 4. Noticing changes

**The record.** The repository keeps the content hash of every `.yaml` file as
the app last noticed it: set by the first load, updated by each change check
and by every write the repository makes (main and side files). Later loads do
not update it, so a change that a list reload happened to read first is still
reported to the editors.

**The check.** `changedFiles()` is a queue task. It lists the folder first. A
missing folder, a listing that fails (a dropped network mount answers with an
I/O error), and in a user-picked folder every recorded period file gone at
once, end the check with `VaultFolderGone`, keep the record and save nothing.
Otherwise it saves waiting edits, reads every `.yaml` file, returns the names
added, removed or changed against the record, and updates the record. A file
that cannot be read counts by a marker, so one that becomes readable is
reported.

**The monitor.** New `lib/src/storage/vault_change_monitor.dart`,
provider-free: subscribes to the workspace's hints. A hint starts a 300 ms
settle timer that each further hint restarts, but never past 2 s after the
first one. When it fires, or on `checkNow()`, it runs `changedFiles()`, one
check at a time with at most one queued. Changes call `onChanged`;
`VaultFolderGone` calls `onFolderGone` and starts a check every 30 s until one
succeeds, which then calls `onChanged`. When the hint stream ends (the folder
went away) the monitor checks at once; the next check subscribes again.

**The reload** (`reloadPeriods(invalidate)`, `lib/src/providers/period_reload.dart`,
taking `ref.invalidate` or `container.invalidate`): invalidate
`periodLoadResultProvider`, `currentPeriodProvider` and the whole
`periodProvider` family. Every load saves what is waiting and puts back what is
not yet on disk, so the reload needs no flush of its own.

**Where it runs.**

- Every period provider (`periodLoadResultProvider` and the three derived
  from it, `currentPeriodProvider`, `periodProvider`, `periodStatsProvider`,
  `currentPeriodStatsSyncProvider`) retries with `retryUnlessVaultUnavailable`:
  never `VaultUnavailable`, `WorkspaceFolderMissing` or `VaultFolderEmptied`,
  Riverpod's default otherwise. Riverpod's default retry would show loading
  instead of the unavailable view, and a derived provider that awaited the
  load while it failed would retry the raw error for ever. The views reach the
  cause through `rootError`, which unwraps Riverpod's `ProviderException`.
- Each provider that holds periods listens to the repository's events itself
  and invalidates itself, so it follows a save made after the screen that made
  it closed: `periodLoadResultProvider` on `PeriodSaved`, `PeriodSaveConflict`
  and `PeriodSaveFailed`; `currentPeriodProvider` on a debounced
  `PeriodSaved`, `PeriodSaveConflict` and `PeriodSaveFailed`; `periodProvider`
  on a `PeriodSaveConflict` of its period. A failed save re-reads too, because
  the load puts the waiting edit in place of its file's version: every screen
  then shows the edit, and an edit made on another screen builds on it rather
  than meeting it as a conflict.
- `saveNoticeProvider` is the stream of the repositories' events; `AppShell`
  shows a SnackBar for each one `periodSaveNoticeText` names (conflicts,
  failed saves, not responding). It is kept alive and follows each
  repository until its events end at the close of its disposal, so the save
  a vault makes on its way out (a switch within the debounce) is announced
  too. `unsavedEditsProvider` reads `unsaved` and
  reads again on `PeriodUnsavedChanged`; when there is no repository because
  the vault cannot be opened, it reads the vault's kept edits through
  `OpenVault.notes` (the resolver attaches them to every result, failures
  included) and names them with `PeriodSaveVaultUnavailable`. The dashboard
  shows it in every state, the unavailable one included.
- `periodRepositoryProvider` disposes the repository with it: `dispose()`
  saves what waits (at most 2 s) and keeps whatever is still not on disk in
  the kept edit files for the next repository.
- `vaultChangeMonitorProvider` builds a monitor for the open vault's
  repository, with the workspace's hints for a local vault and none for a
  remote one (the sync engine's mirror callback covers that). `onChanged` and
  `onFolderGone` both run `reloadPeriods`: the load then reports the folder
  missing or emptied, and the dashboard shows the vault as unavailable. When a
  load reports the folder missing or emptied first, the provider tells the
  monitor (`noteFolderGone()`), so the 30 s check starts either way and the
  vault comes back by itself.
- `SyncLifecycleBridge` keeps the monitor alive. `onResume` (desktop Flutter
  sends it when the window regains focus, mobile when the app returns) calls
  `checkNow()`; when the vault could not be opened at all
  (`VaultFolderMissing` or `VaultFolderDenied`, so there is no repository) it
  re-resolves the vault instead. `onInactive`, `onHide` and `onPause` call
  `flushPending()` before the remote push; `onExitRequested` awaits
  `flushPending()` (at most 2 s) and then lets the app quit. Each of these
  first calls `keepWaitingEdits()`, which writes every waiting edit to its
  kept edit file without waiting for the vault.
- The remote mirror's `onMirrorChanged` calls `reloadPeriods`, replacing
  today's `_reloadPeriods`, which kept the open period stale whenever another
  file changed and never refreshed the category screen. In
  `open_vault_provider.dart` only that callback, the private function and the
  imports it needs change (the three period-provider imports give way to
  `period_reload.dart`); the registry block stays as it is.

### 5. Announcing

- **Copies, dashboard:** `PeriodCopiesBanner`, laid out as `PeriodLoadBanner`
  in the tertiary container colours (a notice, not an error): "1 copy of a
  period file is in the vault" with "View copies", which opens Settings. The
  copies come from the load, so neither the banner nor the list shows while the
  vault is unavailable.
- **Copies, Settings, under the vault card:** `PeriodCopyList`. A hint says
  what the copies are and what to do. For a local vault: compare the copy with
  the period, enter anything missing in FlatPlan, then delete the copy from the
  vault folder. For a remote vault: delete it in the repository, and FlatPlan
  removes it here at the next sync. Each copy shows its file name (monospace)
  and "Copy of “December 2026”, changed Dec 24, 2:32 PM · FlatPlan shows
  2026-12-december.yaml, changed Dec 24, 2:05 PM", and, when the two hold the
  same data, "Holds the same data as the period: you can delete it."
- **Unsaved edits, dashboard, in every state:** `PeriodSaveFailureBanner` in
  the error colours, one line per period: "Changes to “December 2026” are not
  saved yet: the vault folder is missing. FlatPlan keeps these changes and saves them
  when it can."
- **Unavailable during a session:** the dashboard's existing unavailable view
  names the problem (folder missing, folder emptied: "The vault folder … has
  no period files any more. If it is on a disk or a network share, connect it
  again.") and gains "Check again", which reads the vault again (or
  re-resolves a vault that could not be opened). For an emptied folder it adds
  "If you emptied the folder on purpose, FlatPlan can start again in it." and
  "Use this folder as it is" (`acceptEmptyFolder()`, call 9). "Open vault
  settings" stays, as an outlined button beside them.
- **The sidebar** keeps its period list on screen while the periods are read
  again (`skipLoadingOnReload`), as the Stats page already did: outside changes
  now reload often, and a spinner in place of the list on each would flicker.
- **At the moment it happens:** a SnackBar from `AppShell`, which listens to
  `saveNoticeProvider`. Conflict, the app's version kept: "“December 2026” was
  also changed elsewhere. Your version is saved; the other one is kept in
  2026-12-december.conflict-2026-12-24-1432.yaml." The other version kept:
  "“December 2026” was changed elsewhere more recently, and that version is
  shown. Your change is kept in …". Saved aside: "2026-12-december.yaml could
  not be read or kept changing, so your change to “December 2026” was saved
  to … instead." A failed save: "Changes to “December 2026” could not be saved
  yet: …". Not responding: "The vault folder is not responding. FlatPlan keeps
  your changes and saves them when it answers." These are the cases where an
  edit the person just made may leave the screen or not reach the disk, so they
  are said there and then.
- **A dialog whose category or payment was deleted elsewhere:** the dialog
  closes, as after any save, and a SnackBar says "This category was removed
  elsewhere, so the change was not applied" (and the same for a planned
  expense). Kept open, the dialog would offer a save that can only fail again.

All texts go into `app_en.arb`; dates go through `AppFormats.dateTime()`. The
save problems are typed (`PeriodSaveProblem`: `PeriodSaveFolderMissing(path)`,
`PeriodSaveVaultEmptied(path)`, `PeriodSaveFailedWith(detail)`,
`PeriodSaveVaultUnavailable()`, in `lib/src/storage/period_save_problem.dart`)
and named by `periodSaveProblemText` in `period_texts.dart`;
`periodSaveNoticeText` there names the repository's events. `errorText` names
`WorkspaceFolderMissing` with the existing folder-missing text and
`VaultFolderEmptied` with its own.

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
- **`current_stats.md`** is rewritten by a device whose figures for "now"
  differ from the file's: on another day, and within a day when a payment
  crosses the overdue or upcoming boundary. A reload of an unchanged period on
  the same day changes only the "Generated" line, which is not a rewrite. A
  sync client may keep copies of it. It is derived, never a period, and not
  announced.
- **An edit made less than 500 ms before the system kills the app** without a
  lifecycle event is lost, as today. Every other unsaved edit is either on disk
  or in the kept edit files.
- **The emptied-folder rule needs a period file the app has seen once**, in
  any session since this version: a vault last opened by an older version,
  first opened again while its share is down, shows as empty, and a period
  created then is written under the mount point and hidden when the share
  returns. The empty sidebar makes the state visible, and the share's data is
  untouched.
- **A leftover temporary file that is not a period** (a cut-off write, a
  `current_stats.md` write) stays hidden in the folder.
- **Removing a remote vault** deletes its private area, kept edits included,
  as it already deletes the mirror's changes not pushed yet.
- **`current_stats.md`** is written only from loaded periods, so an
  unavailable vault gets none, and never into a folder that may vanish while
  it lists no period file (a share that dropped after the load).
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
- **Repository, availability:** an emptied user-picked folder: a waiting edit
  is not written, `loadAll` reports `VaultFolderEmptied`, the check saves
  nothing; the files come back and the edit is saved cleanly. The same for a
  missing folder. A call past 5 s raises `VaultNotResponding`; a long task of
  quick calls does not.
- **Repository, kept edits:** a failing edit is kept and removed once saved;
  waiting edits are kept on `keepWaitingEdits`, on a hung task and on dispose;
  a new repository adopts and saves them, cleanly when the file is unchanged or
  holds the edit itself, with a side file when it changed; an edit reaching a
  disposed repository is adopted by the live one; a restart during an outage
  keeps the edit waiting; "use as it is" lets it through.
- **Repository, interrupted writes:** an old temporary file holding a period
  becomes a side file and a copy; over an empty target it finishes the write;
  one matching a period file is removed; a fresh one, or one not holding a
  period, is left alone.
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
  keeps the expense and the limit that change made, and a dialog for a category
  deleted meanwhile changes nothing and says so; `flushPending` on inactive and exit; a
  missing folder re-resolves to `VaultFolderMissing` and back on resume; a
  conflict and a failed save reach `saveNoticeProvider`.
- **Widgets:** the copies banner and list (local and remote hints, the
  same-data line, an interrupted write), the unsaved banner, the SnackBars, the
  unavailable view's buttons for a missing and an emptied folder, the sidebar
  list kept during a reload; the translated layout sweep draws the banners,
  the list, the unsaved banner and the emptied-folder view in every language at
  both window sizes.

Where they are: `test/storage_test.dart` (workspace contract, side names,
lineage), `test/storage/` (`period_copies_test`, `period_save_conflict_test`,
`period_waiting_edits_test`, `period_availability_test`,
`period_changes_test`, `vault_change_monitor_test`,
`synced_folder_scenario_test`, over `period_fixtures.dart`),
`test/providers/period_notifier_saves_test.dart`,
`test/sync_lifecycle_bridge_test.dart`, `test/editor_dialogs_test.dart`,
`test/error_texts_test.dart`, `test/period_save_texts_test.dart`,
`test/period_copies_view_test.dart`, `test/dashboard_vault_folder_test.dart`,
`test/app_shell_save_notice_test.dart` and `test/translated_layout_test.dart`.

## File map

New: `lib/src/storage/period_lineage.dart`,
`lib/src/storage/period_save_problem.dart`,
`lib/src/storage/vault_notes.dart` (kept edits and "has held period files"),
`lib/src/storage/vault_change_monitor.dart`,
`lib/src/providers/period_reload.dart`,
`lib/src/providers/vault_change_monitor_provider.dart`,
`lib/src/providers/save_notice_provider.dart`,
`lib/src/components/period_copies.dart` (copies banner and list),
`lib/src/components/period_save_banner.dart` (unsaved banner).

Changed: `vault_workspace.dart`,
`vault_resolver.dart` (`createFolder`; `open` is async and attaches the
vault's notes to every result),
`period_repository.dart`, `conflict_policy.dart` (`theirsWin`, free side
names), `sync_engine.dart` (`_resolveConflict` uses both),
`current_period_provider.dart`, `period_notifier_provider.dart`,
`repository_provider.dart` (`retryUnlessVaultUnavailable`, dispose),
`all_periods_provider.dart` (copies), `period_stats_provider.dart` and
`current_period_stats_sync_provider.dart` (retry),
`open_vault_provider.dart` (the mirror callback and its imports),
`sync_lifecycle_bridge.dart`, `period_texts.dart`, `error_texts.dart`
(`rootError`), `category_dialog.dart` and `planned_expense_dialog.dart`
(field-level updates, the removed-elsewhere message), `app_shell.dart`,
`dashboard_view.dart`, `settings_view.dart`, `app_en.arb`,
`tool/l10n/allowlist.txt` (two programming-error messages), and the docs
listed in the handoff's step 4.

## Changed during implementation

Four points of the reviewed design changed while it was built, each for a
reason found then; none loosens a guarantee.

| Design said | Built | Why |
|---|---|---|
| `periodRepositoryProvider` subscribes to the events and invalidates the others. | Each period provider invalidates itself (§4). | A provider invalidating others keeps them alive and outlives a vault switch; listening in each one ties the subscription to that provider's life. |
| The dialog for a category removed elsewhere stays open. | It closes with a SnackBar (§5). | Kept open, it can only fail again; every other dialog save closes. |
| `unsavedEditsProvider` reads the repository. | It also reads the kept edits when there is no repository (§4). | A vault that cannot be opened has no repository, and its unsaved edits must still show. |
| A failed save is announced. | It also makes the period providers read again (§4). | Seen in the running app: the dashboard kept the file's version while the edit waited, so an edit made there would have met the waiting one as a conflict and left a side file. |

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

A second pass on 2026-12-24 confirmed those resolutions and found one more way
to lose data, one major and eight minor problems, all resolved above:

| # | Finding | Resolution |
|---|---|---|
| 1 | On an empty mount point, edits are saved under the mount and hidden when the share returns. | Call 9: the emptied state, honoured by save, load and check. |
| 2 | Re-resolving the vault orphans the repository holding unsaved edits; the unsaved banner cannot show while the load fails. | Call 9: folder loss no longer rebuilds; call 13: the kept edit files; §4: `unsavedEditsProvider` in every state. |
| 3 | Only the check reports a lost folder; I/O errors and `VaultFolderDenied` are not covered; no retry. | §4: check on stream end, every 30 s while gone, any listing failure; resume re-resolves on Denied too; "Check again". |
| 4 | A stale dialog still reverts the fields it carries; a deleted category is a silent no-op. | Call 3: only changed fields; false and a message. |
| 5 | Put-back needs exact rules. | §3: the object itself, appended when new, removal by identity. |
| 6 | A period of another vault is saved as new into this one. | §2: notifiers keep their repository; the repository refuses. |
| 7 | An unreadable target and three rounds get the wrong message. | §3: `savedAside`; §5 its text. |
| 8 | Interrupted writes: cannot name their period, mislabel stats writes, and in a remote vault cannot be deleted by the person. | Call 10: target in the name; promoted to a side file; non-periods left alone. |
| 9 | Unsaved edits are lost on quit; a no-loss option exists. | Call 13. |
| 10 | A hung mount blocks every task silently. | §3: `VaultNotResponding` after 5 s. |
| 11 | Wording: joining loads, "announced once", `current_stats.md`, the listener. | §3, §4 and Remaining gaps. |

A third pass on the delta found one more way to lose data, three major and
four minor problems, all resolved above:

| # | Finding | Resolution |
|---|---|---|
| 1 | After a restart during an outage, an adopted edit is written under the mount point. | Call 9: "has held period files" is kept per vault; an edit made from a file never goes into a folder with no period file; "Use this folder as it is". |
| 2 | An edit waiting but not failing is in no file when the vault hangs or the app quits. | Call 13: kept on not-responding, lifecycle, dispose; `keepWaitingEdits()`. |
| 3 | Two writers of one store file during a rebuild. | Call 13: one file per edit, adoption by key, late edits adopted by the live repository. |
| 4 | An adopted edit could be refused for its location. | Call 13: only name and hash are kept. |
| 5 | The age of a temporary file is unreliable across devices. | Call 10: why that costs no data; finish an empty target; drop a temp matching a file. |
| 6 | An empty target is overwritten without a side file. | §3 step 2: saved aside. |
| 7 | The period providers would retry the folder errors. | §4: no retry. |
| 8 | Remote vault removal, atomic store writes, the stats writer. | Remaining gaps; kept edit files are written through a workspace, atomically. |

## Branch review

A Fable subagent reviewed the whole branch on 2026-12-24: one critical, two
major and thirteen minor findings. All are fixed on the branch, each with a
test that fails without it:

| # | Finding | Fix |
|---|---|---|
| 1 | A build of `periodProvider` that a newer one replaced (a slow vault after a switch back) still set its repository, so later edits went to the vault left. | The build is told by `onDispose`, registered before its first await, and leaves the repository alone. |
| 2 | A period whose file failed to load was saved into another file of the vault (`-2.yaml`). | Step 1: a failed-load file stays the period's own target; the edit goes beside it. |
| 3 | A period of another vault reached a disposed repository unchecked. | The vault check runs first in `saveLater` and `savePeriod`. |
| 4 | A folder back after being gone was not watched again. | The monitor subscribes anew when a check finds it back. |
| 5 | A cancelled watch kept the folder watch running. | `watch()` cancels the inner watch. |
| 6 | A retried keptMine save wrote one more side file per round. | A side file still holding that content is reused. |
| 7 | Late edits reusing one key could drop the newer one; their order against adopted edits was loose. | Call 13: one key each, chained origins, adopted oldest first. |
| 8 | A failed change-mark left a temporary file; a failed create left an empty target. | Both are removed on the way out. |
| 9 | The exit flush did not wait for kept edit files to be removed. | `flushPending()` and dispose wait for them. |
| 10 | Several providers registered their clean-up after an await. | Registered before the first await; the monitor does not retry an unavailable vault. |
| 11 | A conflict met by a closing repository's last save reached no one. | `saveNoticeProvider` follows each repository until its events end. |
| 12 | The repository knew `DirectoryWorkspace` for interrupted writes and "may vanish". | `targetOfInterruptedWrite` and `mayVanish` on `VaultWorkspace` (§1). |
| 13 | A long task of quick calls was reported as "not responding". | Each call is timed (§3). |
| 14 | The new-period dialogs did not await the save, which now throws. | Awaited; no "created" message when the vault refuses it. |
| 15 | Test gaps: the unsaved-edits list, an edit during a reload, the monitor wiring, every replaced version kept. | Tests added. |
| 16 | Docs: stale notifier methods, a typo, a doubled sentence; a stats file into an emptied mount; locations with `/` on Windows. | Fixed; the stats writer skips such a folder; locations use the vault path's separator. |

S3 vaults (merged on `main` meanwhile) keep a `.flatplan-vault` marker in
their folder; a test pins that it is neither a period, a copy, a change nor a
temporary file.

A Fable recheck of these fixes found one more way to lose an edit, one major
and seven minor problems, and five tests that passed with their fix
reverted. All are fixed, and each new test was checked to fail without its
fix:

| # | Finding | Fix |
|---|---|---|
| 1 | A vault opened again while its old repository closed: an edit reaching the old one was merged into a kept edit the live one had adopted, saved and forgotten, and was lost. | From the first moment of `dispose` the repository is closing: such an edit is kept under its own key, made from the edit still waiting, and what waits is kept before the vault is tried, so adoption runs in order. |
| 2 | "Next period" in a vault that cannot be opened showed an endless spinner and kept nothing. | `setPeriod` fetches the repository first; the dialog says the period was not created and why (`periodDialogNotCreated`). |
| 3 | Two providers and the stats sync checked `ref.mounted`, which stays true from an invalidation until the rebuild. | A flag set in `onDispose`, as elsewhere. |
| 4 | A late edit made from one still waiting left a side file. | Covered by 1. |
| 5 | A vault call throwing before returning a future left its watchdog running. | `Future.sync`. |
| 6 | A call still hanging after the close kept an edit again. | Nothing is kept after the close. |
| 7 | Edits behind a failing one were not kept. | They are. |
| 8 | The edit-period dialog let a refused save go unhandled. | Caught; no "updated". |
| 9 | A re-opened vault could say one failure twice. | `saveNoticeProvider` says a failure once until its period saves. |

## Merged with main

`main` gained S3 and WebDAV vaults meanwhile (#50–#54), merged at `1793eb5`.
What they brought was checked against this design:

| What `main` brought | How it meets this design |
|---|---|
| `RetiringSchedulers`: a vault's scheduler outlives the vault being open until its last push ends; opening it again, resetting its journal and removing it wait for that. | The closing repository's last save writes into the same mirror and marks the same journal, so it is held there as well (`RetiringSchedulers.hold`). It starts when the vault closes: `openVaultProvider`'s `onDispose` closes the repository recorded for that opening (`attachRepository`, `closeRepository`) and holds the result, and the farewell push waits for it (`retire(after:)`), so an edit still on its debounce goes out with it; the repository's own `onDispose` does the same, and closing is idempotent. For a remote vault the hold lasts until the repository's last vault call has returned, even one that outlasted the 2 s flush (`whenQuiet`): its mirror is on the app's own disk, and a late write would mark a journal no engine reads any more. A folder the user picked has no journal, and a call into a share that went away may never return, so there the hold ends with the flush; a save that outlasted it writes nothing after the edit it was saving, and whoever waits for a later edit hears that it was kept. An opening of a remote vault, `restartSyncFromScratch` and a removal therefore never meet a repository still writing. Removing the open vault pushes while the vault is still open (its screens still read its repository, and its scheduler goes on should saving the registry fail); after the registry change it closes the repository, so an edit still waiting or made during that push lands in the mirror, pushes once more, and only then deletes the private area. `current_stats.md` is written on the repository's queue (`runQueued`), so it ends with the repository too. |
| `VaultWorkspace.folderExists()` | `_TimedWorkspace` forwards it, timed like every other call. |
| The engine forgets the baseline of an update that got no version. | The conflict branch (`theirsWin`, `freeConflictFileName`) is unchanged; the engine and repository tests run on the merge. |
| The `.flatplan-vault` (S3) and `.flatplan-vault-<16 hex>` (WebDAV) markers | Neither ends in `.yaml`: not a period, a copy, a change nor a temporary file; a test pins both names. |
| #51: amount fields read in the app language, shown with up to six decimals. | The dialogs save only the fields changed in them. An amount whose text is still the one the dialog wrote keeps the stored value, so a value with more decimals than the field shows is not counted as changed and cannot replace one another device set meanwhile. |
| `openVaultProvider` still checked `ref.mounted` after opening. | `live`, the flag its `onDispose` clears, as in the providers above. |

A Fable review of the merge found one major and five minor problems. All are
fixed, each new test checked to fail without its fix:

| # | Finding | Fix |
|---|---|---|
| 1 | Removing the open vault disposed its repository while the vault was still open: a reload during the farewell push read a disposed repository, and the period list showed an error. | The repository is closed only after the registry change (see the recheck below for the push that follows). |
| 2 | The hold ended with the 2 s flush; a write still hanging landed later and marked the old journal. | `whenQuiet` for remote vaults; a save that outlasted the close writes nothing after the edit it was saving. |
| 3 | A switch did not push an edit still on its debounce. | The farewell push waits for the repository's last save. |
| 4 | `current_stats.md` was written beside the queue. | `runQueued`. |
| 5 | Tests: `if (!live)` was not pinned; the marker test's interrupted-write check asserted nothing; `hold` had no unit test. | A replaced open that finishes before the rebuild (the window where `ref.mounted` still reads true); markers and the probes' leftover names checked with a real folder's rule; `hold` and `retire(after:)` tests. |
| 6 | Docs: the field shows six decimals, not eight; WebDAV's marker id is in its name. | Fixed. |

A Fable recheck of those fixes found one more major problem, one minor
regression, two test gaps and some wording; all are fixed, each new test
checked to fail without its fix:

| # | Finding | Fix |
|---|---|---|
| 1 | An edit made during a removal's farewell push was saved into the mirror, never pushed, then deleted with it: the push had already disposed the scheduler. | The scheduler is disposed only after the registry change, the repository's close and one more push. |
| 2 | A save that outlasted the close left `savePeriod` and `saveLater` callers of later edits waiting forever (a dialog never closing its subscription). | The close settles them: an error for `savePeriod` (the dialogs read it as kept), done for `saveLater`. |
| 3, 4 | The removal test did not pin the save before the push, nor the close after the registry change. | Two tests: an edit on its debounce, and an edit made during a slow push with the period list read meanwhile. |
| 5, 6 | "Nothing after the call it was in" is per edit; two comments promised more than they did. | Reworded. |
| 7 | The replaced-open test counted pulls after fixed waits. | The replaced open gets a remote of its own, which must see no call. |
