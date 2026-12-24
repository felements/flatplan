# A dependable synced folder — implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A local vault that another program also writes (a sync client, a text editor) never loses a change: saves are checked against the version they were made from, outside changes are noticed and re-read, copies of a period are recognized by id and announced, and files are written atomically.

**Architecture:** The workspace gains an atomic, conditional write, change hints and a list of interrupted writes. A lineage recorded on each `Period` value tells the repository whether a save may replace what the file holds; otherwise `ConflictPolicy` decides and the loser goes to a `.conflict-` side file. The repository owns waiting edits and one serial queue, groups files by period id, and keeps a record of the vault for change checks; a provider-free monitor turns watch hints and focus into one reload.

**Tech Stack:** Flutter 3.50, Dart 3.11, Riverpod 3.5 (`riverpod_generator`), freezed, `dart:io`, `crypto`.

**Spec:** `docs/superpowers/specs/2026-12-24-synced-folder-vault-design.md`

## As built

All ten tasks are done on `feat/synced-folder-vault`. The plan was written
before the design's second and third review rounds; where it and the code
differ, the spec's sections and its "Changed during implementation" table are
authoritative. The differences:

| Task | Commit(s) | Differs from the plan |
|---|---|---|
| 1 | `feat: write vault files atomically and conditionally, …` | Temporary names carry their target: `.flatplan-<stamp><noise>~<target>.tmp` (call 10), added in `feat: name the target of a temporary file in its name`. Tests live in `test/storage_test.dart`. |
| 2 | `fix: never overwrite an earlier conflict side file` | — |
| 3 | `feat: record which file version a period was made from` | `revisionsOf(period, {location})`; tests in `test/storage_test.dart`. |
| 4–6 | `feat: check every period save against the version it was made from` | One commit for the queue, copies, checked saves, waiting edits and the record. `KeptVersion` became `ConflictKind { keptMine, keptTheirs, savedAside }`; `unsaved` is a `List<PeriodSaveFailed>` on the repository, not on the load result; `PeriodSaveVaultEmptied`, `PeriodUnsavedChanged`, `VaultNotResponding`, `VaultFolderEmptied`, `acceptEmptyFolder()`, `keepWaitingEdits()`, `dispose()` and `VaultNotes` (kept edits, call 13) were added by the later review rounds. No `fakeAsync`: the package is not a dependency, so the tests run on real time with short injected durations. |
| 7 | `feat: hand every edit to the repository as made from the period on screen` | No `SaveNotice` notifier: `saveNoticeProvider` is the stream of the repository's events, and each period provider invalidates itself on the events it needs (spec §4). `reloadPeriods` takes an `invalidate` function. `updateCategory` / `updatePlannedExpense` return `bool`. Tests in `test/providers/period_notifier_saves_test.dart`. |
| 8 | `feat: notice period files changed outside the app` | `VaultChangeMonitor({repository, hints, onChanged(Set<String>), onFolderGone, settle, settleCap, goneRetry})` starts itself; `noteFolderGone()` added. The scenario test is `test/storage/synced_folder_scenario_test.dart`. |
| 9 | `feat: announce copies, unsaved edits and save conflicts` | The unsaved banner is its own file, `period_save_banner.dart`; `unsavedEditsProvider` sits in `save_notice_provider.dart`. Key names as in `app_en.arb` (`periodCopiesViewDetails`, `periodCopyListHint*`, `periodSaveReason*`, `periodSaveKeptMine`, …). The unavailable view gained "Check again" and "Use this folder as it is" (`test/dashboard_vault_folder_test.dart`). |
| — | `fix: show an edit not saved yet on every screen` | Found in the running app: a failed save re-reads the period providers; the sidebar keeps its list during a reload. |
| 10 | `docs: describe the synced folder vault` | — |
| — | `fix: keep edits in their vault and beside an unreadable period file`, `fix: watch a returned folder, let go of watches, and settle late edits`, `fix: keep vault writes tidy and let the workspace say what may vanish`, `fix: finish noting saved edits on flush, and say what a closing vault met`, `fix: time each vault call for "not responding", and await new periods`, `test: cover the monitor wiring, kept edits on screen and reload edits`, and the docs commit after them | The whole-branch review's sixteen findings (spec, "Branch review"). `VaultWorkspace` gained `mayVanish` and `targetOfInterruptedWrite`; `PeriodSaved` gained `adopted`; `saveNoticeProvider` is kept alive and follows every repository; `PeriodRepository.slowTask` times one call, not a task. |
| — | merge of `main` at `1793eb5` | S3 and WebDAV vaults: the closing repository's last save is held in `RetiringSchedulers` and the farewell push waits for it, removal saves waiting edits before its last push, `current_stats.md` goes through the repository's queue, untouched amounts keep the stored value; see the spec's "Merged with main" and its merge review. |

