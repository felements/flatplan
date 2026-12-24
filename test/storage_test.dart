import 'dart:async';
import 'dart:io';

import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/storage/period_lineage.dart';
import 'package:flatplan/src/storage/period_load_problem.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';

Period _period({
  required String id,
  required String name,
  DateTime? startDate,
}) => Period(
  id: id,
  name: name,
  startDate: startDate ?? DateTime(2026, 3, 1),
  baseCurrency: 'EUR',
  lastModified: DateTime(2026, 3, 1),
);

/// [period] edited by [change], as a notifier records it: made from [period].
Period _edit(Period period, Period Function(Period) change) =>
    markEdited(period, change(period));

/// Holds the read of [pauseOn] until [release] completes, so a test can act
/// while loadAll is part-way through the vault.
class _PausingWorkspace extends MemoryWorkspace {
  String? pauseOn;
  final reached = Completer<void>();
  final release = Completer<void>();

  @override
  Future<String> readString(String name) async {
    if (name == pauseOn) {
      pauseOn = null;
      reached.complete();
      await release.future;
    }
    return super.readString(name);
  }
}

/// Fails every write while [failWrites] is set.
class _FailingWritesWorkspace extends MemoryWorkspace {
  bool failWrites = true;

  @override
  Future<void> writeString(String name, String content) => failWrites
      ? Future.error(StateError('disk full'))
      : super.writeString(name, content);

  @override
  Future<bool> writeStringIf(
    String name,
    String content, {
    required String? expected,
  }) => failWrites
      ? Future.error(StateError('disk full'))
      : super.writeStringIf(name, content, expected: expected);
}

/// Holds files the system refuses to read.
class _UnreadableWorkspace extends MemoryWorkspace {
  @override
  Future<String> readString(String name) =>
      Future.error(FileSystemException('Permission denied', name));
}

