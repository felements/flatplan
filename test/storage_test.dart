import 'dart:async';
import 'dart:io';

import 'package:flatplan/src/models/models.dart';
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
        await reopened.savePeriod(period.copyWith(baseCurrency: 'CZK'));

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

    group('loadAll names the field that cannot be read', () {
      /// The problem of a period file whose lines are [changes] over a valid
      /// period; a null value leaves the line out.
      Future<PeriodLoadProblem> problemWith(Map<String, String?> changes) async {
        final lines = {
          'id': 'x',
          'name': 'y',
          'start_date': '"2026-03-01"',
          'base_currency': 'EUR',
          'last_modified': '"2026-03-01"',
          ...changes,
        };
        await ws.writeString('bad_field.yaml', [
          for (final MapEntry(:key, :value) in lines.entries)
            if (value != null) '$key: $value\n',
        ].join());

        final result = await repo.loadAll();

        expect(result.periods, isEmpty);
        expect(result.failures.single.fileName, 'bad_field.yaml');
        return result.failures.single.problem;
      }

      test('when it is missing', () async {
        expect(
          await problemWith({'name': null}),
          const PeriodFieldMissing('name'),
        );
      });

      test('when it is empty', () async {
        expect(
          await problemWith({'name': ''}),
          const PeriodFieldMissing('name'),
        );
      });

      test('when it does not parse, with the reason', () async {
        expect(
          await problemWith({'start_date': 'not-a-date'}),
          isA<PeriodFieldInvalid>()
              .having((p) => p.field, 'field', 'start_date')
              .having((p) => p.detail, 'detail', contains('Invalid date')),
        );
      });

      test('when it is of another type', () async {
        expect(
          await problemWith({'name': '2026'}),
          isA<PeriodFieldInvalid>()
              .having((p) => p.field, 'field', 'name')
              .having((p) => p.detail, 'detail', isNotEmpty),
        );
      });

      test('inside a category', () async {
        expect(
          await problemWith({'categories': '[{id: c}]'}),
          const PeriodFieldMissing('name'),
        );
        expect(
          await problemWith({'categories': '[{id: c, name: n, limit: much}]'}),
          isA<PeriodFieldInvalid>().having((p) => p.field, 'field', 'limit'),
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

    test('loadAll skips conflict side files so ids stay unique', () async {
      await repo.savePeriod(_period(id: 'dup-uuid', name: 'March 2026'));
      final content = await ws.readString('2026-03-march_2026.yaml');
      await ws.writeString(
        '2026-03-march_2026.conflict-2026-09-16-1432.yaml',
        content,
      );

      final result = await PeriodRepository(workspace: ws).loadAll();

      expect(result.periods.map((p) => p.id), ['dup-uuid']);
      expect(result.failures, isEmpty);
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
        await repo.savePeriod(_period(id: 'first', name: 'December'));

        final unloaded = PeriodRepository(workspace: ws);
        await unloaded.savePeriod(
          _period(id: 'first', name: 'December').copyWith(baseCurrency: 'CZK'),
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
          await appRepo.savePeriod(_period(id: 'first', name: 'December'));
          // Renamed: its file name no longer follows from its name.
          await appRepo.savePeriod(_period(id: 'first', name: 'Winter'));

          paused.pauseOn = '2026-03-december.yaml';
          final reload = appRepo.loadAll();
          await paused.reached.future;
          await appRepo.savePeriod(
            _period(id: 'first', name: 'Winter').copyWith(baseCurrency: 'CZK'),
          );
          paused.release.complete();
          await reload;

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
        await appRepo.savePeriod(_period(id: 'new', name: 'December'));
        paused.release.complete();
        await reload;
        await appRepo.savePeriod(_period(id: 'new', name: 'Winter'));

        expect(await loadedIds(paused), ['new', 'old']);
      });

      test('re-saving a renamed period from an unloaded repository keeps one '
          'file', () async {
        await repo.savePeriod(_period(id: 'first', name: 'December'));

        final unloaded = PeriodRepository(workspace: ws);
        await unloaded.savePeriod(_period(id: 'first', name: 'Winter'));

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
        await repo.savePeriod(_period(id: 'second', name: 'December'));
        await repo.savePeriod(
          _period(id: 'second', name: 'December').copyWith(baseCurrency: 'CZK'),
        );

        expect(await ws.listFiles(), [
          '2026-03-december-2.yaml',
          '2026-03-december.yaml',
        ]);
      });
    });

    test('a failed write keeps the legacy file, and later saves still run',
        () async {
      final failing = _FailingWritesWorkspace();
      failing.files['legacy-uuid.yaml'] = 'fake content';
      final failingRepo = PeriodRepository(workspace: failing);
      final period = _period(id: 'legacy-uuid', name: 'March 2026 update');

      await expectLater(failingRepo.savePeriod(period), throwsStateError);
      expect(await failing.listFiles(), ['legacy-uuid.yaml']);

      failing.failWrites = false;
      await failingRepo.savePeriod(period);
      expect(await failing.listFiles(), ['2026-03-march_2026_update.yaml']);
    });

    test('an unloaded repository moves a legacy period file to the new name',
        () async {
      final elsewhere = MemoryWorkspace();
      await PeriodRepository(
        workspace: elsewhere,
      ).savePeriod(_period(id: 'legacy-uuid', name: 'March 2026'));
      await ws.writeString(
        'legacy-uuid.yaml',
        await elsewhere.readString('2026-03-march_2026.yaml'),
      );

      await repo.savePeriod(_period(id: 'legacy-uuid', name: 'March 2026'));

      expect(await ws.listFiles(), ['2026-03-march_2026.yaml']);
    });

    test('deletes legacy file when saving with new filename', () async {
      await ws.writeString('legacy-uuid.yaml', 'fake content');

      await repo.savePeriod(
        _period(id: 'legacy-uuid', name: 'March 2026 update'),
      );

      expect(await ws.listFiles(), ['2026-03-march_2026_update.yaml']);
    });
  });
}