## Global Constraints

- No new vault kind and no setting.
- FlatPlan never deletes, renames or merges a copy of a period. A side file never replaces an existing file.
- Every UI text goes into `lib/l10n/app_en.arb` with an `@key` description; run `flutter gen-l10n`. Leave `app_<locale>.arb` and `translation_state.json` alone.
- Lower layers (`storage/`, `sync/`, `providers/`) report typed problems, never English sentences; dates go through `AppFormats`.
- Shared files that streams 2 and 3 extend (`RemoteProvider`, `sync_problem.dart`, `connect_problem.dart`, their renderers, `vault_kinds.dart`, the imports and registry of `open_vault_provider.dart`): no edits there except the mirror callback and `_reloadPeriods`.
- Debounce 500 ms; settle 300 ms capped at 2 s; retries after 2 s, 5 s, 15 s, then every 30 s; save rounds 3; re-reads of an unreadable target 3, 200 ms apart; exit flush at most 2 s; interrupted writes listed after 1 minute.
- Temporary files are named `.flatplan-<stamp><noise>~<target>.tmp` in the vault folder.
- Run Flutter only in this worktree.

## Review Focus

1. A sync client replaces the period file while the user has an edit waiting for its debounce: after the reload both versions exist (main + side file) and the screen shows the newest. → Task 5 step 1 and Task 8 step 3 (scenario).
2. A file that is half-written when a save reads it, and completes during the re-reads: the save proceeds on the completed content, no side file of the fragment. → Task 5 step 1.
3. The vault folder disappears (unmounted disk) while the app runs and comes back: no folder is created, the vault shows "folder missing", and reopens on focus with nothing lost. → Task 1 step 2, Task 8 step 2.
4. Two conflicts on the same file within one minute (local save path and sync engine): both side files kept. → Task 2 step 1, Task 5 step 1.
5. A category dialog left open while another device adds an expense to that category: saving the dialog keeps the expense. → Task 7 step 1.

---

### Task 1: Workspace — atomic and conditional writes, hints, interrupted writes, no folder re-creation

**Files:**
- Modify: `lib/src/storage/vault_workspace.dart`
- Test: `test/storage/workspace_contract.dart`, `test/storage/vault_workspace_test.dart`

**Interfaces:**
- Produces: `VaultWorkspace.writeStringIf(String name, String content, {required String? expected}) → Future<bool>`; `VaultWorkspace.watch() → Stream<void>`; `VaultWorkspace.listInterruptedWrites({Duration age = const Duration(minutes: 1)}) → Future<List<String>>`; `DirectoryWorkspace(String path, {WorkspaceChangeListener? changeListener, Lock? lock, bool createFolder = true})`; `class WorkspaceFolderMissing implements Exception { final String path; }`; `static bool DirectoryWorkspace.isTemporaryName(String name)`; `MemoryWorkspace.notifyChanged()`.

