import 'dart:async';
import 'dart:io';

import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/storage/period_lineage.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';

import 'period_fixtures.dart';

const _main = '2026-12-december.yaml';

void main() {
  late _HookedWorkspace ws;
  late PeriodRepository repo;
  late Period loaded;

  /// What another device writes: [loaded] plus expense [id], at [at].
  Future<String> outsideWrite(String id, DateTime at) async {
    final other = repositoryOver(MemoryWorkspace(files: Map.of(ws.files)));
    final theirs = (await other.loadAllPeriods()).single;
    await other.savePeriod(withExpense(theirs, id, at: at));
    final content = other.workspace is MemoryWorkspace
        ? (other.workspace as MemoryWorkspace).files[_main]!
        : throw StateError('memory');
    ws.files[_main] = content;
    return content;
  }

  setUp(() async {
    ws = _HookedWorkspace();
    await repositoryOver(ws).savePeriod(december(categories: [food()]));
    repo = repositoryOver(ws);
    loaded = (await repo.loadAllPeriods()).single;
  });

  test('an edit of the loaded period saves cleanly', () async {
    expect(await repo.savePeriod(withExpense(loaded, 'a')), isNull);

    expect(ws.files.keys, [_main]);
    expect(expenseIds((await periodsOnDisk(ws))[_main]!), ['a']);
  });

  test('an edit of a saved edit saves cleanly', () async {
    final first = withExpense(loaded, 'a');
    await repo.savePeriod(first);

    expect(await repo.savePeriod(withExpense(first, 'b')), isNull);
    expect(ws.files.keys, [_main]);
  });

  test(
    'an edit made while the save of its original runs saves cleanly',
    () async {
      final first = withExpense(loaded, 'a');
      final gate = Completer<void>();
      ws.beforeWrite = (_) => gate.future;
      final firstSave = repo.savePeriod(first);
      await pumpEventQueue();
      final secondSave = repo.savePeriod(withExpense(first, 'b'));
      ws.beforeWrite = null;
      gate.complete();

      expect(await firstSave, isNull);
      expect(await secondSave, isNull);
      expect(ws.files.keys, [_main]);
      expect(expenseIds((await periodsOnDisk(ws))[_main]!), ['a', 'b']);
    },
  );

  test('an outside change and a newer app edit: the app\'s version stays, '
      'the other is kept beside it', () async {
    final theirs = await outsideWrite('b', DateTime(2026, 12, 24, 10));
    final events = <PeriodRepositoryEvent>[];
    repo.events.listen(events.add);

    final conflict = await repo.savePeriod(
      withExpense(loaded, 'a', at: DateTime(2026, 12, 24, 11)),
    );

    expect(conflict?.kind, ConflictKind.keptMine);
    expect(conflict?.sideFileName, sideName);
    expect(conflict?.fileName, _main);
    expect(conflict?.periodName, 'December');
    expect(ws.files[sideName], theirs);
    expect(expenseIds((await periodsOnDisk(ws))[_main]!), ['a']);
    await pumpEventQueue();
    expect(events, contains(conflict));
  });

  test('an outside change newer than the app edit stays in the file', () async {
    final theirs = await outsideWrite('b', DateTime(2026, 12, 24, 13));
    final mine = withExpense(loaded, 'a', at: DateTime(2026, 12, 24, 11));

    final conflict = await repo.savePeriod(mine);

    expect(conflict?.kind, ConflictKind.keptTheirs);
    expect(ws.files[_main], theirs);
    expect(expenseIds((await periodsOnDisk(ws))[sideName]!), ['a']);

    // A further edit of that history meets the other version again.
    final again = await repo.savePeriod(
      withExpense(mine, 'c', at: DateTime(2026, 12, 24, 12)),
    );
    expect(again?.kind, ConflictKind.keptTheirs);
    expect(ws.files[_main], theirs);
  });

  test(
    'a target that cannot be read is left alone; the edit is saved aside',
    () async {
      ws.unreadable.add(_main);
      final before = ws.files[_main];

      final conflict = await repo.savePeriod(withExpense(loaded, 'a'));

      expect(conflict?.kind, ConflictKind.savedAside);
      expect(ws.files[_main], before);
      expect(ws.files[sideName], contains('id: a'));
    },
  );

  test('a half-written target that completes within the re-reads saves '
      'normally', () async {
    final full = ws.files[_main]!;
    ws.files[_main] = full.substring(0, full.length ~/ 2);
    var reads = 0;
    ws.onRead = (name) {
      if (name == _main && ++reads == 2) ws.files[_main] = full;
    };

    expect(await repo.savePeriod(withExpense(loaded, 'a')), isNull);
    expect(ws.files.keys, [_main]);
  });

  test('a target that stays cut off is left alone', () async {
    final cut = ws.files[_main]!.substring(0, 20);
    ws.files[_main] = '$cut: [';

    final conflict = await repo.savePeriod(withExpense(loaded, 'a'));

    expect(conflict?.kind, ConflictKind.savedAside);
    expect(ws.files[_main], '$cut: [');
  });

  test('an empty target that stays empty is left alone', () async {
    ws.files[_main] = '';

    final conflict = await repo.savePeriod(withExpense(loaded, 'a'));

    expect(conflict?.kind, ConflictKind.savedAside);
    expect(ws.files[_main], '');
  });

  test('a file already holding the edit is no conflict', () async {
    final mine = withExpense(loaded, 'a');
    final other = repositoryOver(MemoryWorkspace(files: ws.files));
    await other.savePeriod(
      markEdited((await other.loadAllPeriods()).single, mine),
    );

    expect(await repo.savePeriod(mine), isNull);
    expect(ws.files.keys, [_main]);
  });

  test('a taken side name gets a number', () async {
    ws.files[sideName] = 'earlier';
    await outsideWrite('b', DateTime(2026, 12, 24, 10));

    final conflict = await repo.savePeriod(withExpense(loaded, 'a'));

    expect(ws.files[sideName], 'earlier');
    expect(
      conflict?.sideFileName,
      '2026-12-december.conflict-2026-12-24-1432-2.yaml',
    );
  });

  test('a target that changes between the check and the write is checked '
      'again', () async {
    late String theirs;
    ws.beforeWrite = (name) async {
      if (name != _main) return;
      ws.beforeWrite = null;
      theirs = await outsideWrite('b', DateTime(2026, 12, 24, 10));
    };

    final conflict = await repo.savePeriod(withExpense(loaded, 'a'));

    expect(conflict?.kind, ConflictKind.keptMine);
    expect(ws.files[sideName], theirs);
    expect(expenseIds((await periodsOnDisk(ws))[_main]!), ['a']);
  });

  test('a target that keeps changing gets the edit beside it', () async {
    var n = 0;
    final theirs = <String>[];
    ws.beforeWrite = (name) async {
      if (name != _main) return;
      theirs.add(await outsideWrite('b${n++}', DateTime(2026, 12, 24, 10)));
    };

    final conflict = await repo.savePeriod(withExpense(loaded, 'a'));

    expect(conflict?.kind, ConflictKind.savedAside);
    final onDisk = await periodsOnDisk(ws);
    expect(
      onDisk.values.where((p) => expenseIds(p).contains('a')),
      hasLength(1),
    );
    // No version the other side wrote meanwhile is lost either: each is in
    // the main file or kept beside it.
    expect(theirs, isNotEmpty);
    for (final version in theirs) {
      expect(ws.files.values, contains(version));
    }
  });

  test('a target now holding another period is left to it', () async {
    final otherContent = ws.files[_main]!.replaceFirst('id: p1', 'id: p2');
    ws.files[_main] = otherContent;

    expect(await repo.savePeriod(withExpense(loaded, 'a')), isNull);

    expect(ws.files[_main], otherContent);
    expect(repo.filenameForPeriod('p1'), '2026-12-december-2.yaml');
  });

  test('a deleted period file is written again', () async {
    ws.files.remove(_main);

    expect(await repo.savePeriod(withExpense(loaded, 'a')), isNull);
    expect(expenseIds((await periodsOnDisk(ws))[_main]!), ['a']);
  });

  test('a renamed period file keeps its new name', () async {
    ws.files['dec.yaml'] = ws.files.remove(_main)!;

    expect(await repo.savePeriod(withExpense(loaded, 'a')), isNull);

    expect(ws.files.keys, ['dec.yaml']);
  });

  test('a new period takes a free name', () async {
    final fresh = december(id: 'p2', name: 'Winter');

    expect(await repo.savePeriod(fresh), isNull);
    expect(ws.files.keys, contains('2026-12-winter.yaml'));
  });

  test('a new period meeting a file of its own id is a conflict', () async {
    final again = december(categories: [food()], lastModified: DateTime(2026));

    final conflict = await repositoryOver(ws).savePeriod(again);

    expect(conflict?.kind, ConflictKind.keptTheirs);
  });

  test('a period of another vault is refused', () async {
    final elsewhere = december();
    markRead(
      elsewhere,
      const PeriodRevision(location: '/other', fileName: 'x.yaml', hash: 'h'),
    );

    expect(() => repo.savePeriod(elsewhere), throwsArgumentError);
  });

  test('a period of another vault is not kept for this one after it closed '
      'either', () async {
    final elsewhere = december();
    markRead(
      elsewhere,
      const PeriodRevision(location: '/other', fileName: 'x.yaml', hash: 'h'),
    );
    await repo.dispose();

    expect(() => repo.saveLater(elsewhere), throwsArgumentError);
    await expectLater(repo.savePeriod(elsewhere), throwsArgumentError);
  });

  test('a period whose file did not read at the last load is saved beside '
      'that file, not into a new one', () async {
    final broken = '${ws.files[_main]!.substring(0, 20)}: [';
    ws.files[_main] = broken;
    await repo.loadAll(); // the file fails to load

    final conflict = await repo.savePeriod(withExpense(loaded, 'a'));

    expect(conflict?.kind, ConflictKind.savedAside);
    expect(conflict?.fileName, _main);
    expect(ws.files[_main], broken);
    expect(ws.files.keys, unorderedEquals([_main, sideName]));
    expect(ws.files[sideName], contains('id: a'));
  });

  test('a period whose file did not read at the last load and reads again '
      'saves cleanly', () async {
    final good = ws.files[_main]!;
    ws.files[_main] = '${good.substring(0, 20)}: [';
    await repo.loadAll();
    ws.files[_main] = good;

    expect(await repo.savePeriod(withExpense(loaded, 'a')), isNull);
    expect(ws.files.keys, [_main]);
  });

  test('a newer edit that cannot replace the changed file keeps one side '
      'file however often it is retried', () async {
    final theirs = await outsideWrite('b', DateTime(2026, 12, 24, 10));
    var refuse = true;
    ws.beforeWrite = (name) async {
      if (refuse && name == _main) {
        throw FileSystemException('Access is denied', name);
      }
    };

    await expectLater(
      repo.savePeriod(withExpense(loaded, 'a')),
      throwsA(isA<FileSystemException>()),
    );
    await repo.flushPending();
    await repo.flushPending();
    expect(ws.files.keys.where((f) => f.contains('.conflict-')), [sideName]);

    refuse = false;
    await repo.flushPending();
    expect(repo.unsaved, isEmpty);
    expect(ws.files.keys, unorderedEquals([_main, sideName]));
    expect(ws.files[sideName], theirs);
    expect(expenseIds((await periodsOnDisk(ws))[_main]!), ['a']);
  });

  test('a side file removed meanwhile is written again before the file is '
      'replaced', () async {
    final theirs = await outsideWrite('b', DateTime(2026, 12, 24, 10));
    var refuse = true;
    ws.beforeWrite = (name) async {
      if (refuse && name == _main) {
        throw FileSystemException('Access is denied', name);
      }
    };
    await expectLater(
      repo.savePeriod(withExpense(loaded, 'a')),
      throwsA(isA<FileSystemException>()),
    );
    ws.files.remove(sideName);

    refuse = false;
    await repo.flushPending();
    expect(ws.files[sideName], theirs);
    expect(expenseIds((await periodsOnDisk(ws))[_main]!), ['a']);
  });

  test('a failed write is reported and the edit is kept', () async {
    ws.failWrites = true;
    final events = <PeriodRepositoryEvent>[];
    repo.events.listen(events.add);
    final mine = withExpense(loaded, 'a');

    await expectLater(
      repo.savePeriod(mine),
      throwsA(isA<FileSystemException>()),
    );
    await pumpEventQueue();

    expect(repo.unsaved.single.periodId, 'p1');
    expect(events.whereType<PeriodSaveFailed>().single.periodName, 'December');
    expect(
      (await repo.loadAll()).periods.single,
      same(mine),
      reason: 'a reload keeps the unsaved edit on screen',
    );

    ws.failWrites = false;
    await repo.flushPending();
    expect(repo.unsaved, isEmpty);
    expect(expenseIds((await periodsOnDisk(ws))[_main]!), ['a']);
  });
}

class _HookedWorkspace extends MemoryWorkspace {
  Future<void> Function(String name)? beforeWrite;
  void Function(String name)? onRead;
  final unreadable = <String>{};
  bool failWrites = false;

  @override
  Future<String> readString(String name) {
    onRead?.call(name);
    if (unreadable.contains(name)) {
      return Future.error(FileSystemException('Permission denied', name));
    }
    return super.readString(name);
  }

  @override
  Future<bool> writeStringIf(
    String name,
    String content, {
    required String? expected,
  }) async {
    if (failWrites) throw FileSystemException('No space left on device', name);
    await beforeWrite?.call(name);
    return super.writeStringIf(name, content, expected: expected);
  }
}
