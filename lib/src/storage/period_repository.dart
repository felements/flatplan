import 'dart:async';
import 'dart:collection';
import 'dart:developer' show log;
import 'dart:io' show FileSystemException;

import 'package:json_annotation/json_annotation.dart';
import 'package:yaml/yaml.dart';

import '../models/models.dart';
import '../sync/conflict_policy.dart';
import '../sync/sync_journal.dart' show contentHash;
import 'file_slug.dart';
import 'period_lineage.dart';
import 'period_load_problem.dart';
import 'period_save_problem.dart';
import 'period_yaml.dart';
import 'vault_notes.dart';
import 'vault_workspace.dart';

/// A period file that could not be read back into a [Period].
///
/// The file is left untouched so the user can repair it.
class PeriodLoadFailure {
  /// The file's name within the vault, e.g. `2026-03-march.yaml`.
  final String fileName;

  /// Where the file lives, as the user should see it:
  /// the vault's display path plus the file name.
  final String location;

  /// Why the file could not be read.
  final PeriodLoadProblem problem;

  const PeriodLoadFailure({
    required this.fileName,
    required this.location,
    required this.problem,
  });

  @override
  bool operator ==(Object other) =>
      other is PeriodLoadFailure &&
      other.fileName == fileName &&
      other.location == location &&
      other.problem == problem;

  @override
  int get hashCode => Object.hash(fileName, location, problem);
}

/// A second file holding a period that another file of the vault holds too:
/// a sync client's conflict copy, a hand-made backup, a side file FlatPlan
/// kept after a conflict. FlatPlan shows and saves the period's main file and
/// never deletes, renames or merges a copy.
class PeriodCopy {
  /// The copy's name within the vault.
  final String fileName;

  /// The vault's display path plus [fileName].
  final String location;

  /// The file FlatPlan shows and saves the period to.
  final String mainFileName;

  final String periodId;

  /// The period's name as the main file has it.
  final String periodName;

  final DateTime copyLastModified;
  final DateTime mainLastModified;

  /// The copy holds the same data as the main file.
  final bool sameAsMain;

  const PeriodCopy({
    required this.fileName,
    required this.location,
    required this.mainFileName,
    required this.periodId,
    required this.periodName,
    required this.copyLastModified,
    required this.mainLastModified,
    required this.sameAsMain,
  });

  @override
  bool operator ==(Object other) =>
      other is PeriodCopy &&
      other.fileName == fileName &&
      other.location == location &&
      other.mainFileName == mainFileName &&
      other.periodId == periodId &&
      other.periodName == periodName &&
      other.copyLastModified == copyLastModified &&
      other.mainLastModified == mainLastModified &&
      other.sameAsMain == sameAsMain;

  @override
  int get hashCode => Object.hash(
    fileName,
    location,
    mainFileName,
    periodId,
    periodName,
    copyLastModified,
    mainLastModified,
    sameAsMain,
  );

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType($fileName, $mainFileName)';
}

/// The outcome of reading every period file in the vault: the periods that
/// loaded, the files that did not, and the copies of a period.
class PeriodLoadResult {
  final List<Period> periods;
  final List<PeriodLoadFailure> failures;
  final List<PeriodCopy> copies;

  const PeriodLoadResult({
    required this.periods,
    required this.failures,
    this.copies = const [],
  });

  bool get hasFailures => failures.isNotEmpty;
}

/// Every period file of a user-picked vault folder vanished at once while
/// the folder is still there, as when a network share is unmounted and
/// leaves its empty mount point. The vault is unavailable until its files
/// are back; nothing is written there meanwhile.
class VaultFolderEmptied implements Exception {
  final String path;

  const VaultFolderEmptied(this.path);

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType($path)';
}

/// A change check could not look at the vault: its folder is missing, does
/// not answer, or has lost all its period files at once.
class VaultFolderGone implements Exception {
  final String path;

  const VaultFolderGone(this.path);

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType($path)';
}

/// Something the repository did that the app reacts to.
sealed class PeriodRepositoryEvent {
  const PeriodRepositoryEvent();
}

/// A period edit is on disk in the period's own file.
final class PeriodSaved extends PeriodRepositoryEvent {
  final String periodId;

  /// Saved after the debounce ([PeriodRepository.saveLater]), not by a
  /// caller that waited for it.
  final bool debounced;

  /// An edit this repository took over from the vault's kept edits (one
  /// made on a screen of an earlier repository): the screens showing the
  /// period have not seen it and read it again.
  final bool adopted;

  const PeriodSaved(
    this.periodId, {
    required this.debounced,
    this.adopted = false,
  });

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType($periodId)';
}

/// How a save that met another version of its file ended.
enum ConflictKind {
  /// The app's version is in the file; the other one is in the side file.
  keptMine,

  /// The other version, newer, stays in the file and is shown; the app's
  /// version is in the side file.
  keptTheirs,

  /// The file could not be read, or kept changing; it is left alone and the
  /// app's version is in the side file.
  savedAside,
}

/// A save met a version of the period it was not made from. Both versions
/// are on disk: one in [fileName], the other in [sideFileName].
final class PeriodSaveConflict extends PeriodRepositoryEvent {
  final String periodId;
  final String periodName;
  final String fileName;
  final String sideFileName;
  final ConflictKind kind;

  const PeriodSaveConflict({
    required this.periodId,
    required this.periodName,
    required this.fileName,
    required this.sideFileName,
    required this.kind,
  });

  @override
  bool operator ==(Object other) =>
      other is PeriodSaveConflict &&
      other.periodId == periodId &&
      other.periodName == periodName &&
      other.fileName == fileName &&
      other.sideFileName == sideFileName &&
      other.kind == kind;

  @override
  int get hashCode =>
      Object.hash(periodId, periodName, fileName, sideFileName, kind);

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType($fileName, $sideFileName, ${kind.name})';
}

/// A period's edit could not be saved; it is kept and saved again later.
final class PeriodSaveFailed extends PeriodRepositoryEvent {
  final String periodId;
  final String periodName;
  final PeriodSaveProblem problem;

  const PeriodSaveFailed({
    required this.periodId,
    required this.periodName,
    required this.problem,
  });

  @override
  bool operator ==(Object other) =>
      other is PeriodSaveFailed &&
      other.periodId == periodId &&
      other.periodName == periodName &&
      other.problem == problem;

  @override
  int get hashCode => Object.hash(periodId, periodName, problem);

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType($periodId, $problem)';
}