- [x] **Step 1: Contract tests** (both implementations; the factory takes an optional listener):
  - `writeStringIf with expected null creates once`: true and content written; a second call → false, content unchanged.
  - `writeStringIf replaces only the expected content`: file `one`; `expected: 'two'` → false, still `one`; `expected: 'one'` → true, `three`.
  - `writeStringIf with a mismatch does not notify the listener`.
- [x] **Step 2: Directory tests:**
  - `a write leaves no temporary file behind` (raw `Directory.listSync()` holds only `a.yaml` after `writeString` and both `writeStringIf` forms).
  - `listFiles skips a temporary file`, `listInterruptedWrites lists it once a minute old` (set its modified time with `File.setLastModifiedSync`) and not when fresh.
  - `watch reports a file another handle writes` (hint within 5 s), `watch is empty for a missing folder`.
  - `createFolder false: listFiles and writes throw WorkspaceFolderMissing and create nothing`; `createFolder true still creates on write`.
  - Memory: `watch hints after writes, deletes and notifyChanged`.
- [x] **Step 3: Run** `flutter test test/storage/vault_workspace_test.dart` → new tests FAIL.
- [x] **Step 4: Implement** spec §1.
- [x] **Step 5: Run** `flutter test test/storage/` → PASS.
- [x] **Step 6: Commit** `feat: write vault files atomically and conditionally, and hint at outside changes`.

### Task 2: Conflict rule shared, side names never reused

**Files:**
- Modify: `lib/src/sync/conflict_policy.dart`, `lib/src/sync/sync_engine.dart` (`_resolveConflict` only)
- Test: `test/sync/conflict_policy_test.dart`, `test/sync/sync_engine_pull_test.dart`

**Interfaces:**
- Produces: `bool ConflictPolicy.theirsWin(String name, String mine, String theirs)`; `Future<String> freeConflictFileName(String name, DateTime at, Future<bool> Function(String name) taken)` → `conflictFileName(name, at)` or the same with `-2`, `-3`, … before the extension (`p.conflict-2026-09-16-1432-2.yaml`).

- [x] **Step 1: Tests:** `theirsWin` true only for a newer theirs with both timestamps; `freeConflictFileName` gives the plain name, `-2`, `-3`; engine: two conflicts on `p.yaml` in one minute keep `p.conflict-2026-09-16-1432.yaml` and `p.conflict-2026-09-16-1432-2.yaml` with their contents.
- [x] **Step 2: Run** → FAIL. **Step 3: Implement**; the engine's `remoteWins` becomes `policy.theirsWin(name, local, remoteContent)`, its side name `await freeConflictFileName(name, policy.now(), mirror.exists)`. **Step 4: Run** `flutter test test/sync/` → PASS.
- [x] **Step 5: Commit** `fix: never overwrite an earlier conflict side file`.

### Task 3: Period lineage

**Files:** Create `lib/src/storage/period_lineage.dart`; test `test/storage/period_lineage_test.dart`.

**Interfaces:**
- Produces: `class PeriodRevision { final String location; final String fileName; final String hash; }` (value equality); `void markRead(Period, PeriodRevision)`; `Period markEdited(Period original, Period edited)`; `void markWritten(Period, PeriodRevision)`; `Iterable<PeriodRevision> revisionsOf(Period)` (nearest first); `bool descendsFrom(Period later, Period earlier)`.

- [x] **Step 1: Tests:** read → its revision; an edit of an edit → the read revision; written → own revision first and none older; a second edit from the same original before the first is written still reaches the original; `==` periods keep separate histories; no history → empty; `markEdited(p, p)` changes nothing; `descendsFrom` along a chain, not across siblings or unrelated values.
- [x] **Step 2: Run** → FAIL. **Step 3: Implement** with `Expando<_Node>`, `_Node { _Node? parent; PeriodRevision? revision; }`; `markWritten` sets the revision and clears `parent`. **Step 4: Run** → PASS.
- [x] **Step 5: Commit** `feat: record which file version a period was made from`.

### Task 4: Repository — one queue, copies by id

