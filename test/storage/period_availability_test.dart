import 'dart:async';
import 'dart:io';

import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/period_save_problem.dart';
import 'package:flatplan/src/storage/vault_notes.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'period_fixtures.dart';

const _main = '2026-12-december.yaml';

void main() {
  late Directory temp;
  late String folder;
  late VaultNotes notes;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('flatplan_availability_');
    folder = p.join(temp.path, 'share');
    Directory(folder).createSync();
    await repositoryOver(
      DirectoryWorkspace(folder),
    ).savePeriod(december(categories: [food()]));
    notes = VaultNotes(MemoryWorkspace());
  });

  tearDown(() async {
    if (temp.existsSync()) await temp.delete(recursive: true);
  });

  PeriodRepository picked() => PeriodRepository(
    workspace: DirectoryWorkspace(folder, createFolder: false),
    policy: testPolicy,
    folderMayVanish: true,
    notes: notes,
    rereadDelay: Duration.zero,
    retryDelay: (_) => const Duration(hours: 1),
  );

  /// The share is unmounted: its mount point is left, empty.
  void unmount() {
    final backup = p.join(temp.path, 'backup');
    Directory(folder).renameSync(backup);
    Directory(folder).createSync();
  }

  void remount() {
    Directory(folder).deleteSync(recursive: true);
    Directory(p.join(temp.path, 'backup')).renameSync(folder);
  }

  group('an emptied user-picked folder', () {
    test(
      'holds a waiting edit, loads as unavailable, checks save nothing',
      () async {
        final repo = picked();
        final loaded = (await repo.loadAllPeriods()).single;
        unmount();

        await expectLater(
          repo.savePeriod(withExpense(loaded, 'a')),
          throwsA(isA<VaultFolderEmptied>()),
        );
        await expectLater(repo.loadAll(), throwsA(isA<VaultFolderEmptied>()));
        await expectLater(repo.changedFiles(), throwsA(isA<VaultFolderGone>()));
        expect(Directory(folder).listSync(), isEmpty);
        expect(repo.unsaved.single.problem, PeriodSaveVaultEmptied(folder));

        remount();
        await repo.flushPending();
        expect(repo.unsaved, isEmpty);
        final onDisk = await periodsOnDisk(DirectoryWorkspace(folder));
        expect(expenseIds(onDisk[_main]!), ['a']);
      },
    );

    test('holds an edit across a restart', () async {
      final first = picked();
      final loaded = (await first.loadAllPeriods()).single;
      unmount();
      await expectLater(
        first.savePeriod(withExpense(loaded, 'a')),
        throwsA(anything),
      );
      await first.dispose();

      final second = picked();
      await expectLater(second.loadAll(), throwsA(isA<VaultFolderEmptied>()));
      await second.flushPending();
      expect(Directory(folder).listSync(), isEmpty);
      expect(second.unsaved, hasLength(1));

      remount();
      await second.flushPending();
      final onDisk = await periodsOnDisk(DirectoryWorkspace(folder));
      expect(expenseIds(onDisk[_main]!), ['a']);
      expect(await notes.unsavedEdits(), isEmpty);
    });

    test('is used as it is once the person says so', () async {
      final repo = picked();
      final loaded = (await repo.loadAllPeriods()).single;
      unmount();
      await expectLater(repo.loadAll(), throwsA(anything));

      await repo.acceptEmptyFolder();
      final result = await repo.loadAll();

      expect(result.periods, isEmpty);
      expect(await notes.hadPeriodFiles(), isFalse);
      await repo.savePeriod(withExpense(loaded, 'a'));
      expect(File(p.join(folder, _main)).existsSync(), isTrue);
    });

    test('does not apply to a vault that may not vanish', () async {
      final repo = repositoryOver(DirectoryWorkspace(folder));
      await repo.loadAll();
      unmount();

      expect((await repo.loadAll()).periods, isEmpty);
    });
  });

  test('the workspace says which folder may vanish', () async {
    expect(DirectoryWorkspace(folder, createFolder: false).mayVanish, isTrue);
    expect(DirectoryWorkspace(folder).mayVanish, isFalse);

    final ws = MemoryWorkspace(mayVanish: true);
    final repo = PeriodRepository(workspace: ws);
    await repo.savePeriod(december());
    await repo.loadAll();
    ws.files.clear();

    await expectLater(repo.loadAll(), throwsA(isA<VaultFolderEmptied>()));
  });

  test('a missing user-picked folder is reported, never created', () async {
    final repo = picked();
    final loaded = (await repo.loadAllPeriods()).single;
    Directory(folder).renameSync(p.join(temp.path, 'backup'));

    await expectLater(
      repo.savePeriod(withExpense(loaded, 'a')),
      throwsA(isA<WorkspaceFolderMissing>()),
    );
    await expectLater(repo.loadAll(), throwsA(isA<WorkspaceFolderMissing>()));
    await expectLater(repo.changedFiles(), throwsA(isA<VaultFolderGone>()));
    expect(Directory(folder).existsSync(), isFalse);
    expect(repo.unsaved.single.problem, PeriodSaveFolderMissing(folder));
  });

  group('kept edits', () {
    test('waiting edits are kept on request and removed once saved', () async {
      final repo = picked();
      final loaded = (await repo.loadAllPeriods()).single;
      unawaited(
        repo.saveLater(
          withExpense(loaded, 'a'),
          delay: const Duration(hours: 1),
        ),
      );

      await repo.keepWaitingEdits();
      expect((await notes.unsavedEdits()).values.single.fileName, _main);

      await repo.flushPending();
      await pumpEventQueue();
      expect(await notes.unsavedEdits(), isEmpty);
    });

    test('a flush finishes forgetting the kept edits it saved', () async {
      // The app may quit right after the flush: a kept edit still on file
      // would be taken over again at the next start.
      final area = _SlowDeleteWorkspace();
      notes = VaultNotes(area);
      final repo = picked();
      final loaded = (await repo.loadAllPeriods()).single;
      unawaited(
        repo.saveLater(
          withExpense(loaded, 'a'),
          delay: const Duration(hours: 1),
        ),
      );
      await repo.keepWaitingEdits();
      expect(
        area.files.keys.where((k) => k.startsWith('unsaved-')),
        hasLength(1),
      );

      await repo.flushPending();

      expect(area.files.keys.where((k) => k.startsWith('unsaved-')), isEmpty);
    });

    test('a new repository saves a kept edit cleanly', () async {
      final repo = picked();
      final loaded = (await repo.loadAllPeriods()).single;
      unawaited(
        repo.saveLater(
          withExpense(loaded, 'a'),
          delay: const Duration(hours: 1),
        ),
      );
      await repo.keepWaitingEdits();

      final next = picked();
      expect(expenseIds((await next.loadAllPeriods()).single), ['a']);
      expect(Directory(folder).listSync(), hasLength(1));
      expect(await notes.unsavedEdits(), isEmpty);
    });

    test(
      'a kept edit whose file changed meanwhile is saved with a side file',
      () async {
        final repo = picked();
        final loaded = (await repo.loadAllPeriods()).single;
        unawaited(
          repo.saveLater(
            withExpense(loaded, 'a', at: DateTime(2026, 12, 24, 11)),
            delay: const Duration(hours: 1),
          ),
        );
        await repo.keepWaitingEdits();
        final other = repositoryOver(DirectoryWorkspace(folder));
        await other.savePeriod(
          withExpense(
            (await other.loadAllPeriods()).single,
            'b',
            at: DateTime(2026, 12, 24, 10),
          ),
        );

        await picked().loadAll();

        final onDisk = await periodsOnDisk(DirectoryWorkspace(folder));
        expect(expenseIds(onDisk[_main]!), ['a']);
        expect(expenseIds(onDisk[sideName]!), ['b']);
      },
    );

    test(
      'an edit reaching a disposed repository is saved by the live one',
      () async {
        final old = picked();
        final loaded = (await old.loadAllPeriods()).single;
        await old.dispose();
        final live = picked();
        await live.loadAll();

        await old.saveLater(withExpense(loaded, 'late'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await live.flushPending();

        final onDisk = await periodsOnDisk(DirectoryWorkspace(folder));
        expect(expenseIds(onDisk[_main]!), ['late']);
      },
    );
  });

  group('edits reaching a disposed repository', () {
    late PeriodRepository old;
    late PeriodRepository live;
    late Period loaded;
    late List<PeriodRepositoryEvent> events;

    setUp(() async {
      old = picked();
      loaded = (await old.loadAllPeriods()).single;
      await old.dispose();
      live = picked();
      events = [];
      live.events.listen(events.add);
      await live.loadAll();
    });

    test('are kept as one edit when each is made from the last', () async {
      final first = withExpense(loaded, 'x');
      unawaited(old.saveLater(first));
      await old.saveLater(withExpense(first, 'y'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await live.flushPending();

      expect(Directory(folder).listSync(), hasLength(1));
      final onDisk = await periodsOnDisk(DirectoryWorkspace(folder));
      expect(expenseIds(onDisk[_main]!), ['x', 'y']);
      expect(events.whereType<PeriodSaveConflict>(), isEmpty);
    });

    test('once saved, tell the screens to read the period again', () async {
      await old.saveLater(withExpense(loaded, 'x'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await live.flushPending();

      expect(events.whereType<PeriodSaved>().single.adopted, isTrue);
    });
  });

  group('a temporary file a crash left behind', () {
    File leftover(String target, String content, {bool old = true}) {
      final file = File(p.join(folder, '.flatplan-crash~$target.tmp'))
        ..writeAsStringSync(content);
      if (old) {
        file.setLastModifiedSync(
          DateTime.now().subtract(const Duration(minutes: 5)),
        );
      }
      return file;
    }

    Future<String> newerContent() async {
      final scratch = MemoryWorkspace(
        files: {_main: File(p.join(folder, _main)).readAsStringSync()},
      );
      final other = repositoryOver(scratch);
      await other.savePeriod(
        withExpense((await other.loadAllPeriods()).single, 'crash'),
      );
      return scratch.files[_main]!;
    }

    test('becomes a side file and a copy', () async {
      final file = leftover(_main, await newerContent());

      final result = await picked().loadAll();

      expect(file.existsSync(), isFalse);
      expect(result.copies.single.fileName, sideName);
    });

    test('finishes its write over an empty target', () async {
      final content = await newerContent();
      File(p.join(folder, _main)).writeAsStringSync('');
      final file = leftover(_main, content);

      final result = await picked().loadAll();

      expect(file.existsSync(), isFalse);
      expect(expenseIds(result.periods.single), ['crash']);
      expect(result.copies, isEmpty);
    });

    test('is removed when a period file holds the same', () async {
      final file = leftover(
        _main,
        File(p.join(folder, _main)).readAsStringSync(),
      );

      final result = await picked().loadAll();

      expect(file.existsSync(), isFalse);
      expect(result.copies, isEmpty);
    });

    test('is left alone while fresh or when not a period', () async {
      final fresh = leftover(_main, await newerContent(), old: false);
      final stats = leftover('current_stats.md', '# stats');
      final cut = leftover(_main.replaceFirst('december', 'x'), 'id: [');

      await picked().loadAll();

      expect(fresh.existsSync(), isTrue);
      expect(stats.existsSync(), isTrue);
      expect(cut.existsSync(), isTrue);
    });
  });
}

/// Deletes a moment late, as a slow disk does.
class _SlowDeleteWorkspace extends MemoryWorkspace {
  @override
  Future<void> delete(String name) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await super.delete(name);
  }
}
