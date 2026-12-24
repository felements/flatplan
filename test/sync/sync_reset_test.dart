import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flatplan/src/storage/app_paths.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flatplan/src/sync/sync_journal.dart';
import 'package:flatplan/src/sync/sync_reset.dart';
import 'package:flatplan/src/sync/sync_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'in_memory_remote_store.dart';

String period(String lastModified, {String note = ''}) =>
    'id: p1\nlast_modified: $lastModified\nnote: $note\n';

void main() {
  late Directory tempDir;
  late AppPaths paths;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('flatplan_reset_');
    paths = AppPaths(appSupportDir: tempDir.path);
  });

  tearDown(() => tempDir.deleteSync(recursive: true));

  group('an open vault', () {
    late Map<String, String> files;
    late SyncJournal journal;
    late InMemoryRemoteStore remote;
    late SyncEngine engine;
    late SyncScheduler scheduler;

    setUp(() async {
      files = {};
      journal = SyncJournal(filePath: paths.journalFor('r'));
      remote = InMemoryRemoteStore();
      engine = SyncEngine(
        mirror: MemoryWorkspace(files: files),
        remote: remote,
        journal: journal,
        policy: ConflictPolicy(
          timestampOf: periodLastModified,
          derivedFiles: {'current_stats.md'},
          now: () => DateTime(2026, 12, 24, 12),
        ),
      );
      scheduler = SyncScheduler(engine: engine, onStatus: (_) {});
      // Synced with the old folder.
      final app = MemoryWorkspace(files: files, changeListener: journal);
      await app.writeString('a.yaml', period('2026-12-01T00:00:00'));
      await app.writeString('b.yaml', period('2026-12-01T00:00:00'));
      expect(await engine.push(), isNull);
      expect(journal.baseline.keys, unorderedEquals(['a.yaml', 'b.yaml']));
    });

    tearDown(() => scheduler.dispose());

    test('clears the baseline and marks every mirror file dirty, in memory '
        'and on disk', () async {
      await restartSyncFromScratch(vaultId: 'r', paths: paths, openScheduler: scheduler);

      expect(journal.baseline, isEmpty);
      expect(journal.dirty, {'a.yaml', 'b.yaml'});
      final saved = jsonDecode(File(paths.journalFor('r')).readAsStringSync()) as Map<String, dynamic>;
      expect(saved['baseline'], isEmpty);
      expect(saved['dirty'], ['a.yaml', 'b.yaml']);
    });

    test('waits for the engine lock', () async {
      final gate = Completer<void>();
      unawaited(engine.lock.synchronized(() => gate.future));

      var done = false;
      final resetting = restartSyncFromScratch(
        vaultId: 'r',
        paths: paths,
        openScheduler: scheduler,
      ).then((_) => done = true);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(done, isFalse);

      gate.complete();
      await resetting;
      expect(journal.baseline, isEmpty);
    });

    test('the next sync with a new, empty folder deletes nothing and '
        'uploads every file', () async {
      remote.files.clear();
      await restartSyncFromScratch(vaultId: 'r', paths: paths, openScheduler: scheduler);

      expect(await engine.push(), isNull);

      expect(files.keys, unorderedEquals(['a.yaml', 'b.yaml']));
      expect(remote.files.keys, unorderedEquals(['a.yaml', 'b.yaml']));
      expect(journal.dirty, isEmpty);
    });

    test('the next sync keeps both versions where the folder differs and '
        'adopts equal files', () async {
      remote.files.clear();
      remote.seed('a.yaml', period('2026-12-01T00:00:00'));
      remote.seed('b.yaml', period('2026-12-02T00:00:00', note: 'theirs'));
      remote.seed('c.yaml', period('2026-12-03T00:00:00'));
      await restartSyncFromScratch(vaultId: 'r', paths: paths, openScheduler: scheduler);

      expect(await engine.push(), isNull);

      expect(files['a.yaml'], period('2026-12-01T00:00:00'));
      expect(files['b.yaml'], period('2026-12-02T00:00:00', note: 'theirs'));
      final copy = files.keys.singleWhere((n) => n.startsWith('b.conflict-'));
      expect(files[copy], period('2026-12-01T00:00:00'));
      expect(files['c.yaml'], period('2026-12-03T00:00:00'));
      expect(journal.dirty, isEmpty);
    });
  });

  test('a closed vault\'s sync.json is reset', () async {
    final mirror = Directory(paths.mirrorFor('r'))..createSync(recursive: true);
    File(p.join(mirror.path, 'a.yaml')).writeAsStringSync('a');
    File(p.join(mirror.path, 'current_stats.md')).writeAsStringSync('s');
    final journal = SyncJournal(filePath: paths.journalFor('r'))
      ..baseline['a.yaml'] = const JournalEntry(version: 'v1', contentHash: 'h')
      ..lastPullAt = DateTime.utc(2026, 12, 1);
    await journal.save();

    await restartSyncFromScratch(vaultId: 'r', paths: paths);

    final reloaded = await SyncJournal.load(paths.journalFor('r'));
    expect(reloaded.baseline, isEmpty);
    expect(reloaded.dirty, {'a.yaml', 'current_stats.md'});
    expect(reloaded.lastPullAt, DateTime.utc(2026, 12, 1));
  });

  test('a closed vault that never synced gets an empty journal', () async {
    await restartSyncFromScratch(vaultId: 'never', paths: paths);

    final reloaded = await SyncJournal.load(paths.journalFor('never'));
    expect(reloaded.baseline, isEmpty);
    expect(reloaded.dirty, isEmpty);
  });
}