**Files:**
- Modify: `lib/src/storage/period_repository.dart`
- Test: create `test/storage/period_copies_test.dart`; update `test/storage_test.dart`

**Interfaces:**
- Consumes: Tasks 1 and 3.
- Produces: `PeriodCopy` (spec §3 fields); `PeriodLoadResult.copies` (default `const []`); `Future<T> _serial<T>(Future<T> Function() task)`; `PeriodRepository({required VaultWorkspace workspace, ConflictPolicy? policy})`; loads queued together share one task.

- [x] **Step 1: Copy tests** (main saved first, then a copy holding the same id): Syncthing `2026-12-december.sync-conflict-20261224-143200-ABCDEFG.yaml`, Dropbox `2026-12-december (Dmitry's conflicted copy 2026-12-24).yaml`, Dropbox in Russian `2026-12-december (конфликтующая копия Dmitry 2026-12-24).yaml`, Nextcloud `2026-12-december (conflicted copy 2026-12-24 143200).yaml`, Google Drive `2026-12-december (1).yaml`, OneDrive `2026-12-december-DESKTOP-4F2.yaml`: the id loads once, `copies.single.fileName` is the copy, `mainFileName == '2026-12-december.yaml'`, `filenameForPeriod` the main. Plus: same result when listing is reversed; `<uuid>.yaml` beside `<uuid>.sync-conflict-….yaml` keeps the first as main; a `.conflict-` copy is a copy; a lone `.conflict-` file loads; `sameAsMain` true/false; `copyLastModified`/`mainLastModified`; an unparseable copy is a `PeriodLoadFailure`; an interrupted write (Directory workspace, old temp file holding a period) is a copy with `interruptedWrite`; two loads started together read each file once (counting workspace).
- [x] **Step 2: Update `storage_test.dart`:** "loadAll skips conflict side files" becomes "a conflict side file is a copy"; the `_PausingWorkspace` tests start the save, release the paused read, then await both, keeping their file-name assertions.
- [x] **Step 3: Run** → FAIL. **Step 4: Implement** the queue, grouping and main-file rule (shortest name, then code-unit order), `markRead` with `contentHash` and the workspace's `displayPath`, interrupted writes. **Step 5: Run** `flutter test test/storage_test.dart test/storage/` → PASS.
- [x] **Step 6: Commit** `feat: recognize copies of a period by its id`.

### Task 5: Repository — conflict-checked saves

**Files:**
- Modify: `lib/src/storage/period_repository.dart`; create `lib/src/storage/period_save_problem.dart`
- Test: create `test/storage/period_save_conflict_test.dart`; update `test/storage_test.dart`

**Interfaces:**
- Consumes: Tasks 1–4.
- Produces: `Future<PeriodSaveConflict?> savePeriod(Period)`; `class PeriodSaveConflict { periodId, periodName, fileName, sideFileName, KeptVersion kept }`; `enum KeptVersion { mine, theirs }`; `sealed class PeriodRepositoryEvent` with `PeriodSaved(periodId, {bool debounced})`, `PeriodSaveConflict`, `PeriodSaveFailed(periodId, periodName, PeriodSaveProblem problem)`; `Stream<PeriodRepositoryEvent> events`; `sealed class PeriodSaveProblem` with `PeriodSaveFolderMissing(path)`, `PeriodSaveFailedWith(detail)`.