void main() {
  group('PeriodRepository', () {
    late MemoryWorkspace ws;
    late PeriodRepository repo;

    setUp(() {
      ws = MemoryWorkspace();
      repo = PeriodRepository(workspace: ws);
    });

    test('generates human-readable filename for normal period', () async {
      await repo.savePeriod(
        _period(
          id: '1234-uuid',
          name: 'October 2025 Budget',
          startDate: DateTime(2025, 10, 1),
        ),
      );

      expect(await ws.listFiles(), ['2025-10-october_2025_budget.yaml']);
    });

    test('generates filename for template', () async {
      await repo.savePeriod(
        _period(
          id: '5678-uuid',
          name: 'My Custom Template',
          startDate: DateTime(2025, 1, 1),
        ),
      );

      expect(await ws.listFiles(), ['my_custom_template.yaml']);
    });

    test('filenameForPeriod returns the physical filename after save and load',
        () async {
      await repo.savePeriod(_period(id: 'abc-uuid', name: 'March 2026'));
      expect(repo.filenameForPeriod('abc-uuid'), '2026-03-march_2026.yaml');

      final freshRepo = PeriodRepository(workspace: ws);
      expect(freshRepo.filenameForPeriod('abc-uuid'), isNull);
      await freshRepo.loadAllPeriods();
      expect(
        freshRepo.filenameForPeriod('abc-uuid'),
        '2026-03-march_2026.yaml',
      );
    });

    test('handles empty or special character names gracefully', () async {
      await repo.savePeriod(
        _period(
          id: 'uuid-1111',
          name: '!!! --- ***',
          startDate: DateTime(2026, 3, 5),
        ),
      );

      expect(await ws.listFiles(), ['2026-03-uuid-1111.yaml']);
    });

    group('names a new file in ASCII', () {
      test('for a Cyrillic name', () async {
        await repo.savePeriod(
          _period(
            id: 'uuid',
            name: 'Декабрь 2026',
            startDate: DateTime(2026, 12),
          ),
        );

        expect(await ws.listFiles(), ['2026-12-dekabr_2026.yaml']);
      });

      test('numbering two names that fold to the same letters', () async {
        for (final name in ['Září', 'Zari']) {
          await repo.savePeriod(
            _period(id: name, name: name, startDate: DateTime(2026, 9)),
          );
        }

        expect(repo.filenameForPeriod('Září'), '2026-09-zari.yaml');
        expect(repo.filenameForPeriod('Zari'), '2026-09-zari-2.yaml');
      });

      test('but keeps the name of a file that already exists', () async {
        final period = _period(
          id: 'uuid',
          name: 'Декабрь 2026',
          startDate: DateTime(2026, 12),
        );
        await repo.savePeriod(period);
        await ws.writeString(
          '2026-12-2026.yaml',
          await ws.readString('2026-12-dekabr_2026.yaml'),
        );
        await ws.delete('2026-12-dekabr_2026.yaml');

        final reopened = PeriodRepository(workspace: ws);
        await reopened.loadAll();
        await reopened.savePeriod(
          _edit(period, (p) => p.copyWith(baseCurrency: 'CZK')),
        );

        expect(await ws.listFiles(), ['2026-12-2026.yaml']);
      });

      test('falling back to the id for a script it cannot spell', () async {
        await repo.savePeriod(
          _period(
            id: 'uuid-1111',
            name: 'दिसंबर',
            startDate: DateTime(2026, 12),
          ),
        );

        expect(await ws.listFiles(), ['2026-12-uuid-1111.yaml']);
      });
    });

    test('loadAll reports malformed YAML and still returns valid periods',
        () async {
      await repo.savePeriod(_period(id: 'good-uuid', name: 'March 2026'));
      await ws.writeString('broken.yaml', 'foo: [1, 2');

      final result = await PeriodRepository(workspace: ws).loadAll();

      expect(result.periods.map((p) => p.id), ['good-uuid']);
      expect(result.failures.length, 1);
      expect(result.failures.single.fileName, 'broken.yaml');
      expect(result.failures.single.location, 'in-memory/broken.yaml');
      expect(
        result.failures.single.problem,
        const PeriodYamlInvalid(
          line: 1,
          column: 11,
          detail: "While parsing a flow sequence, expected ',' or ']'.",
        ),
      );
    });

    test('loadAll reports a document whose top level is not a mapping',
        () async {
      await ws.writeString('list.yaml', '- one\n- two\n');

      final result = await repo.loadAll();

      expect(result.periods, isEmpty);
      expect(result.failures.single.fileName, 'list.yaml');
      expect(result.failures.single.problem, const PeriodNotAMapping());
    });

    group('loadAll names the field that cannot be read and its line', () {
      /// The problem of a period file that is [lines].
      Future<PeriodLoadProblem> problemIn(List<String> lines) async {
        await ws.writeString('bad_field.yaml', lines.join('\n'));

        final result = await repo.loadAll();

        expect(result.periods, isEmpty);
        expect(result.failures.single.fileName, 'bad_field.yaml');
        return result.failures.single.problem;
      }

      const valid = [
        'base_currency: EUR',
        'id: x',
        'last_modified: "2026-03-01"',
        'name: March',
        'start_date: "2026-03-01"',
      ];

      /// [valid] with the line of [field] replaced by [line].
      List<String> having(String field, String line) => [
        for (final original in valid)
          original.startsWith('$field:') ? line : original,
      ];

      test('when it is empty', () async {
        expect(
          await problemIn(having('name', 'name:')),
          const PeriodFieldMissing('name', line: 4),
        );
      });

      test('when it is missing, where its entry starts', () async {
        expect(
          await problemIn([
            '# My budget',
            ...valid.where((line) => !line.startsWith('name:')),
          ]),
          const PeriodFieldMissing('name', line: 2),
        );
      });

      test('when it does not parse, with the reason', () async {
        expect(
          await problemIn(having('start_date', 'start_date: not-a-date')),
          isA<PeriodFieldInvalid>()
              .having((p) => p.field, 'field', 'start_date')
              .having((p) => p.line, 'line', 5)
              .having((p) => p.detail, 'detail', contains('Invalid date')),
        );
      });

      test('when it is of another type', () async {
        expect(
          await problemIn(having('name', 'name: 2026')),
          isA<PeriodFieldInvalid>()
              .having((p) => p.field, 'field', 'name')
              .having((p) => p.line, 'line', 4)
              .having((p) => p.detail, 'detail', isNotEmpty),
        );
      });

      test('in the category it belongs to', () async {
        expect(
          await problemIn([
            ...valid,
            'categories:',
            '  - id: food',
            '    name: Food',
            '  - id: rent',
            '    limit: 500',
          ]),
          const PeriodFieldMissing('name', line: 9),
        );
      });

      test('in a payment of a category', () async {
        expect(
          await problemIn([
            ...valid,
            'categories:',
            '  - id: food',
            '    name: Food',
            '    planned_expenses:',
            '      - id: shop',
            '        description: Weekly shop',
            '        amount: much',
          ]),
          isA<PeriodFieldInvalid>()
              .having((p) => p.field, 'field', 'amount')
              .having((p) => p.line, 'line', 12),
        );
      });
    });

    test('loadAll reports a file the system would not let it read', () async {
      final unreadable = _UnreadableWorkspace();
      await unreadable.writeString('locked.yaml', 'id: x\n');

      final result = await PeriodRepository(workspace: unreadable).loadAll();

      expect(
        result.failures.single.problem,
        isA<PeriodUnreadable>().having(
          (p) => p.detail,
          'detail',
          contains('Permission denied'),
        ),
      );
    });

    test('loadAll ignores files that are not yaml', () async {
      await ws.writeString('current_stats.md', '# stats');

      final result = await repo.loadAll();

      expect(result.periods, isEmpty);
      expect(result.failures, isEmpty);
    });

    test('a conflict side file is a copy, so ids stay unique', () async {
      await repo.savePeriod(_period(id: 'dup-uuid', name: 'March 2026'));
      final content = await ws.readString('2026-03-march_2026.yaml');
      await ws.writeString(
        '2026-03-march_2026.conflict-2026-09-16-1432.yaml',
        content,
      );

      final result = await PeriodRepository(workspace: ws).loadAll();

      expect(result.periods.map((p) => p.id), ['dup-uuid']);
      expect(result.failures, isEmpty);
      expect(
        result.copies.single.fileName,
        '2026-03-march_2026.conflict-2026-09-16-1432.yaml',
      );
      expect(result.copies.single.sameAsMain, isTrue);
    });

    test('savePeriod does not reuse the filename of a file that failed to load',
        () async {
      await ws.writeString('2026-03-march_2026.yaml', 'foo: [1, 2');
      await repo.loadAll();

      await repo.savePeriod(_period(id: 'new-uuid', name: 'March 2026'));

      expect(await ws.readString('2026-03-march_2026.yaml'), 'foo: [1, 2');
      expect(
        repo.filenameForPeriod('new-uuid'),
        isNot('2026-03-march_2026.yaml'),
      );
    });

    group('never overwrites another period\'s file', () {
      /// Every period id the vault loads, sorted, duplicates kept.
      Future<List<String>> loadedIds([VaultWorkspace? vault]) async => [
        for (final p in await PeriodRepository(
          workspace: vault ?? ws,
        ).loadAllPeriods())
          p.id,
      ]..sort();

      test('a second period with the same name and start month', () async {
        await repo.savePeriod(_period(id: 'first', name: 'December'));
        await repo.savePeriod(
          _period(
            id: 'second',
            name: 'December',
            startDate: DateTime(2026, 3, 15),
          ),
        );

        expect(await ws.listFiles(), [
          '2026-03-december-2.yaml',
          '2026-03-december.yaml',
        ]);
        expect(await loadedIds(), ['first', 'second']);
      });

      test('a new period after the vault was loaded from disk', () async {
        await repo.savePeriod(_period(id: 'first', name: 'December'));

        final appRepo = PeriodRepository(workspace: ws);
        await appRepo.loadAll();
        await appRepo.savePeriod(_period(id: 'second', name: 'December'));

        expect(await loadedIds(), ['first', 'second']);
      });

      test('a file on disk the repository has not loaded yet', () async {
        await repo.savePeriod(_period(id: 'first', name: 'December'));

        final unloaded = PeriodRepository(workspace: ws);
        await unloaded.savePeriod(_period(id: 'second', name: 'December'));

        expect(await loadedIds(), ['first', 'second']);
      });

      test('a file on disk that cannot be read', () async {
        await ws.writeString('2026-03-december.yaml', 'foo: [1, 2');

        await repo.savePeriod(_period(id: 'second', name: 'December'));

        expect(await ws.readString('2026-03-december.yaml'), 'foo: [1, 2');
        expect(repo.filenameForPeriod('second'), '2026-03-december-2.yaml');
      });

      test('two templates with the same name', () async {
        await repo.savePeriod(_period(id: 'first', name: 'Template'));
        await repo.savePeriod(
          _period(
            id: 'second',
            name: 'Template',
            startDate: DateTime(2027, 5, 1),
          ),
        );

        expect(await ws.listFiles(), ['template-2.yaml', 'template.yaml']);
        expect(await loadedIds(), ['first', 'second']);
      });

      test('a renamed period keeps its file from a newcomer', () async {
        await repo.savePeriod(_period(id: 'first', name: 'December'));
        await repo.savePeriod(_period(id: 'first', name: 'Winter'));
        await repo.savePeriod(_period(id: 'second', name: 'December'));

        expect(repo.filenameForPeriod('first'), '2026-03-december.yaml');
        expect(repo.filenameForPeriod('second'), '2026-03-december-2.yaml');
        expect(await loadedIds(), ['first', 'second']);
      });

      test('two new periods saved at the same time', () async {
        await Future.wait([
          repo.savePeriod(_period(id: 'first', name: 'December')),
          repo.savePeriod(_period(id: 'second', name: 'December')),
        ]);

        expect(await loadedIds(), ['first', 'second']);
      });

      test('re-saving a period from an unloaded repository updates its own '
          'file instead of copying it', () async {
        final first = _period(id: 'first', name: 'December');
        await repo.savePeriod(first);

        final unloaded = PeriodRepository(workspace: ws);
        await unloaded.savePeriod(
          _edit(first, (p) => p.copyWith(baseCurrency: 'CZK')),
        );

        expect(await ws.listFiles(), ['2026-03-december.yaml']);
        final reloaded = await PeriodRepository(workspace: ws).loadAllPeriods();
        expect(reloaded.single.baseCurrency, 'CZK');
      });

      test(
        'a save during a reload still goes to the period\'s own file',
        () async {
          final paused = _PausingWorkspace();
          final appRepo = PeriodRepository(workspace: paused);
          final december = _period(id: 'first', name: 'December');
          await appRepo.savePeriod(december);
          // Renamed: its file name no longer follows from its name.
          final winter = _edit(december, (p) => p.copyWith(name: 'Winter'));
          await appRepo.savePeriod(winter);

          paused.pauseOn = '2026-03-december.yaml';
          final reload = appRepo.loadAll();
          await paused.reached.future;
          // Queued behind the reload: awaiting it here would wait forever.
          final save = appRepo.savePeriod(
            _edit(winter, (p) => p.copyWith(baseCurrency: 'CZK')),
          );
          paused.release.complete();
          final result = await reload;
          await save;

          // The reload shows the edit made while it read.
          expect(result.periods.single.baseCurrency, 'CZK');

          expect(await paused.listFiles(), ['2026-03-december.yaml']);
          expect(appRepo.filenameForPeriod('first'), '2026-03-december.yaml');
        },
      );

      test('a new period saved during a reload keeps one file when renamed',
          () async {
        final paused = _PausingWorkspace();
        final appRepo = PeriodRepository(workspace: paused);
        await appRepo.savePeriod(_period(id: 'old', name: 'Old'));

        paused.pauseOn = '2026-03-old.yaml';
        final reload = appRepo.loadAll();
        await paused.reached.future;
        final december = _period(id: 'new', name: 'December');
        final save = appRepo.savePeriod(december);
        paused.release.complete();
        await reload;
        await save;
        await appRepo.savePeriod(
          _edit(december, (p) => p.copyWith(name: 'Winter')),
        );

        expect(await loadedIds(paused), ['new', 'old']);
      });

      test('re-saving a renamed period from an unloaded repository keeps one '
          'file', () async {
        final first = _period(id: 'first', name: 'December');
        await repo.savePeriod(first);

        final unloaded = PeriodRepository(workspace: ws);
        await unloaded.savePeriod(
          _edit(first, (p) => p.copyWith(name: 'Winter')),
        );

        expect(await ws.listFiles(), ['2026-03-december.yaml']);
      });

      test('a file another period\'s data replaced, as a sync pull can',
          () async {
        await repo.savePeriod(_period(id: 'first', name: 'December'));
        final elsewhere = MemoryWorkspace();
        await PeriodRepository(
          workspace: elsewhere,
        ).savePeriod(_period(id: 'second', name: 'December'));
        await ws.writeString(
          '2026-03-december.yaml',
          await elsewhere.readString('2026-03-december.yaml'),
        );

        await repo.savePeriod(
          _period(id: 'first', name: 'December').copyWith(baseCurrency: 'CZK'),
        );

        expect(await loadedIds(), ['first', 'second']);
        expect(repo.filenameForPeriod('first'), '2026-03-december-2.yaml');
      });

      test('a known period whose file went missing gets its name back',
          () async {
        await repo.savePeriod(_period(id: 'first', name: 'December'));
        ws.files.clear();
        await repo.savePeriod(_period(id: 'second', name: 'December'));
        await repo.savePeriod(_period(id: 'first', name: 'December'));

        expect(repo.filenameForPeriod('first'), '2026-03-december.yaml');
        expect(await loadedIds(), ['first', 'second']);
      });

      test('a period whose own file failed to load leaves it for repair',
          () async {
        // Still names the period, but no longer loads as one.
        const broken = 'id: first\nname: December\n';
        await ws.writeString('2026-03-december.yaml', broken);
        await repo.loadAll();

        await repo.savePeriod(_period(id: 'first', name: 'December'));

        expect(await ws.readString('2026-03-december.yaml'), broken);
        expect(repo.filenameForPeriod('first'), '2026-03-december-2.yaml');
      });

      test('a period in two files is saved to the copy the vault loads',
          () async {
        // Two files with one id, as the old overwrite bug could leave.
        await repo.savePeriod(_period(id: 'first', name: 'December'));
        await ws.writeString(
          '2026-03-december_copy.yaml',
          await ws.readString('2026-03-december.yaml'),
        );
        final loaded = PeriodRepository(workspace: ws);
        await loaded.loadAll();

        final unloaded = PeriodRepository(workspace: ws);
        await unloaded.savePeriod(_period(id: 'first', name: 'December'));

        expect(
          unloaded.filenameForPeriod('first'),
          loaded.filenameForPeriod('first'),
        );
      });

      test('a numbered name stays with its period on later saves', () async {
        await repo.savePeriod(_period(id: 'first', name: 'December'));
        final second = _period(id: 'second', name: 'December');
        await repo.savePeriod(second);
        await repo.savePeriod(
          _edit(second, (p) => p.copyWith(baseCurrency: 'CZK')),
        );

        expect(await ws.listFiles(), [
          '2026-03-december-2.yaml',
          '2026-03-december.yaml',
        ]);
      });
    });

    test('a failed write leaves the files alone, and later saves still run',
        () async {
      final failing = _FailingWritesWorkspace();
      failing.files['legacy-uuid.yaml'] = 'fake content';
      final failingRepo = PeriodRepository(workspace: failing);
      final period = _period(id: 'legacy-uuid', name: 'March 2026 update');

      await expectLater(failingRepo.savePeriod(period), throwsStateError);
      expect(await failing.listFiles(), ['legacy-uuid.yaml']);

      failing.failWrites = false;
      await failingRepo.savePeriod(period);
      // A legacy name that does not read as the period is not its file, and
      // FlatPlan deletes no file.
      expect(await failing.listFiles(), [
        '2026-03-march_2026_update.yaml',
        'legacy-uuid.yaml',
      ]);
    });

    test('a legacy period file stays the period\'s file', () async {
      final elsewhere = MemoryWorkspace();
      await PeriodRepository(
        workspace: elsewhere,
      ).savePeriod(_period(id: 'legacy-uuid', name: 'March 2026'));
      await ws.writeString(
        'legacy-uuid.yaml',
        await elsewhere.readString('2026-03-march_2026.yaml'),
      );

      final loaded = (await repo.loadAllPeriods()).single;
      await repo.savePeriod(
        _edit(loaded, (p) => p.copyWith(baseCurrency: 'CZK')),
      );

      expect(await ws.listFiles(), ['legacy-uuid.yaml']);
      expect(repo.filenameForPeriod('legacy-uuid'), 'legacy-uuid.yaml');
    });

    test('keeps a legacy-named file that does not read as the period',
        () async {
      await ws.writeString('legacy-uuid.yaml', 'fake content');

      await repo.savePeriod(
        _period(id: 'legacy-uuid', name: 'March 2026 update'),
      );

      expect(await ws.listFiles(), [
        '2026-03-march_2026_update.yaml',
        'legacy-uuid.yaml',
      ]);
    });
  });
}
