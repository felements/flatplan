import 'dart:async';
import 'dart:io';

import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';

import 'period_fixtures.dart';

const _main = '2026-12-december.yaml';
const _short = Duration(milliseconds: 30);

void main() {
  late _GatedWorkspace ws;
  late PeriodRepository repo;
  late Period loaded;
  late List<PeriodRepositoryEvent> events;

  setUp(() async {
    ws = _GatedWorkspace();
    await repositoryOver(ws).savePeriod(december(categories: [food()]));
    repo = repositoryOver(ws);
    events = [];
    repo.events.listen(events.add);
    loaded = (await repo.loadAllPeriods()).single;
    ws.writes = 0;
  });

  Future<List<String>> onDisk() async =>
      expenseIds((await periodsOnDisk(ws))[_main]!);

  test('a debounced edit is written after its delay, not before', () async {
    final saved = repo.saveLater(withExpense(loaded, 'a'), delay: _short);

    expect(await onDisk(), isEmpty);
    await saved;
    expect(await onDisk(), ['a']);
    expect(events.whereType<PeriodSaved>().single.debounced, isTrue);
  });

  test('an edit of a waiting edit replaces it: one write with both', () async {
    final first = withExpense(loaded, 'a');
    final one = repo.saveLater(first, delay: _short);
    final two = repo.saveLater(withExpense(first, 'b'), delay: _short);

    await Future.wait([one, two]);

    expect(await onDisk(), ['a', 'b']);
    expect(ws.writes, 1);
  });

  test('an edit not made from the waiting one waits behind it', () async {
    final a = withExpense(loaded, 'a', at: DateTime(2026, 12, 24, 10));
    final b = withExpense(loaded, 'b', at: DateTime(2026, 12, 24, 11));
    await Future.wait([
      repo.saveLater(a, delay: _short),
      repo.saveLater(b, delay: _short),
    ]);

    // Both are on disk: b in the file, a beside it.
    final all = (await periodsOnDisk(ws)).values.map(expenseIds).toList();
    expect(
      all,
      containsAll([
        ['a'],
        ['b'],
      ]),
    );
  });

  test(
    'an immediate save of a waiting edit\'s descendant writes once',
    () async {
      final first = withExpense(loaded, 'a');
      final later = repo.saveLater(first, delay: const Duration(hours: 1));
      await repo.savePeriod(withExpense(first, 'b'));
      await later;

      expect(await onDisk(), ['a', 'b']);
      expect(ws.writes, 1);
    },
  );

  test('flushPending writes what waits at once', () async {
    unawaited(
      repo.saveLater(withExpense(loaded, 'a'), delay: const Duration(hours: 1)),
    );

    await repo.flushPending();

    expect(await onDisk(), ['a']);
  });

  test('a load saves what waits first', () async {
    unawaited(
      repo.saveLater(withExpense(loaded, 'a'), delay: const Duration(hours: 1)),
    );

    final result = await repo.loadAll();

    expect(expenseIds(result.periods.single), ['a']);
    expect(await onDisk(), ['a']);
  });

  test('an edit made while a load reads stays in its result', () async {
    ws.pauseRead = _main;
    final load = repo.loadAll();
    await ws.paused.future;
    final mine = withExpense(loaded, 'a');
    unawaited(repo.saveLater(mine, delay: const Duration(hours: 1)));
    ws.release.complete();

    expect((await load).periods.single, same(mine));
    await repo.flushPending();
  });

  test('loads, flushes and checks asked for together all finish', () async {
    unawaited(repo.saveLater(withExpense(loaded, 'a'), delay: Duration.zero));

    await Future.wait([
      repo.loadAll(),
      repo.flushPending(),
      repo.changedFiles(),
      repo.loadAll(),
    ]).timeout(const Duration(seconds: 5));
  });

  test('a failed save stays waiting, is announced once and retried', () async {
    final retrying = PeriodRepository(
      workspace: ws,
      policy: testPolicy,
      rereadDelay: Duration.zero,
      retryDelay: (_) => _short,
    );
    final announced = <PeriodRepositoryEvent>[];
    retrying.events.listen(announced.add);
    final mine = withExpense((await retrying.loadAllPeriods()).single, 'a');
    ws.failWrites = true;

    await retrying.saveLater(mine, delay: Duration.zero);
    await Future<void>.delayed(_short * 3);

    expect(announced.whereType<PeriodSaveFailed>(), hasLength(1));
    expect(retrying.unsaved.single.problem, isNotNull);
    expect((await retrying.loadAll()).periods.single, same(mine));

    ws.failWrites = false;
    await Future<void>.delayed(_short * 3);
    expect(await onDisk(), ['a']);
    expect(retrying.unsaved, isEmpty);
    expect(announced.whereType<PeriodUnsavedChanged>(), hasLength(2));
  });

  test('an edit waiting behind a failing one learns of the failure', () async {
    ws.failWrites = true;
    unawaited(
      repo.saveLater(withExpense(loaded, 'a'), delay: const Duration(hours: 1)),
    );

    // Not made from the first edit: it waits behind it, and its caller
    // hears that it could not be saved rather than waiting for ever.
    await expectLater(
      repo
          .savePeriod(withExpense(loaded, 'b'))
          .timeout(const Duration(seconds: 2)),
      throwsA(isA<FileSystemException>()),
    );
  });

  test('a long task says the vault is not responding', () async {
    final slow = PeriodRepository(
      workspace: ws,
      policy: testPolicy,
      slowTask: _short,
    );
    final announced = <PeriodRepositoryEvent>[];
    slow.events.listen(announced.add);
    ws.pauseRead = _main;

    final load = slow.loadAll();
    await ws.paused.future;
    await Future<void>.delayed(_short * 2);
    ws.release.complete();
    await load;

    expect(announced.whereType<VaultNotResponding>(), hasLength(1));
  });

  test('a vault call that fails at once leaves no watchdog behind', () async {
    final refusing = PeriodRepository(
      workspace: _ThrowsAtOnceWorkspace(Map.of(ws.files)),
      policy: testPolicy,
      slowTask: const Duration(milliseconds: 50),
    );
    final announced = <PeriodRepositoryEvent>[];
    refusing.events.listen(announced.add);

    final result = await refusing.loadAll();
    await Future<void>.delayed(const Duration(milliseconds: 150));

    expect(result.failures, isNotEmpty);
    expect(announced.whereType<VaultNotResponding>(), isEmpty);
  });

  test(
    'a long task whose every call answers is not "not responding"',
    () async {
      // Many files on a slow share: the load takes long, each read does not.
      final share = _SlowEachWorkspace();
      final writer = PeriodRepository(workspace: share);
      for (var month = 1; month <= 12; month++) {
        await writer.savePeriod(december(id: 'p$month', name: 'Month $month'));
      }
      // Each call a tenth of the limit, the load well past it.
      share.delay = const Duration(milliseconds: 40);
      final slow = PeriodRepository(
        workspace: share,
        policy: testPolicy,
        slowTask: const Duration(milliseconds: 400),
      );
      final announced = <PeriodRepositoryEvent>[];
      slow.events.listen(announced.add);

      final watch = Stopwatch()..start();
      await slow.loadAll();

      expect(watch.elapsed, greaterThan(const Duration(milliseconds: 400)));
      expect(announced.whereType<VaultNotResponding>(), isEmpty);
    },
  );

  test('a disposed repository saves what waits first', () async {
    unawaited(
      repo.saveLater(withExpense(loaded, 'a'), delay: const Duration(hours: 1)),
    );

    await repo.dispose();

    expect(await onDisk(), ['a']);
  });
}

