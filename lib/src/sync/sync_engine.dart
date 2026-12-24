import 'dart:async';
import 'dart:io';

import '../storage/vault_workspace.dart';
import 'conflict_policy.dart';
import 'lock.dart';
import 'remote_store.dart';
import 'sync_journal.dart';

/// Why a pull or push did not complete. Nothing is lost either way: the
/// journal keeps every dirty name and the next trigger tries again.
class SyncFailure {
  final SyncProblem problem;

  /// True for connectivity problems, which the UI shows as "Offline"
  /// rather than as an error.
  final bool isOffline;

  const SyncFailure({required this.problem, required this.isOffline});

  /// True when only the user can fix it (rejected token, untrusted
  /// certificate); see [RemoteNeedsAttention].
  bool get needsAttention => problem.needsAttention;

  factory SyncFailure.from(Object error) => SyncFailure(
    problem: SyncProblem.of(error),
    isOffline:
        error is RemoteUnreachable ||
        error is SocketException ||
        error is TimeoutException ||
        error is HttpException,
  );
}

/// Moves files between the local mirror and a [RemoteStore].
///
/// [mirror] must be the workspace *without* the journal as its change
/// listener: the engine records dirtiness itself, and pulled files must
/// not become dirty.
class SyncEngine {
  static const maxConflictRounds = 3;

  final VaultWorkspace mirror;
  final RemoteStore remote;
  final SyncJournal journal;
  final ConflictPolicy policy;

  /// Shared with the app-facing workspace. Held while a dirty file is read,
  /// compared and resolved, so a concurrent local write waits and then
  /// re-marks the name dirty instead of being stranded.
  final Lock lock;

  /// Called after a pull that wrote or deleted mirror files, with their
  /// names, so the app can re-read what changed under it. Not called for
  /// a pull that only adopted versions or found nothing new.
  void Function(Set<String> names)? onMirrorChanged;

  /// Names written or deleted by the pull in progress.
  Set<String>? _pullChanges;

  SyncEngine({
    required this.mirror,
    required this.remote,
    required this.journal,
    required this.policy,
    Lock? lock,
  }) : lock = lock ?? Lock();

  /// Brings the mirror up to date with the remote. Never throws.
  Future<SyncFailure?> pull() async {
    try {
      await _pull();
      journal.lastProblem = null;
      await journal.save();
      return null;
    } catch (e) {
      return _recordFailure(e);
    }
  }

  /// Sends every dirty file to the remote as one batch, pulling first so
  /// conflicts are settled locally. Retries up to [maxConflictRounds] when
  /// the remote moved underneath. Never throws.
  Future<SyncFailure?> push() async {
    try {
      for (var round = 1; round <= maxConflictRounds; round++) {
        if (journal.dirty.isEmpty) return await _succeed();
        await _pull();
        final snapshot = await _snapshot();
        if (snapshot.changes.isEmpty) return await _succeed();
        try {
          final versions = await remote.writeBatch(snapshot.changes);
          await _commit(snapshot, versions);
          journal.lastPushAt = policy.now();
          return await _succeed();
        } on RemoteConflict {
          continue;
        }
      }
      return await _recordFailure(const SyncKeptChanging());
    } catch (e) {
      return _recordFailure(e);
    }
  }

  Future<SyncFailure?> _succeed() async {
    journal.lastProblem = null;
    await journal.save();
    return null;
  }

  /// What is about to be pushed: the batch, plus the hash of each pushed
  /// content (null for a delete) so a later edit can be told apart.
  Future<_Snapshot> _snapshot() async {
    final changes = <RemoteChange>[];
    final hashes = <String, String?>{};
    // A mirror whose folder is gone (a vault removed under a run that
    // outlived it) holds nothing to push: reading its files as deleted
    // would empty the remote.
    if (!await mirror.folderExists()) {
      return _Snapshot(changes: changes, hashes: hashes);
    }
    for (final name in journal.dirty.toList()) {
      await lock.synchronized(() async {
        final base = journal.baseline[name];
        if (await mirror.exists(name)) {
          final content = await mirror.readString(name);
          changes.add(
            RemotePut(name: name, content: content, expectedVersion: base?.version),
          );
          hashes[name] = contentHash(content);
        } else if (base != null) {
          changes.add(RemoteDelete(name: name, expectedVersion: base.version));
          hashes[name] = null;
        } else {
          // Created and deleted before it was ever pushed.
          journal.dirty.remove(name);
        }
      });
    }
    return _Snapshot(changes: changes, hashes: hashes);
  }