- [x] **Step 1: Save tests**, policy `ConflictPolicy(timestampOf: periodLastModified, now: () => DateTime(2026, 12, 24, 14, 32))`:
  - clean after load; after its own save; for an edit of an edit while the first save runs (gated workspace);
  - outside change, app newer → target = app's period, `….conflict-2026-12-24-1432.yaml` = outside content, conflict `kept: mine` returned and on `events`;
  - outside newer → target unchanged, side = app's period, `kept: theirs`; a further edit of that history conflicts again;
  - a timestamp missing → app kept; unreadable target (workspace throwing on read) → file untouched, app in side file, `kept: theirs`; empty target that is filled within the re-reads → normal save, no side file; cut-off target that stays cut off → untouched, side file;
  - identical content → no conflict; side name taken → `-2`; target changed between check and write → second round decides; three changes in a row → app in side file, `kept: theirs`;
  - target now holding another id → saved to a new free name, the other file untouched; a deleted target → re-created;
  - a new period with no lineage: written when its name is free; conflicts when a file with its name and id exists;
  - legacy tests: the legacy file is kept.
- [x] **Step 2: Run** → FAIL. **Step 3: Implement** spec §3 "Saving one edit"; remove the legacy delete. **Step 4: Run** `flutter test test/storage_test.dart test/storage/` → PASS.
- [x] **Step 5: Commit** `feat: check every period save against the version it was made from`.

### Task 6: Repository — waiting edits and the change record

**Files:**
- Modify: `lib/src/storage/period_repository.dart`
- Test: create `test/storage/period_waiting_edits_test.dart`, `test/storage/period_changes_test.dart`

**Interfaces:**
- Produces: `Future<void> saveLater(Period period, {Duration delay = const Duration(milliseconds: 500)})` (registers synchronously); `Future<void> flushPending()`; `PeriodLoadResult.unsaved` (`List<PeriodSaveFailure>`, `PeriodSaveFailure(periodId, periodName, problem)`); `Future<Set<String>> changedFiles()` throwing `VaultFolderGone(path)` when the folder is missing; `Duration Function(int failures) retryDelay` constructor parameter (default 2 s, 5 s, 15 s, 30 s…).

- [x] **Step 1: Waiting-edit tests** (`fakeAsync`): written after the delay, not before; a descendant replaces the waiting edit (one write, both futures complete); a non-descendant waits behind it (two writes, in order); `savePeriod` of a descendant replaces; `flushPending` writes at once; `loadAll` sees a waiting edit; an edit registered while `loadAll` reads (paused workspace) is in its result; a failed save (failing workspace) stays waiting, emits `PeriodSaveFailed` once, appears in `unsaved` and in `periods` instead of the file's version, and is written by the retry after the workspace recovers; no deadlock: `loadAll`, `flushPending` and `changedFiles` called together all complete.
- [x] **Step 2: Change tests:** after the first load, empty; after an own save, empty; an outside write, a new file, a removed file → those names, then empty; a list reload in between does not hide the change; an unreadable file becoming readable is reported; a missing user-picked folder → `VaultFolderGone`; every recorded file removed at once with the folder present → empty, and the record kept (restoring one file then reports nothing new for it).
- [x] **Step 3: Run** → FAIL. **Step 4: Implement** spec §3 "Waiting edits", "Loading" and §4 "The record", "The check". **Step 5: Run** → PASS.
- [x] **Step 6: Commit** `feat: keep waiting edits in the repository and notice changed period files`.

### Task 7: Notifiers and the repository provider

**Files:**
- Modify: `lib/src/providers/period_notifier_provider.dart`, `lib/src/providers/current_period_provider.dart`, `lib/src/providers/repository_provider.dart`; create `lib/src/providers/save_notice_provider.dart`, `lib/src/providers/period_reload.dart`
- Test: `test/period_refresh_test.dart`, `test/period_update_details_test.dart`; create `test/period_edit_lineage_test.dart`

**Interfaces:**
- Consumes: `saveLater`, `savePeriod`, `markEdited`, `events`, `flushPending`.
- Produces: `Future<void> reloadPeriods(ProviderContainer container)`; `SaveNotice` notifier (`saveNoticeProvider`, keepAlive, state `PeriodRepositoryEvent?`, `void show(PeriodRepositoryEvent)`).