class _GatedWorkspace extends MemoryWorkspace {
  var writes = 0;
  bool failWrites = false;
  String? pauseRead;
  final paused = Completer<void>();
  final release = Completer<void>();

  @override
  Future<String> readString(String name) async {
    if (name == pauseRead) {
      pauseRead = null;
      paused.complete();
      await release.future;
    }
    return super.readString(name);
  }

  @override
  Future<bool> writeStringIf(
    String name,
    String content, {
    required String? expected,
  }) {
    if (failWrites) {
      return Future.error(FileSystemException('No space left on device', name));
    }
    writes++;
    return super.writeStringIf(name, content, expected: expected);
  }
}

/// Answers every call after [delay].
class _SlowEachWorkspace extends MemoryWorkspace {
  Duration delay = Duration.zero;

  @override
  Future<List<String>> listFiles() async {
    await Future<void>.delayed(delay);
    return super.listFiles();
  }

  @override
  Future<bool> exists(String name) async {
    await Future<void>.delayed(delay);
    return super.exists(name);
  }

  @override
  Future<String> readString(String name) async {
    await Future<void>.delayed(delay);
    return super.readString(name);
  }
}

/// Throws from `readString` before returning a future, as a name check
/// does.
class _ThrowsAtOnceWorkspace extends MemoryWorkspace {
  _ThrowsAtOnceWorkspace(Map<String, String> files) : super(files: files);

  @override
  Future<String> readString(String name) =>
      throw ArgumentError.value(name, 'name', 'not a safe file name');
}