  Future<void> _commit(_Snapshot snapshot, Map<String, String> versions) async {
    for (final entry in snapshot.hashes.entries) {
      await lock.synchronized(() async {
        final name = entry.key;
        final pushedHash = entry.value;
        if (pushedHash == null) {
          journal.baseline.remove(name);
        } else {
          final version = versions[name];
          // No version back: the store could not confirm what the remote
          // now holds. Leave the name dirty, and forget its baseline so the
          // next pull reads the file and compares it by content instead of
          // trusting a version that may now name someone else's write.
          if (version == null) {
            journal.baseline.remove(name);
            return;
          }
          journal.baseline[name] =
              JournalEntry(version: version, contentHash: pushedHash);
        }
        final currentHash = await mirror.exists(name)
            ? contentHash(await mirror.readString(name))
            : null;
        if (currentHash == pushedHash) journal.dirty.remove(name);
      });
    }
  }

  Future<SyncFailure> _recordFailure(Object error) async {
    final failure = SyncFailure.from(error);
    journal.lastProblem = failure.problem;
    await journal.save();
    return failure;
  }

  Future<void> _pull() async {
    final changes = _pullChanges = <String>{};
    try {
      await _pullInto(changes);
    } finally {
      _pullChanges = null;
    }
    if (changes.isNotEmpty) onMirrorChanged?.call(changes);
  }

  Future<void> _pullInto(Set<String> changes) async {
    if (journal.needsFullRescan) {
      journal.dirty.addAll(await mirror.listFiles());
      journal.needsFullRescan = false;
      await journal.save();
    }

    final tree = await remote.listTree();

    for (final entry in tree.entries) {
      final name = entry.key;
      final version = entry.value;
      if (journal.baseline[name]?.version == version) continue;

      final remoteFile = await remote.read(name);
      final remoteEntry = JournalEntry(
        version: version,
        contentHash: contentHash(remoteFile.content),
      );

      // One acquisition per name, covering the dirty check as well: a
      // local save that starts mid-pull must either be seen here or wait
      // and re-mark the name dirty, never be overwritten in between.
      await lock.synchronized(() async {
        if (!journal.dirty.contains(name)) {
          await mirror.writeString(name, remoteFile.content);
          changes.add(name);
          journal.baseline[name] = remoteEntry;
          return;
        }
        final local =
            await mirror.exists(name) ? await mirror.readString(name) : null;
        if (local == remoteFile.content) {
          // An interrupted earlier push already landed this file.
          journal.dirty.remove(name);
        } else {
          await _resolveConflict(name, local, remoteFile.content);
        }
        journal.baseline[name] = remoteEntry;
      });
    }

    for (final name in journal.baseline.keys.toList()) {
      if (tree.containsKey(name)) continue;
      await lock.synchronized(() async {
        journal.baseline.remove(name);
        if (journal.dirty.contains(name)) return; // push re-creates it
        await mirror.delete(name);
        changes.add(name);
      });
    }

    journal.lastPullAt = policy.now();
    await journal.save();
  }

  /// [local] is null when the file was deleted locally.
  Future<void> _resolveConflict(
    String name,
    String? local,
    String remoteContent,
  ) async {
    if (local == null) {
      // Deleted here, edited there: keeping the edit loses nothing.
      await mirror.writeString(name, remoteContent);
      _pullChanges?.add(name);
      journal.dirty.remove(name);
      return;
    }
    if (policy.derivedFiles.contains(name)) return; // local wins, stays dirty

    final localTs = policy.timestampOf(name, local);
    final remoteTs = policy.timestampOf(name, remoteContent);
    final remoteWins =
        localTs != null && remoteTs != null && remoteTs.isAfter(localTs);

    final sideName = conflictFileName(name, policy.now());
    if (remoteWins) {
      await mirror.writeString(sideName, local);
      await mirror.writeString(name, remoteContent);
      _pullChanges?.add(name);
      journal.dirty.remove(name);
    } else {
      await mirror.writeString(sideName, remoteContent);
    }
    _pullChanges?.add(sideName);
    journal.dirty.add(sideName);
  }
}

class _Snapshot {
  final List<RemoteChange> changes;
  final Map<String, String?> hashes;

  const _Snapshot({required this.changes, required this.hashes});
}