/// [PeriodRepository.unsaved] changed.
final class PeriodUnsavedChanged extends PeriodRepositoryEvent {
  const PeriodUnsavedChanged();
}

/// A task has been running for a while: the vault folder does not answer,
/// as a hung network mount does. Edits keep waiting meanwhile.
final class VaultNotResponding extends PeriodRepositoryEvent {
  const VaultNotResponding();
}

/// Repository for YAML storage of tracking periods inside one vault.
///
/// All its disk work runs as tasks on one queue, one at a time. Edits wait
/// in the repository until they are on disk: a reload never replaces a
/// period whose edit is not saved, and a failed save is kept and retried.
/// Every save is checked against the file version the period was made from;
/// when the file holds another version, [ConflictPolicy] decides which stays
/// in the file, and the other is kept in a `.conflict-` side file.
class PeriodRepository {
  /// The vault's files. The repository never touches the filesystem directly.
  final VaultWorkspace workspace;

  /// Settles a save that met another version of its file.
  final ConflictPolicy policy;

  /// True for a folder the user picked, which can vanish or be unmounted.
  /// Then a listing with none of the period files this repository has seen
  /// means the folder is unavailable, never that the vault is empty. The
  /// workspace says so ([VaultWorkspace.mayVanish]) unless a test overrides
  /// it.
  final bool folderMayVanish;

  /// What the app remembers about this vault between sessions: edits that
  /// may not have reached it, and whether its folder has held period files.
  /// Null keeps both in memory only.
  final VaultNotes? notes;

  /// The wait before a failed save is tried again, by failures so far.
  final Duration Function(int failures) retryDelay;

  /// How long one call to the vault may take before [VaultNotResponding]
  /// is raised.
  final Duration slowTask;

  /// The pause between reads of a file that does not read as a period yet.
  final Duration rereadDelay;

  /// The longest a debounced edit waits while edits keep coming.
  final Duration maxDebounce;

  static const defaultDebounce = Duration(milliseconds: 500);

  static Duration defaultRetryDelay(int failures) => switch (failures) {
    <= 1 => const Duration(seconds: 2),
    2 => const Duration(seconds: 5),
    3 => const Duration(seconds: 15),
    _ => const Duration(seconds: 30),
  };

  PeriodRepository({
    required this.workspace,
    ConflictPolicy? policy,
    bool? folderMayVanish,
    this.notes,
    Duration Function(int failures)? retryDelay,
    this.slowTask = const Duration(seconds: 5),
    this.rereadDelay = const Duration(milliseconds: 200),
    this.maxDebounce = const Duration(seconds: 5),
  }) : policy = policy ?? periodConflictPolicy,
       folderMayVanish = folderMayVanish ?? workspace.mayVanish,
       retryDelay = retryDelay ?? defaultRetryDelay;

  String get _location => workspace.displayPath;

  /// Where [fileName] is, for the person: with the separator the vault's
  /// own path uses, so a Windows folder reads `C:\Budget\file.yaml`.
  String _whereIs(String fileName) {
    final location = _location;
    final separator = location.contains('\\') && !location.contains('/')
        ? '\\'
        : '/';
    return location.endsWith(separator)
        ? '$location$fileName'
        : '$location$separator$fileName';
  }

  /// [workspace] with every call timed: one that takes longer than
  /// [slowTask] (a hung network mount) raises [VaultNotResponding], once per
  /// task, and keeps the waiting edits in [notes]. A task that is merely
  /// long, many files on a slow share, raises nothing while each call
  /// answers.
  late final VaultWorkspace _io = _TimedWorkspace(workspace, slowTask, () {
    // A call still hanging after the close: the close kept what waited, and
    // a live repository may have saved it since.
    if (_slowReported || _disposed) return;
    _slowReported = true;
    _emit(const VaultNotResponding());
    unawaited(keepWaitingEdits());
  });
  bool _slowReported = false;

  /// Period id → the file it is shown from and saved to.
  final Map<String, String> _idToFilename = {};

  /// Filenames that failed to load, reserved so a save never overwrites a
  /// file the user may still be able to repair.
  final Set<String> _failedFilenames = {};

  /// File name → content hash of every period file as the app last noticed
  /// it: set by the first load, updated by each change check and by every
  /// write of this repository. Later loads leave it alone, so a change a
  /// reload happened to read first is still reported to the editors.
  Map<String, String> _record = {};
  bool _recordSet = false;

  /// Period id → its edits not on disk yet, oldest first.
  final Map<String, List<_Waiting>> _waiting = {};

  /// Period id → the last edit of it that reached this repository after it
  /// was disposed; see [_keepLate].
  final Map<String, Period> _lateEdits = {};

  final _events = StreamController<PeriodRepositoryEvent>.broadcast();

  /// What the repository did; see the [PeriodRepositoryEvent] subtypes.
  Stream<PeriodRepositoryEvent> get events => _events.stream;

  Future<void> _tail = Future.value();
  Future<PeriodLoadResult>? _queuedLoad;
  Timer? _debounceTimer;
  Timer? _maxDebounceTimer;
  Timer? _retryTimer;
  bool _disposed = false;
  bool _adopted = false;

  /// The folder has held period files: in this session, or as [notes] say.
  bool _hadPeriodFiles = false;

  /// The person chose to use the folder as it is, without period files.
  bool _emptyAccepted = false;

  /// The physical YAML filename for [periodId], or null if the period has
  /// not been loaded or saved by this repository instance yet.
  String? filenameForPeriod(String periodId) => _idToFilename[periodId];

  /// The periods whose last save failed, with why.
  List<PeriodSaveFailed> get unsaved => [
    for (final list in _waiting.values)
      for (final entry in list)
        if (entry.problem case final problem?)
          PeriodSaveFailed(
            periodId: entry.period.id,
            periodName: entry.period.name,
            problem: problem,
          ),
  ];

  /// Whether an edit of [periodId] is waiting to be saved.
  bool hasWaitingEdit(String periodId) =>
      _waiting[periodId]?.isNotEmpty ?? false;

  /// True for a conflict side file FlatPlan writes. Such a file holds a copy
  /// of a period; it loads as one only when no other file holds the period.
  static bool isConflictFile(String name) => name.contains('.conflict-');

  // ---------------------------------------------------------------------
  // Queue

