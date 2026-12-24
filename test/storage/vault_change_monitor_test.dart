import 'dart:async';
import 'dart:io';

import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/period_yaml.dart';
import 'package:flatplan/src/storage/vault_change_monitor.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';

import 'period_fixtures.dart';

const _settle = Duration(milliseconds: 30);
const _cap = Duration(milliseconds: 120);

/// Waits for real timers: the monitor runs on them.
Future<void> _wait([Duration d = const Duration(milliseconds: 80)]) =>
    Future<void>.delayed(d);

/// Waits until [done] holds, for at most a few seconds: on a busy machine a
/// real folder's check can take longer than its timer.
Future<void> _until(bool Function() done) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (!done() && DateTime.now().isBefore(deadline)) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  group('over a memory vault', () {
    late MemoryWorkspace ws;
    late PeriodRepository repo;
    late List<Set<String>> changes;
    late int gone;
    late VaultChangeMonitor monitor;

    setUp(() async {
      ws = MemoryWorkspace();
      repo = repositoryOver(ws);
      await repo.savePeriod(december());
      await repo.loadAll();
      changes = [];
      gone = 0;
      monitor = VaultChangeMonitor(
        repository: repo,
        hints: ws.watch,
        onChanged: changes.add,
        onFolderGone: () => gone++,
        settle: _settle,
        settleCap: _cap,
      );
    });

    tearDown(() => monitor.dispose());

    test('reports a file changed outside the app once hints settle', () async {
      ws.files['2026-12-december.yaml'] = encodePeriodYaml(
        december().copyWith(baseCurrency: 'CZK').toJson(),
      );
      ws.notifyChanged();
      ws.notifyChanged();
      await _wait();

      expect(changes, [
        {'2026-12-december.yaml'},
      ]);
    });

    test('ignores the app\'s own writes', () async {
      final loaded = (await repo.loadAllPeriods()).single;
      await repo.savePeriod(
        edit(loaded, (p) => p.copyWith(baseCurrency: 'CZK')),
      );
      await _wait();

      expect(changes, isEmpty);
    });

    test('a steady stream of hints is checked by the cap', () async {
      ws.files['2026-12-december.yaml'] = encodePeriodYaml(
        december().copyWith(baseCurrency: 'CZK').toJson(),
      );
      final ticker = Timer.periodic(
        const Duration(milliseconds: 10),
        (_) => ws.notifyChanged(),
      );
      await _wait(const Duration(milliseconds: 200));
      ticker.cancel();

      expect(changes, isNotEmpty);
      expect(changes.first, {'2026-12-december.yaml'});
    });

    test('watches the folder anew once it is back', () async {
      // A remounted share may leave the old watch open and silent.
      final vanishing = repositoryOver(ws, folderMayVanish: true);
      await vanishing.loadAll();
      var subscriptions = 0;
      var cancels = 0;
      final watching = VaultChangeMonitor(
        repository: vanishing,
        hints: () {
          subscriptions++;
          return StreamController<void>(onCancel: () => cancels++).stream;
        },
        onChanged: (_) {},
        onFolderGone: () {},
        settle: _settle,
        settleCap: _cap,
        goneRetry: const Duration(milliseconds: 50),
      );
      addTearDown(watching.dispose);
      final saved = Map.of(ws.files);
      ws.files.clear();
      await watching.checkNow();
      expect(watching.folderGone, isTrue);

      ws.files.addAll(saved);
      await _until(() => !watching.folderGone && subscriptions == 2);

      expect(watching.folderGone, isFalse);
      expect(subscriptions, 2);
      expect(cancels, 1);
    });

    test('checkNow reports a change with no hint at all', () async {
      ws.files['2026-12-january.yaml'] = encodePeriodYaml(
        december().copyWith(id: 'jan', name: 'January').toJson(),
      );

      await monitor.checkNow();

      expect(changes, [
        {'2026-12-january.yaml'},
      ]);
    });

    test('checks asked for during a check run once more, not each', () async {
      ws.files['2026-12-january.yaml'] = 'name: x';
      final first = monitor.checkNow();
      final second = monitor.checkNow();
      final third = monitor.checkNow();
      await Future.wait([first, second, third]);

      expect(changes, hasLength(1));
    });
  });

  group('over a user-picked folder', () {
    late Directory root;
    late String folder;
    late PeriodRepository repo;
    late List<Set<String>> changes;
    late int gone;
    late VaultChangeMonitor monitor;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('flatplan-monitor');
      folder = '${root.path}/vault';
      await Directory(folder).create();
      final ws = DirectoryWorkspace(folder, createFolder: false);
      repo = repositoryOver(ws, folderMayVanish: true);
      await repo.savePeriod(december());
      await repo.loadAll();
      changes = [];
      gone = 0;
      monitor = VaultChangeMonitor(
        repository: repo,
        hints: ws.watch,
        onChanged: changes.add,
        onFolderGone: () => gone++,
        settle: _settle,
        settleCap: _cap,
        goneRetry: const Duration(milliseconds: 100),
      );
    });

    tearDown(() async {
      monitor.dispose();
      await repo.dispose();
      await root.delete(recursive: true);
    });

    test('notices a file written by another program', () async {
      await File('$folder/2026-12-december.yaml').writeAsString(
        encodePeriodYaml(december().copyWith(baseCurrency: 'CZK').toJson()),
      );
      await _until(() => changes.isNotEmpty);

      expect(changes.expand((c) => c), contains('2026-12-december.yaml'));
    });

    test('says once that the folder is gone, and when it is back', () async {
      final moved = '${root.path}/elsewhere';
      await Directory(folder).rename(moved);
      await _until(() => monitor.folderGone);

      expect(gone, 1);
      expect(monitor.folderGone, isTrue);

      await Directory(moved).rename(folder);
      await _until(() => !monitor.folderGone && changes.isNotEmpty);

      expect(gone, 1);
      expect(monitor.folderGone, isFalse);
      expect(changes, isNotEmpty);
    });

    test('an emptied folder counts as gone', () async {
      await File('$folder/2026-12-december.yaml').delete();
      await monitor.checkNow();

      expect(gone, 1);
      expect(changes, isEmpty);
    });

    test('a load that found the folder gone starts the retry', () async {
      final moved = '${root.path}/elsewhere';
      await Directory(folder).rename(moved);
      monitor.noteFolderGone();
      await Directory(moved).rename(folder);
      await _until(() => !monitor.folderGone && changes.isNotEmpty);

      expect(gone, 0);
      expect(monitor.folderGone, isFalse);
      expect(changes, isNotEmpty);
    });
  });
}