- [x] **Step 1: Tests:**
  - an edit made while `periodProvider('p1')` rebuilds (invalidate, then edit before it settles) stays on screen and on disk; a second edit within 500 ms too;
  - a category opened in `updateCategory` from a snapshot taken before an outside expense was added and reloaded: after the update the expense is still there; the same for `updatePlannedExpense` and a check-off;
  - leaving the screen (no listener) within the debounce still saves, and `currentPeriodProvider` shows it;
  - `updateDetails` after a waiting edit writes once with both changes;
  - a `PeriodSaveConflict` reloads `periodProvider` and sets `saveNoticeProvider`; a `PeriodSaveFailed` sets it.
- [x] **Step 2: Run** → FAIL where new. **Step 3: Implement:** `updatePeriod` → `markEdited`, then `saveLater` on `ref.read(periodRepositoryProvider).value` (falling back to the future); field-level `updateCategory`/`updatePlannedExpense`; no timers in the notifiers; `updateDetails` and `setPeriod` keep their invalidations; the repository provider subscribes to `events` (spec §4 "Where it runs") and flushes on dispose. Regenerate (`dart run build_runner build --delete-conflicting-outputs`). **Step 4: Run** `flutter test test/period_* test/current_period_stats_sync_provider_test.dart` → PASS.
- [x] **Step 5: Commit** `refactor: let the repository hold waiting period edits`.

### Task 8: Monitor, focus, lifecycle and the vanished folder

**Files:**
- Create: `lib/src/storage/vault_change_monitor.dart`, `lib/src/providers/vault_change_monitor_provider.dart`
- Modify: `lib/src/storage/vault_resolver.dart` (`createFolder: !insideApp`), `lib/src/providers/open_vault_provider.dart` (mirror callback, drop `_reloadPeriods`), `lib/src/components/sync_lifecycle_bridge.dart`, `lib/src/components/error_texts.dart`
- Test: create `test/storage/vault_change_monitor_test.dart`, `test/vault_change_monitor_provider_test.dart`, `test/synced_folder_scenario_test.dart`; update `test/sync_lifecycle_bridge_test.dart`, `test/open_vault_provider_test.dart`, `test/vault_resolver_test.dart`, `test/error_texts_test.dart`

**Interfaces:**
- Produces: `VaultChangeMonitor({required PeriodRepository repository, required Stream<void> Function() hints, required void Function() onChanged, required void Function() onFolderGone, Duration settle = const Duration(milliseconds: 300), Duration maxSettle = const Duration(seconds: 2)})` with `start()`, `Future<void> checkNow()`, `dispose()`; `vaultChangeMonitorProvider` (`Future<VaultChangeMonitor>`).

- [x] **Step 1: Monitor tests** (`fakeAsync`): hints within 300 ms → one check; steady hints → a check by 2 s; changes → `onChanged` once; none → no call; `VaultFolderGone` → `onFolderGone`; `checkNow` after the stream ended subscribes again; one check at a time with one queued; `dispose` stops all.
- [x] **Step 2: Provider and bridge tests:** a file written behind the repository plus a hint reloads `periodProvider('p1')` and `currentPeriodProvider`; resume → `checkNow`; resume with the vault open as `VaultFolderMissing` → re-resolves; inactive/hide/pause → `flushPending` before the remote push; exit request → flush, then `AppExitResponse.exit`; a remote vault's monitor has no hints; the resolver gives a user-picked folder `createFolder: false`; `errorText` names `WorkspaceFolderMissing` with the folder-missing text.
- [x] **Step 3: Scenario test** (`synced_folder_scenario_test.dart`), two repositories over one temp folder: (a) A loads, B adds expense `b`, A adds `a` from its stale period → `a` and `b` both on disk, one in a side file; (b) a container over A with the monitor: B's save, then a hint, reaches `periodProvider` before A edits; (c) a Syncthing copy lists the period once and one copy.
- [x] **Step 4: Run** → FAIL. **Step 5: Implement** spec §4. **Step 6: Run** the files above → PASS.
- [x] **Step 7: Commit** `feat: notice outside changes to a vault folder and re-read them`.