  /// Runs [task] after every task queued before it. A task never waits for
  /// another task: work that needs saving and reading does both in one.
  Future<T> _serial<T>(Future<T> Function() task) {
    final result = _tail.then((_) async {
      if (_disposed) throw StateError('PeriodRepository disposed');
      await _adoptOnce();
      try {
        return await task();
      } finally {
        _slowReported = false;
      }
    });
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// Queues a save of every waiting edit, from a timer.
  void _queueDrain() {
    if (_closing) return;
    unawaited(
      _serial(_drain).catchError((Object e) {
        log('Saving waiting edits failed: $e', name: 'flatplan.storage');
      }),
    );
  }

  void _emit(PeriodRepositoryEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  /// Saves what waits, gives the [unsavedEdits] store back with whatever is
  /// still not on disk, and stops. Waits at most [flushTimeout] for the
  /// vault.
  ///
  /// From its first moment the repository is closing: an edit reaching it
  /// then (a screen still holding it) is kept under a key of its own, never
  /// merged into a waiting edit that a live repository of the vault may
  /// already have adopted and be about to save and forget.
  Future<void> dispose({Duration flushTimeout = const Duration(seconds: 2)}) =>
      _disposal ??= _close(flushTimeout);

  Future<void>? _disposal;

  /// [dispose], then waits for the vault call still running at its end, one
  /// that outlasted the flush timeout: once this completes, nothing of this
  /// repository writes into the vault any more. Such a call may never
  /// return, so this is only for a vault on the app's own disk (a remote
  /// vault's mirror), never for a folder the user picked.
  Future<void> whenQuiet() async {
    await dispose();
    await _tail;
  }

  /// Runs [task] on the repository's queue, after every save queued before
  /// it and before any queued after, over the vault: for the files the
  /// repository does not own, such as `current_stats.md`, so that their
  /// writes never overlap a save and end with the repository. Throws once
  /// the repository is closing.
  Future<T> runQueued<T>(Future<T> Function(VaultWorkspace workspace) task) {
    if (_closing) {
      return Future.error(StateError('PeriodRepository closing'));
    }
    return _serial(() => task(_io));
  }

  /// Set when [dispose] starts; [_disposed] once its last save is over.
  bool _closing = false;

  Future<void> _close(Duration flushTimeout) async {
    _closing = true;
    _debounceTimer?.cancel();
    _maxDebounceTimer?.cancel();
    _retryTimer?.cancel();
    // A late edit made from one still waiting is recorded as made from it,
    // and what waits is on file before the vault is tried (and before any
    // late edit is), so the live repository adopts them in order.
    for (final list in _waiting.values) {
      if (list.isNotEmpty) _lateEdits[list.last.period.id] = list.last.period;
    }
    await keepWaitingEdits();
    try {
      await _serial(_drain).timeout(flushTimeout);
    } catch (e) {
      log('Saving before close failed: $e', name: 'flatplan.storage');
    }
    _disposed = true;
    _debounceTimer?.cancel();
    _maxDebounceTimer?.cancel();
    _retryTimer?.cancel();
    await keepWaitingEdits();
    // Edits a save that outlasted the close never reached: kept above, for
    // the next repository of the vault. Whoever waits for one hears so now,
    // as for a save that failed, rather than never.
    for (final list in _waiting.values) {
      for (final entry in list) {
        final waiters = entry.waiters.toList();
        entry.waiters.clear();
        for (final waiter in waiters) {
          if (waiter.completer.isCompleted) continue;
          if (waiter.throws) {
            waiter.completer.completeError(
              StateError('PeriodRepository disposed'),
            );
          } else {
            waiter.completer.complete(null);
          }
        }
      }
    }
    await _notesSettled();
    notes?.detach(this);
    await _events.close();
  }

  /// Writes every waiting edit to [notes], without waiting for the vault:
  /// before the app may lose control (focus lost, backgrounded, quitting) or
  /// when the vault stops answering.
  Future<void> keepWaitingEdits() async {
    final notes = this.notes;
    if (notes == null) return;
    final writes = [
      for (final list in _waiting.values)
        for (final entry in list) _keep(entry),
    ];
    try {
      await Future.wait(writes);
    } catch (e) {
      log('Keeping waiting edits failed: $e', name: 'flatplan.storage');
    }
  }

  Future<void> _keep(_Waiting entry) async {
    final notes = this.notes;
    if (notes == null) return;
    entry.kept = true;
    await notes.keepEdit(entry.key, _unsavedEditOf(entry.period), by: this);
  }

  void _forget(_Waiting entry) {
    final notes = this.notes;
    if (notes == null || !entry.kept) return;
    entry.kept = false;
    _track(
      notes.forgetEdit(entry.key),
      (e) => log('Forgetting a kept edit failed: $e', name: 'flatplan.storage'),
    );
  }

  /// Writes and deletes of kept edits not finished yet. A flush waits for
  /// them: the app may quit right after it, and a kept edit left on file
  /// would be taken over again at the next start.
  final Set<Future<void>> _notesWork = {};

  void _track(Future<void> work, void Function(Object error) onError) {
    late final Future<void> tracked;
    tracked = work
        .catchError(onError)
        .whenComplete(() => _notesWork.remove(tracked));
    _notesWork.add(tracked);
  }

  Future<void> _notesSettled() async {
    while (_notesWork.isNotEmpty) {
      await Future.wait([..._notesWork]);
    }
  }

  // ---------------------------------------------------------------------
  // Waiting edits

  /// Registers [period] to be saved after [delay], replacing a waiting edit
  /// it was made from. Completes once the edit (or one made from it) was
  /// saved or failed; failures are reported through [events] and [unsaved].
  Future<void> saveLater(Period period, {Duration delay = defaultDebounce}) {
    _checkVault(period);
    if (_closing) return _keepLate(period);
    final entry = _register(period, debounced: true);
    final waiter = _Waiter(throws: false);
    entry.waiters.add(waiter);
    _debounceTimer?.cancel();
    _debounceTimer = Timer(delay, _fireDebounce);
    _maxDebounceTimer ??= Timer(maxDebounce, _fireDebounce);
    return waiter.completer.future;
  }

  void _fireDebounce() {
    _debounceTimer?.cancel();
    _maxDebounceTimer?.cancel();
    _debounceTimer = null;
    _maxDebounceTimer = null;
    _queueDrain();
  }

  /// Saves [period] now, after any edit waiting before it. Returns the
  /// conflict it met, if any; throws when it could not be saved, and the
  /// edit is then kept and saved again later.
  ///
  /// A period keeps the file it was loaded from or first saved to. A period
  /// new to this repository gets a file name no other period holds, so it
  /// never overwrites another period's data.
  Future<PeriodSaveConflict?> savePeriod(Period period) async {
    _checkVault(period);
    if (_closing) {
      await _keepLate(period);
      return null;
    }
    final entry = _register(period, debounced: false);
    final waiter = _Waiter(throws: true);
    entry.waiters.add(waiter);
    _queueDrain();
    return waiter.completer.future;
  }

  /// An edit that reached this repository after it was disposed (a screen
  /// still holding it). It is kept in [notes], and the vault's live
  /// repository, or the next one, saves it.
  ///
  /// Each is kept under its own key: the live repository may already be
  /// saving an earlier one, and a key reused for a newer edit would be
  /// skipped as held and then forgotten with the earlier one. An edit made
  /// from the previous late edit of its period names that edit's content as
  /// its origin, so it is saved cleanly on top of it.
  Future<void> _keepLate(Period period) async {
    final notes = this.notes;
    if (notes == null) {
      log(
        'Edit of ${period.id} after close was dropped',
        name: 'flatplan.storage',
      );
      return;
    }
    var edit = _unsavedEditOf(period);
    final previous = _lateEdits[period.id];
    if (previous != null && descendsFrom(period, previous)) {
      edit = UnsavedEdit(
        period: period,
        fileName: edit.fileName,
        hash: contentHash(_encode(previous)),
      );
    }
    _lateEdits[period.id] = period;
    await notes.keepEdit(VaultNotes.newKey(), edit, by: this);
  }

  /// Saves every waiting edit now, and finishes writing down which edits
  /// are still not on disk.
  Future<void> flushPending() async {
    try {
      await _serial(_drain);
    } finally {
      await _notesSettled();
    }
  }

  /// Refuses a period read from or written to another vault only: saved
  /// here, or kept for this vault, it would be written into the wrong one.
  void _checkVault(Period period) {
    final revisions = revisionsOf(period);
    if (revisions.isNotEmpty &&
        revisions.every((r) => r.location != _location)) {
      throw ArgumentError.value(
        period.id,
        'period',
        'belongs to another vault',
      );
    }
  }

  _Waiting _register(Period period, {required bool debounced}) {
    final list = _waiting.putIfAbsent(period.id, () => []);
    if (list.isNotEmpty && descendsFrom(period, list.last.period)) {
      final last = list.last;
      last.period = period;
      last.debounced = last.debounced && debounced;
      if (last.kept) {
        _track(
          _keep(last),
          (e) => log(
            'Keeping a waiting edit failed: $e',
            name: 'flatplan.storage',
          ),
        );
      }
      return last;
    }
    final entry = _Waiting(period, debounced: debounced);
    list.add(entry);
    return entry;
  }

  /// Takes over what earlier repositories of this vault kept, before this
  /// repository's first task.
  Future<void> _adoptOnce() async {
    if (_adopted) return;
    _adopted = true;
    final notes = this.notes;
    if (notes == null) return;
    notes.attach(this, _onLateEdit);
    try {
      _hadPeriodFiles = await notes.hadPeriodFiles();
      await _adoptKept();
    } catch (e) {
      log('Reading the vault notes failed: $e', name: 'flatplan.storage');
    }
  }

  /// Another repository of this vault kept an edit: adopt and save it.
  void _onLateEdit() {
    if (_closing) return;
    unawaited(
      _serial(() async {
        await _adoptKept();
        await _drain();
      }).catchError((Object e) {
        log('Adopting a kept edit failed: $e', name: 'flatplan.storage');
      }),
    );
  }

  /// Adds every kept edit this repository does not hold yet, older than the
  /// edits it holds for the same period.
  Future<void> _adoptKept() async {
    final kept = await notes!.unsavedEdits();
    final held = {
      for (final list in _waiting.values)
        for (final entry in list) entry.key,
    };
    final adoptedById = <String, List<_Waiting>>{};
    // Keys begin with the time they were made: oldest first.
    final keys = kept.keys.toList()..sort();
    for (final key in keys) {
      final edit = kept[key]!;
      if (held.contains(key)) continue;
      final period = edit.period;
      if (edit.fileName case final fileName?) {
        if (edit.hash case final hash?) {
          // The edit's origin, as the repository that kept it knew it.
          final origin = period.copyWith();
          markRead(
            origin,
            PeriodRevision(location: _location, fileName: fileName, hash: hash),
          );
          markEdited(origin, period);
        }
      }
      final entry = _Waiting(period, debounced: false, key: key)
        ..kept = true
        ..adopted = true
        // A file holding exactly this edit was written by the repository
        // that kept it: replacing it loses nothing.
        ..alsoClean.add(contentHash(_encode(period)));
      adoptedById.putIfAbsent(period.id, () => []).add(entry);
    }
    // After the kept edits adopted before, which are older, and before the
    // edits made here, which are newer; in the order they were made.
    for (final MapEntry(key: id, value: entries) in adoptedById.entries) {
      final list = _waiting.putIfAbsent(id, () => []);
      final at = list.lastIndexWhere((e) => e.adopted) + 1;
      list.insertAll(at, entries);
    }
    if (adoptedById.isNotEmpty) _emit(const PeriodUnsavedChanged());
  }

  /// Saves the waiting edits, oldest first per period, stopping at a
  /// period's first failure. Runs inside a task.
  Future<void> _drain() async {
    _debounceTimer?.cancel();
    _maxDebounceTimer?.cancel();
    _debounceTimer = null;
    _maxDebounceTimer = null;
    _retryTimer?.cancel();
    _retryTimer = null;

    final attempted = Map<_Waiting, Period>.identity();
    final failedIds = <String>{};
    final failedWith = <String, (Object, StackTrace)>{};
    var unsavedChanged = false;
    // A drain that outlasted the close stops after the edit it was saving:
    // what still waits was kept for the next repository of the vault.
    while (!_disposed) {
      _Waiting? next;
      for (final list in _waiting.values) {
        for (final entry in list) {
          if (failedIds.contains(entry.period.id)) break;
          if (identical(attempted[entry], entry.period)) continue;
          next = entry;
          break;
        }
        if (next != null) break;
      }
      if (next == null) break;

      final entry = next;
      final saving = entry.period;
      attempted[entry] = saving;
      final waiters = entry.waiters.toList();
      entry.waiters.clear();
      try {
        final conflict = await _saveOne(saving, entry.alsoClean, entry.sides);
        final wasFailing = entry.problem != null;
        entry
          ..problem = null
          ..failures = 0;
        if (identical(entry.period, saving)) {
          _removeWaiting(entry);
          _forget(entry);
        }
        if (wasFailing) unsavedChanged = true;
        for (final waiter in waiters) {
          waiter.completer.complete(conflict);
        }
        _emit(
          conflict ??
              PeriodSaved(
                saving.id,
                debounced: entry.debounced,
                adopted: entry.adopted,
              ),
        );
      } catch (e, stack) {
        failedIds.add(saving.id);
        failedWith[saving.id] = (e, stack);
        final problem = _saveProblemOf(e);
        final wasFailing = entry.problem != null;
        entry
          ..problem = problem
          ..failures += 1;
        log('Saving ${saving.id} failed: $e', name: 'flatplan.storage');
        try {
          await _keep(entry);
        } catch (e) {
          log('Keeping a failed edit failed: $e', name: 'flatplan.storage');
        }
        for (final waiter in waiters) {
          if (waiter.throws) {
            waiter.completer.completeError(e, stack);
          } else {
            waiter.completer.complete(null);
          }
        }
        if (!wasFailing) {
          unsavedChanged = true;
          _emit(
            PeriodSaveFailed(
              periodId: saving.id,
              periodName: saving.name,
              problem: problem,
            ),
          );
        }
      }
    }

    // The edits waiting behind a failed one were not tried: they are kept
    // like it, and their callers hear of the failure rather than waiting for
    // as long as it lasts.
    for (final MapEntry(key: id, value: (error, stack)) in failedWith.entries) {
      for (final entry in _waiting[id] ?? const <_Waiting>[]) {
        if (!entry.kept) {
          try {
            await _keep(entry);
          } catch (e) {
            log('Keeping a waiting edit failed: $e', name: 'flatplan.storage');
          }
        }
        final waiters = entry.waiters.toList();
        entry.waiters.clear();
        for (final waiter in waiters) {
          if (waiter.throws) {
            waiter.completer.completeError(error, stack);
          } else {
            waiter.completer.complete(null);
          }
        }
      }
    }

    if (unsavedChanged) _emit(const PeriodUnsavedChanged());

    final failing = [
      for (final list in _waiting.values)
        for (final entry in list)
          if (entry.problem != null) entry.failures,
    ];
    if (failing.isNotEmpty && !_closing) {
      final most = failing.reduce((a, b) => a > b ? a : b);
      _retryTimer = Timer(retryDelay(most), _queueDrain);
    }
  }

  void _removeWaiting(_Waiting entry) {
    final list = _waiting[entry.period.id];
    if (list == null) return;
    list.removeWhere((e) => identical(e, entry));
    if (list.isEmpty) _waiting.remove(entry.period.id);
  }

  UnsavedEdit _unsavedEditOf(Period period) {
    final origin = revisionsOf(period, location: _location).firstOrNull;
    return UnsavedEdit(
      period: period,
      fileName: origin?.fileName,
      hash: origin?.hash,
    );
  }

  PeriodSaveProblem _saveProblemOf(Object error) => switch (error) {
    WorkspaceFolderMissing(:final path) => PeriodSaveFolderMissing(path),
    VaultFolderEmptied(:final path) => PeriodSaveVaultEmptied(path),
    FileSystemException(:final message, :final osError) => PeriodSaveFailedWith(
      osError?.message ?? message,
    ),
    _ => PeriodSaveFailedWith('$error'),
  };

  // ---------------------------------------------------------------------
  // Loading

  /// Loads all periods, discarding any files that could not be read.
  /// Use [loadAll] to also learn which files failed.
  Future<List<Period>> loadAllPeriods() async => (await loadAll()).periods;

  /// Loads all periods, reporting unreadable files as [PeriodLoadFailure]s
  /// and second files of a period as [PeriodCopy]s.
  ///
  /// Saves what waits first, and returns any edit still not on disk in
  /// place of its file's version. Calls made before a queued load starts
  /// share it.
  Future<PeriodLoadResult> loadAll() {
    final queued = _queuedLoad;
    if (queued != null) return queued;
    final load = _serial(() {
      _queuedLoad = null;
      return _load();
    });
    _queuedLoad = load;
    return load;
  }

  Future<PeriodLoadResult> _load() async {
    await _listVault();
    await _keepInterruptedWrites();
    await _drain();

    final failures = <PeriodLoadFailure>[];
    final failedFilenames = <String>{};
    final hashes = <String, String>{};
    final read = <String, Period>{};

    void fail(String fileName, PeriodLoadProblem problem) {
      final location = _whereIs(fileName);
      failedFilenames.add(fileName);
      failures.add(
        PeriodLoadFailure(
          fileName: fileName,
          location: location,
          problem: problem,
        ),
      );
      log(
        'Failed to load period from $location: $problem',
        name: 'flatplan.storage',
      );
    }

    final names = await _listVault();
    for (final fileName in names) {
      if (!_isPeriodFile(fileName)) continue;
      final sources = Map<Map<String, dynamic>, YamlMap>.identity();
      try {
        final content = await _io.readString(fileName);
        hashes[fileName] = contentHash(content);
        if (content.trim().isEmpty) continue;

        final yamlDoc = loadYaml(content);
        if (yamlDoc is! YamlMap) {
          fail(fileName, const PeriodNotAMapping());
          continue;
        }
        final map = _cloneYamlNode(yamlDoc, sources) as Map<String, dynamic>;
        final period = Period.fromJson(map);
        markRead(
          period,
          PeriodRevision(
            location: _location,
            fileName: fileName,
            hash: hashes[fileName]!,
          ),
        );
        read[fileName] = period;
      } catch (e) {
        hashes.putIfAbsent(fileName, () => _unreadable);
        fail(fileName, _problemOf(e, sources));
      }
    }

    // One period, one main file; the others holding its id are copies.
    final byId = <String, List<String>>{};
    for (final entry in read.entries) {
      byId.putIfAbsent(entry.value.id, () => []).add(entry.key);
    }
    final mainOf = <String, String>{};
    final copies = <PeriodCopy>[];
    for (final MapEntry(key: id, value: files) in byId.entries) {
      files.sort(compareMainFirst);
      final main = files.first;
      mainOf[id] = main;
      final mainPeriod = read[main]!;
      for (final copy in files.skip(1)) {
        final copyPeriod = read[copy]!;
        copies.add(
          PeriodCopy(
            fileName: copy,
            location: _whereIs(copy),
            mainFileName: main,
            periodId: id,
            periodName: mainPeriod.name,
            copyLastModified: copyPeriod.lastModified,
            mainLastModified: mainPeriod.lastModified,
            sameAsMain: copyPeriod == mainPeriod,
          ),
        );
      }
    }
    final periods = [
      for (final entry in read.entries)
        if (mainOf[entry.value.id] == entry.key) entry.value,
    ];

    // An edit not on disk yet stays on screen: the waiting period object
    // itself, so the next edit is made from it.
    for (final list in _waiting.values) {
      final waiting = list.last.period;
      final at = periods.indexWhere((p) => p.id == waiting.id);
      if (at >= 0) {
        periods[at] = waiting;
      } else {
        periods.add(waiting);
      }
    }

    _idToFilename
      ..clear()
      ..addAll(mainOf);
    _failedFilenames
      ..clear()
      ..addAll(failedFilenames);
    if (!_recordSet) {
      _record = hashes;
      _recordSet = true;
    }

    failures.sort((a, b) => a.fileName.compareTo(b.fileName));
    copies.sort((a, b) => a.fileName.compareTo(b.fileName));
    return PeriodLoadResult(
      periods: periods,
      failures: failures,
      copies: copies,
    );
  }

  static const _unreadable = '!unreadable';

  static bool _isPeriodFile(String name) => name.endsWith('.yaml');

  /// The main-file rule for files holding one period: the shortest name,
  /// then code-unit order. Sync clients name their copies by adding to the
  /// original name, so the original wins, in any language.
  static int compareMainFirst(String a, String b) =>
      a.length != b.length ? a.length - b.length : a.compareTo(b);

  /// The vault's files. In a user-picked folder that lost every period file
  /// this repository has seen, throws [VaultFolderEmptied]: an empty mount
  /// point is not an empty vault.
  Future<List<String>> _listVault() async {
    final names = await _io.listFiles();
    if (!folderMayVanish) return names;
    if (names.any(_isPeriodFile)) {
      _emptyAccepted = false;
      if (!_hadPeriodFiles) {
        _hadPeriodFiles = true;
        unawaited(
          notes?.setHadPeriodFiles(true).catchError((Object e) {
            log('Noting the folder failed: $e', name: 'flatplan.storage');
          }),
        );
      }
    } else if (!_emptyAccepted &&
        (_hadPeriodFiles || _record.keys.any(_isPeriodFile))) {
      throw VaultFolderEmptied(_location);
    }
    return names;
  }

  /// The person chose to use a user-picked folder that lost its period files
  /// as it is: saves go ahead, and the vault loads as empty.
  Future<void> acceptEmptyFolder() => _serial(() async {
    _emptyAccepted = true;
    _hadPeriodFiles = false;
    _record.removeWhere((name, _) => _isPeriodFile(name));
    await notes?.setHadPeriodFiles(false);
  });

  /// Acts on each period a crashed write left in a temporary file: over an
  /// empty or missing target the write is finished; content a period file
  /// already holds needs nothing; anything else goes to a side file first.
  /// The temporary file is removed only after that. Anything that does not
  /// read as a period is left alone.
  Future<void> _keepInterruptedWrites() async {
    final temps = await _io.listInterruptedWrites();
    if (temps.isEmpty) return;
    final held = <String>{};
    for (final name in await _listVault()) {
      if (!_isPeriodFile(name)) continue;
      try {
        held.add(contentHash(await _io.readString(name)));
      } catch (_) {
        // Unreadable: holds nothing to compare with.
      }
    }
    for (final temp in temps) {
      final target = workspace.targetOfInterruptedWrite(temp);
      if (target == null || !_isPeriodFile(target)) continue;
      try {
        final content = await _io.readString(temp);
        final doc = loadYaml(content);
        if (doc is! YamlMap) continue;
        Period.fromJson(_cloneYamlNode(doc, {}) as Map<String, dynamic>);
        if (held.contains(contentHash(content))) {
          await _io.delete(temp);
          continue;
        }
        final String? current = await _io.exists(target)
            ? await _io.readString(target)
            : null;
        final finished =
            (current == null || current.trim().isEmpty) &&
            await _io.writeStringIf(target, content, expected: current);
        if (finished) {
          _record[target] = contentHash(content);
        } else {
          await _writeSide(target, content);
        }
        held.add(contentHash(content));
        await _io.delete(temp);
      } catch (e) {
        log('Left $temp alone: $e', name: 'flatplan.storage');
      }
    }
  }

  // ---------------------------------------------------------------------
  // Noticing changes

  /// The period files added, removed or changed since the app last noticed
  /// them, by name. Saves what waits first. Throws [VaultFolderGone], saving
  /// nothing, when the folder is missing, does not answer, or (a user-picked
  /// folder) lost every period file at once.
  Future<Set<String>> changedFiles() => _serial(() async {
    try {
      await _listVault();
    } catch (_) {
      throw VaultFolderGone(_location);
    }
    await _drain();
    final Map<String, String> current;
    try {
      current = await _snapshot();
    } catch (_) {
      throw VaultFolderGone(_location);
    }
    final changed = <String>{
      for (final name in {...current.keys, ..._record.keys})
        if (current[name] != _record[name]) name,
    };
    _record = current;
    _recordSet = true;
    return changed;
  });

  Future<Map<String, String>> _snapshot() async {
    final hashes = <String, String>{};
    for (final name in await _listVault()) {
      if (!_isPeriodFile(name)) continue;
      try {
        hashes[name] = contentHash(await _io.readString(name));
      } catch (_) {
        if (await _io.exists(name)) hashes[name] = _unreadable;
      }
    }
    return hashes;
  }

  // ---------------------------------------------------------------------
  // Saving

  static String _encode(Period period) =>
      encodePeriodYaml(_sortKeysAlphabetically(period.toJson()));

  Future<PeriodSaveConflict?> _saveOne(
    Period period,
    Set<String> alsoClean,
    Map<String, String> sides,
  ) async {
    final content = _encode(period);
    final origins = {
      for (final r in revisionsOf(period, location: _location)) r.hash,
    };
    final known = {...origins, ...alsoClean};
    final excluded = <String>{};
    String? lastTarget;
    var rounds = 0;
    String? redirect;
    var redirects = 0;
    while (rounds < 3) {
      final target = redirect ?? await _targetFor(period, excluded);
      redirect = null;
      lastTarget = target;
      final found = await _readTarget(target, period.id, known, content);
      switch (found) {
        case _OtherPeriod():
          excluded.add(target);
          if (excluded.length > 50) rounds = 3;
          continue;
        case _Missing():
          if (folderMayVanish) {
            final names = await _listVault();
            // Made from a file, yet the folder holds no period file at all:
            // an empty mount point, whatever this session has seen.
            if (origins.isNotEmpty &&
                !_emptyAccepted &&
                !names.any(_isPeriodFile)) {
              throw VaultFolderEmptied(_location);
            }
          }
          // The file was renamed or moved: the period lives on in the file
          // holding it now, rather than in a second one under the old name.
          if (redirects < 3) {
            final holder = await _fileHolding(period.id, {...excluded, target});
            if (holder != null) {
              redirects++;
              redirect = holder;
              continue;
            }
          }
          if (await _io.writeStringIf(target, content, expected: null)) {
            _wrote(period, target, content);
            return null;
          }
        case _Clean(:final text):
          if (text == content) {
            _wrote(period, target, content);
            return null;
          }
          if (await _io.writeStringIf(target, content, expected: text)) {
            _wrote(period, target, content);
            return null;
          }
        case _Unreadable():
          final side = await _writeSide(target, content);
          return _conflict(period, target, side, ConflictKind.savedAside);
        case _Theirs(:final text):
          if (policy.theirsWin(target, content, text)) {
            final side = await _writeSide(target, content);
            return _conflict(period, target, side, ConflictKind.keptTheirs);
          }
          final side = await _sideHolding(target, text, sides);
          if (await _io.writeStringIf(target, content, expected: text)) {
            _wrote(period, target, content);
            return _conflict(period, target, side, ConflictKind.keptMine);
          }
      }
      rounds++;
    }
    // The file kept changing under the save: the edit goes beside it.
    final target = lastTarget ?? await _targetFor(period, const {});
    final side = await _writeSide(target, content);
    return _conflict(period, target, side, ConflictKind.savedAside);
  }

  PeriodSaveConflict _conflict(
    Period period,
    String fileName,
    String sideFileName,
    ConflictKind kind,
  ) => PeriodSaveConflict(
    periodId: period.id,
    periodName: period.name,
    fileName: fileName,
    sideFileName: sideFileName,
    kind: kind,
  );

  void _wrote(Period period, String fileName, String content) {
    final hash = contentHash(content);
    markWritten(
      period,
      PeriodRevision(location: _location, fileName: fileName, hash: hash),
    );
    _idToFilename[period.id] = fileName;
    _record[fileName] = hash;
  }

  /// Writes [content] to a new side file of [target], never replacing a
  /// file; returns its name.
  Future<String> _writeSide(String target, String content) async {
    while (true) {
      final side = await freeConflictFileName(
        target,
        policy.now(),
        (name) async =>
            _failedFilenames.contains(name) || await _io.exists(name),
      );
      if (await _io.writeStringIf(side, content, expected: null)) {
        _record[side] = contentHash(content);
        return side;
      }
    }
  }

  /// A side file of [target] holding [content]: the one an earlier attempt
  /// wrote, recorded in [sides], when it still holds exactly that; else a
  /// new one.
  Future<String> _sideHolding(
    String target,
    String content,
    Map<String, String> sides,
  ) async {
    final hash = contentHash(content);
    final earlier = sides[hash];
    if (earlier != null) {
      try {
        if (await _io.exists(earlier) &&
            await _io.readString(earlier) == content) {
          return earlier;
        }
      } on Exception {
        // Unreadable now: write the version again.
      }
    }
    return sides[hash] = await _writeSide(target, content);
  }

  /// What [target] holds, read again a few times while it does not read as
  /// a period: another program may be writing it.
  Future<_Found> _readTarget(
    String target,
    String periodId,
    Set<String> known,
    String content,
  ) async {
    String? lastText;
    for (var attempt = 0; ; attempt++) {
      if (attempt > 0) await Future<void>.delayed(rereadDelay);
      final last = attempt == 3;
      if (!await _io.exists(target)) return const _Missing();
      final String text;
      try {
        text = await _io.readString(target);
      } catch (_) {
        if (last) return const _Unreadable();
        continue;
      }
      lastText = text;
      if (text == content || known.contains(contentHash(text))) {
        return _Clean(text);
      }
      if (text.trim().isEmpty) {
        // Another program may be about to fill it: left alone. (The empty
        // file a crash of FlatPlan leaves is finished by the next load.)
        if (last) return const _Unreadable();
        continue;
      }
      final String? id;
      try {
        final doc = loadYaml(text);
        if (doc is! YamlMap) throw const FormatException();
        id = Period.fromJson(
          _cloneYamlNode(doc, {}) as Map<String, dynamic>,
        ).id;
      } catch (_) {
        if (last) return const _Unreadable();
        continue;
      }
      if (id != periodId) return const _OtherPeriod();
      return _Theirs(lastText);
    }
  }

  /// The file [period] is saved to: the file it was read from or last
  /// written to; else the file this repository shows it from; else the main
  /// file holding its id; else a free new name. A file that now holds
  /// another period ([excluded]) is skipped. A file that failed to load is
  /// skipped only when looking for another file: the period's own file stays
  /// its target, and when it still does not read, the edit goes beside it
  /// and the person is told, rather than into a new file of its own.
  Future<String> _targetFor(Period period, Set<String> excluded) async {
    bool usable(String? name) => name != null && !excluded.contains(name);
    final nearest = revisionsOf(
      period,
      location: _location,
    ).firstOrNull?.fileName;
    if (usable(nearest)) return nearest!;
    final known = _idToFilename[period.id];
    if (usable(known)) return known!;
    return await _fileHolding(period.id, excluded) ??
        await _newFilename(period, excluded);
  }

  /// The main file among those holding the period [periodId], if any.
  Future<String?> _fileHolding(String periodId, Set<String> excluded) async {
    final holding = <String>[];
    for (final fileName in await _listVault()) {
      if (!_isPeriodFile(fileName) ||
          _failedFilenames.contains(fileName) ||
          excluded.contains(fileName)) {
        continue;
      }
      if (await _periodIdIn(fileName) == periodId) holding.add(fileName);
    }
    if (holding.isEmpty) return null;
    holding.sort(compareMainFirst);
    return holding.first;
  }

  Future<String> _newFilename(Period period, Set<String> excluded) async {
    var slug = asciiSlug(period.name);
    if (slug.isEmpty) slug = period.id;

    final String base;
    if (slug.contains('template')) {
      base = slug;
    } else {
      final yyyy = period.startDate.year.toString();
      final mm = period.startDate.month.toString().padLeft(2, '0');
      base = '$yyyy-$mm-$slug';
    }

    return _freeFilename(base, excluded);
  }

  /// The first of `$base.yaml`, `$base-2.yaml`, `$base-3.yaml`, … that no
  /// file in the vault has and no period in this repository holds.
  Future<String> _freeFilename(String base, Set<String> excluded) async {
    final claimed = {..._idToFilename.values, ..._failedFilenames, ...excluded};
    for (var suffix = 1; ; suffix++) {
      final candidate = suffix == 1 ? '$base.yaml' : '$base-$suffix.yaml';
      if (claimed.contains(candidate)) continue;
      if (!await _io.exists(candidate)) return candidate;
    }
  }

  /// The id of the period stored in [fileName], or null when the file does
  /// not read as one.
  Future<String?> _periodIdIn(String fileName) async {
    try {
      final doc = loadYaml(await _io.readString(fileName));
      if (doc is YamlMap) {
        final id = doc['id'];
        if (id is String) return id;
      }
    } catch (_) {
      // Missing or unreadable: it names no period.
    }
    return null;
  }

  // ---------------------------------------------------------------------
  // YAML

  /// The [error] that stopped a file from loading, as a typed problem.
  ///
  /// [sources] holds the YAML each map handed to the models was made from; it
  /// tells on which line a field is.
  static PeriodLoadProblem _problemOf(
    Object error,
    Map<Map<String, dynamic>, YamlMap> sources,
  ) {
    switch (error) {
      case YamlException(:final message, span: final span?):
        return PeriodYamlInvalid(
          line: span.start.line + 1,
          column: span.start.column + 1,
          detail: message,
        );
      case CheckedFromJsonException(:final map, key: final field?)
          when sources[map] != null:
        final entry = sources[map]!;
        final value = entry.nodes[field];
        final line = (value ?? entry).span.start.line + 1;
        return value?.value == null
            ? PeriodFieldMissing(field, line: line)
            : PeriodFieldInvalid(
                field,
                line: line,
                detail: error.message ?? '${error.innerError}',
              );
      case FormatException(:final message):
        return PeriodUnreadable(detail: message);
      default:
        return PeriodUnreadable(detail: '$error');
    }
  }

  /// Recursively converts YamlMap/YamlList to standard Dart Map/List, noting
  /// in [sources] which YamlMap each new map came from.
  static dynamic _cloneYamlNode(
    dynamic node,
    Map<Map<String, dynamic>, YamlMap> sources,
  ) {
    if (node is YamlMap) {
      final map = <String, dynamic>{};
      node.forEach((key, value) {
        map[key.toString()] = _cloneYamlNode(value, sources);
      });
      sources[map] = node;
      return map;
    } else if (node is YamlList) {
      return node.map((e) => _cloneYamlNode(e, sources)).toList();
    } else {
      return node;
    }
  }

  /// Recursively sorts map keys alphabetically, leaving lists in original order.
  static dynamic _sortKeysAlphabetically(dynamic node) {
    if (node is Map) {
      final sorted = SplayTreeMap<String, dynamic>();
      node.forEach((k, v) {
        if (v != null) {
          sorted[k.toString()] = _sortKeysAlphabetically(v);
        }
      });
      return sorted;
    } else if (node is List) {
      return node.map((e) => _sortKeysAlphabetically(e)).toList();
    }
    return node;
  }
}

/// An edit not on disk yet.
class _Waiting {
  _Waiting(this.period, {required this.debounced, String? key})
    : key = key ?? VaultNotes.newKey();

  /// The newest version of the edit: a later edit made from it replaces it.
  Period period;
  bool debounced;

  /// The edit's name in [VaultNotes], and whether it is kept there.
  final String key;
  bool kept = false;

  /// Content hashes that count as clean besides the period's origins: the
  /// edit's own content, for an edit adopted from [VaultNotes].
  final Set<String> alsoClean = {};

  /// Taken over from the vault's kept edits; see [PeriodSaved.adopted].
  bool adopted = false;

  /// Content hash → the side file already holding that content, written by
  /// an earlier attempt of this edit whose save then failed: a retry reuses
  /// it rather than writing the same version beside the file again.
  final Map<String, String> sides = {};

  final List<_Waiter> waiters = [];
  int failures = 0;
  PeriodSaveProblem? problem;
}

class _Waiter {
  _Waiter({required this.throws});

  /// Whether a failed save completes [completer] with the error.
  final bool throws;
  final completer = Completer<PeriodSaveConflict?>();
}

/// What a save found in its target file.
sealed class _Found {
  const _Found();
}

final class _Missing extends _Found {
  const _Missing();
}

/// A version the saved period was made from, or the saved content itself:
/// replacing it loses nothing.
final class _Clean extends _Found {
  final String text;

  const _Clean(this.text);
}

/// Another version of the same period.
final class _Theirs extends _Found {
  final String text;

  const _Theirs(this.text);
}

final class _OtherPeriod extends _Found {
  const _OtherPeriod();
}

final class _Unreadable extends _Found {
  const _Unreadable();
}

/// Forwards to a workspace, calling [onSlow] when a call is still running
/// after [limit].
class _TimedWorkspace implements VaultWorkspace {
  _TimedWorkspace(this._inner, this.limit, this.onSlow);

  final VaultWorkspace _inner;
  final Duration limit;
  final void Function() onSlow;

  Future<T> _timed<T>(Future<T> Function() call) {
    final timer = Timer(limit, onSlow);
    return Future.sync(call).whenComplete(timer.cancel);
  }

  @override
  String get displayPath => _inner.displayPath;

  @override
  bool get mayVanish => _inner.mayVanish;

  @override
  Future<List<String>> listFiles() => _timed(_inner.listFiles);

  @override
  Future<bool> folderExists() => _timed(_inner.folderExists);

  @override
  Future<bool> exists(String name) => _timed(() => _inner.exists(name));

  @override
  Future<String> readString(String name) =>
      _timed(() => _inner.readString(name));

  @override
  Future<void> writeString(String name, String content) =>
      _timed(() => _inner.writeString(name, content));

  @override
  Future<bool> writeStringIf(
    String name,
    String content, {
    required String? expected,
  }) => _timed(() => _inner.writeStringIf(name, content, expected: expected));

  @override
  Future<void> delete(String name) => _timed(() => _inner.delete(name));

  @override
  Stream<void> watch() => _inner.watch();

  @override
  Future<List<String>> listInterruptedWrites({
    Duration age = const Duration(minutes: 1),
  }) => _timed(() => _inner.listInterruptedWrites(age: age));

  @override
  String? targetOfInterruptedWrite(String name) =>
      _inner.targetOfInterruptedWrite(name);
}