### Task 9: Announce copies, conflicts and unsaved edits

**Files:**
- Create: `lib/src/components/period_copies.dart` (`PeriodCopiesBanner`, `PeriodCopyList`, `PeriodSaveFailureBanner`)
- Modify: `lib/src/components/period_texts.dart` (`periodSaveProblemText`, `saveNoticeText`), `lib/src/providers/all_periods_provider.dart` (`periodCopiesProvider`, `periodUnsavedProvider`), `lib/src/views/dashboard_view.dart`, `lib/src/views/settings_view.dart`, `lib/src/views/app_shell.dart`, `lib/l10n/app_en.arb` (+ `flutter gen-l10n`)
- Test: create `test/period_copies_view_test.dart`; update `test/period_texts_test.dart`, `test/translated_layout_test.dart`

**Interfaces:**
- New keys: `periodCopiesBanner` (plural `count`), `periodCopiesListHintLocal`, `periodCopiesListHintRemote`, `periodCopyOf` (`period`, `copyDate`, `mainFile`, `mainDate`), `periodCopyOfUndated` (`period`, `mainFile`), `periodCopySame`, `periodCopyInterrupted` (`period`), `periodCopyInterruptedUnknown`, `periodSaveUnsaved` (`period`, `problem`), `periodSaveProblemFolderMissing` (`path`), `periodSaveProblemFailed` (`detail`), `saveNoticeKeptMine` (`period`, `file`), `saveNoticeKeptTheirs` (`period`, `file`), `saveNoticeFailed` (`period`, `problem`). The copies banner reuses `periodLoadViewDetails`.

- [x] **Step 1: Widget tests:** the copies banner with its count, "View details" → `/settings`; the list's file names and `periodCopyOf` text, the same-data line only for an identical copy, the interrupted-write line, the local hint for a local vault and the remote hint for a remote one; nothing without copies; the unsaved banner; a SnackBar for each `SaveNotice` kind, naming the side file; renderer tests for every new text function.
- [x] **Step 2: Layout sweep:** seed the sweep's workspace with a copy of `_period()` under `2026-12-december_2026 (Dmitry's conflicted copy 2026-12-24).yaml` with one more expense, and a repository whose next save fails once, so the copies banner, the list and the unsaved banner are drawn; add the notice SnackBar as a stop.
- [x] **Step 3: Run** → FAIL. **Step 4: Implement** spec §5. **Step 5: Run** the tests, `flutter test test/translated_layout_test.dart`, `dart run tool/l10n/check.dart` → PASS, no bugs.
- [x] **Step 6: Commit** `feat: announce copies of periods, save conflicts and unsaved edits`.

### Task 10: Documentation and verification

**Files:** `CHANGELOG.md`, `README.md`, `AGENTS.md`, `doc/01_storage_models.md`, `doc/02_architecture.md`, `doc/03_ui_pages_components.md`, `doc/07_domain_glossary.md`, the spec (implementation notes).

- [x] **Step 1:** CHANGELOG `[Unreleased]`: Added (outside changes noticed and re-read; copies announced; unsaved edits announced and retried), Changed (copies recognized by id; atomic writes; legacy file no longer deleted; a missing picked folder is never recreated), Fixed (the overwrite and the duplicates; the engine's side-file overwrite; a dialog no longer writes old payments back; an edit within 500 ms of closing the window or the category screen is saved).
- [x] **Step 2:** doc files and README ("Sync Freedom": a synced folder is safe); AGENTS.md lists the new files.
- [x] **Step 3: Verify:** `flutter analyze` clean; `flutter test` green; `dart run tool/l10n/check.dart` no bugs; the running app with an isolated `XDG_DATA_HOME` and a second writer: an outside edit reloads on focus; a conflict shows the SnackBar, the banner and the Settings list.
- [x] **Step 4: Commit** `docs: describe the synced folder vault`.
