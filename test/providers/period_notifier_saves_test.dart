import 'dart:async';
import 'dart:io' show FileSystemException;

import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/all_periods_provider.dart';
import 'package:flatplan/src/providers/current_period_provider.dart';
import 'package:flatplan/src/providers/period_notifier_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/storage/period_lineage.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/period_yaml.dart';
import 'package:flatplan/src/storage/vault_notes.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

const _flat = PlannedExpense(
  id: 'flat',
  description: 'Flat',
  amount: 600,
  dueDate: DueDate.dayOfMonth(day: 5),
);

Period _period({double limit = 500, String description = 'Flat'}) => Period(
  id: 'p1',
  name: 'December',
  startDate: DateTime(2026, 12, 1),
  baseCurrency: 'EUR',
  lastModified: DateTime(2026, 12, 1),
  categories: [
    Category(
      id: 'rent',
      name: 'Rent',
      type: CategoryType.mandatoryExpense,
      limit: limit,
      plannedExpenses: [_flat.copyWith(description: description)],
    ),
  ],
);

/// Long enough for the 500 ms debounce and the disk round-trip.
const _afterDebounce = Duration(milliseconds: 800);

/// A vault whose listing waits for [gate] while it is set, as a slow share
/// does.
class _SlowWorkspace extends MemoryWorkspace {
  Completer<void>? gate;

  @override
  Future<List<String>> listFiles() async {
    await gate?.future;
    return super.listFiles();
  }
}

/// A vault that refuses writes while [failWrites] is set, as a read-only
/// folder does.
class _RefusingWorkspace extends MemoryWorkspace {
  bool failWrites = false;

  @override
  Future<void> writeString(String name, String content) => failWrites
      ? Future.error(const FileSystemException('Permission denied'))
      : super.writeString(name, content);

  @override
  Future<bool> writeStringIf(
    String name,
    String content, {
    required String? expected,
  }) => failWrites
      ? Future.error(const FileSystemException('Permission denied'))
      : super.writeStringIf(name, content, expected: expected);
}

void main() {
  late _RefusingWorkspace workspace;
  late PeriodRepository repo;
  late ProviderContainer container;

  /// The repository the vault switcher opened, when not [repo].
  /// (`updateOverrides` does not rebuild a provider overridden with
  /// `overrideWith`, so a switch sets this and invalidates.)
  PeriodRepository? openRepository;
  void switchTo(PeriodRepository repository) {
    openRepository = repository;
    container.invalidate(periodRepositoryProvider);
  }

  setUp(() async {
    openRepository = null;
    workspace = _RefusingWorkspace();
    repo = PeriodRepository(
      workspace: workspace,
      retryDelay: (_) => const Duration(milliseconds: 100),
    );
    await repo.savePeriod(_period());
    container = ProviderContainer(
      overrides: [
        periodRepositoryProvider.overrideWith((ref) => openRepository ?? repo),
      ],
    );
    container.listen(periodProvider('p1'), (_, _) {});
    await container.read(periodProvider('p1').future);
  });

  tearDown(() => container.dispose());

  PeriodNotifier notifier() => container.read(periodProvider('p1').notifier);
  Period onScreen() => container.read(periodProvider('p1')).value!;
  Future<Period> onDisk() async =>
      (await PeriodRepository(workspace: workspace).loadAllPeriods()).single;

  /// Another device changes the file; the app reads it again.
  Future<void> changeElsewhere(Period period) async {
    await workspace.writeString(
      repo.filenameForPeriod('p1')!,
      encodePeriodYaml(period.toJson()),
    );
    container.invalidate(periodProvider('p1'));
    await container.read(periodProvider('p1').future);
  }

  group('a dialog edit', () {
    test('sets only the fields the dialog changed', () async {
      final opened = onScreen().categories.single;
      // While the dialog is open the limit changes on another device.
      await changeElsewhere(_period(limit: 800));

      final applied = notifier().updateCategory(
        opened,
        opened.copyWith(name: 'Housing'),
      );

      expect(applied, isTrue);
      final rent = onScreen().categories.single;
      expect(rent.name, 'Housing');
      expect(rent.limit, 800);
      expect(rent.plannedExpenses.single.id, 'flat');
    });

    test('of a payment keeps its check-off and the other fields', () async {
      final opened = onScreen().categories.single.plannedExpenses.single;
      notifier().completePlannedExpense('rent', 'flat', amount: 600);

      final applied = notifier().updatePlannedExpense(
        'rent',
        opened,
        opened.copyWith(amount: 650),
      );

      expect(applied, isTrue);
      final flat = onScreen().categories.single.plannedExpenses.single;
      expect(flat.amount, 650);
      expect(flat.isCompleted, isTrue);
      expect(flat.description, 'Flat');
    });

    test('of a payment edited elsewhere keeps that edit', () async {
      final opened = onScreen().categories.single.plannedExpenses.single;
      await changeElsewhere(_period(description: 'Flat, with heating'));

      notifier().updatePlannedExpense(
        'rent',
        opened,
        opened.copyWith(amount: 650),
      );

      final flat = onScreen().categories.single.plannedExpenses.single;
      expect(flat.description, 'Flat, with heating');
      expect(flat.amount, 650);
    });

    test('of something removed elsewhere changes nothing', () async {
      final before = onScreen();
      final opened = before.categories.single;

      expect(
        notifier().updateCategory(
          opened.copyWith(id: 'gone'),
          opened.copyWith(id: 'gone', name: 'Housing'),
        ),
        isFalse,
      );
      expect(
        notifier().updatePlannedExpense(
          'rent',
          _flat.copyWith(id: 'gone'),
          _flat.copyWith(id: 'gone', amount: 1),
        ),
        isFalse,
      );
      expect(identical(onScreen(), before), isTrue);
    });
  });

  group('an edit', () {
    test('replaces the file it was made from, with no side file', () async {
      notifier().addCategory(const Category(id: 'food', name: 'Food'));
      await Future<void>.delayed(_afterDebounce);

      expect(await workspace.listFiles(), [repo.filenameForPeriod('p1')]);
      expect((await onDisk()).categories.map((c) => c.id), ['rent', 'food']);
    });

    test('made on a period changed on disk keeps both versions', () async {
      // The file changes on disk without the app reading it again.
      final file = repo.filenameForPeriod('p1')!;
      await workspace.writeString(
        file,
        encodePeriodYaml(
          _period(limit: 900).copyWith(lastModified: DateTime(2027)).toJson(),
        ),
      );

      notifier().addCategory(const Category(id: 'food', name: 'Food'));
      await Future<void>.delayed(_afterDebounce);

      final files = await workspace.listFiles();
      expect(files, hasLength(2));
      expect(files.where((f) => f.contains('.conflict-')), hasLength(1));
      // The newer version won the main file; the screen shows it.
      expect((await onDisk()).categories.single.limit, 900);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(onScreen().categories.single.limit, 900);
    });

    test('waiting on the debounce survives a reload', () async {
      notifier().addCategory(const Category(id: 'food', name: 'Food'));
      container.invalidate(periodProvider('p1'));
      final reloaded = await container.read(periodProvider('p1').future);

      expect(reloaded!.categories.map((c) => c.id), ['rent', 'food']);
      await Future<void>.delayed(_afterDebounce);
      expect((await onDisk()).categories.map((c) => c.id), ['rent', 'food']);
    });

    test('made while a reload reads the disk stays on screen and is saved '
        'without a conflict', () async {
      final slow = _SlowWorkspace();
      final slowRepo = PeriodRepository(workspace: slow);
      await slowRepo.savePeriod(_period());
      switchTo(slowRepo);
      await container.read(periodProvider('p1').future);

      // An outside change starts a reload; the share is slow to list.
      slow.gate = Completer<void>();
      container.invalidate(periodProvider('p1'));
      await pumpEventQueue();
      notifier().addCategory(const Category(id: 'food', name: 'Food'));
      slow.gate!.complete();
      slow.gate = null;
      final reloaded = await container.read(periodProvider('p1').future);

      expect(reloaded!.categories.map((c) => c.id), ['rent', 'food']);
      await Future<void>.delayed(_afterDebounce);
      final files = await slow.listFiles();
      expect(files.where((f) => f.contains('.conflict-')), isEmpty);
      final saved = await PeriodRepository(workspace: slow).loadAllPeriods();
      expect(saved.single.categories.map((c) => c.id), ['rent', 'food']);
    });

    test('lists and the current period follow the save', () async {
      container.listen(allPeriodsProvider, (_, _) {});
      container.listen(currentPeriodProvider, (_, _) {});
      await container.read(allPeriodsProvider.future);
      await container.read(currentPeriodProvider.future);

      notifier().addCategory(const Category(id: 'food', name: 'Food'));
      await Future<void>.delayed(_afterDebounce);

      final all = await container.read(allPeriodsProvider.future);
      expect(all.single.categories, hasLength(2));
      final current = await container.read(currentPeriodProvider.future);
      expect(current!.categories, hasLength(2));
    });

    test('not saved yet shows on every screen, and the next edit made on '
        'another screen keeps it', () async {
      container.listen(allPeriodsProvider, (_, _) {});
      container.listen(currentPeriodProvider, (_, _) {});
      await container.read(currentPeriodProvider.future);
      workspace.failWrites = true;

      notifier().addCategory(const Category(id: 'food', name: 'Food'));
      await Future<void>.delayed(_afterDebounce);

      // The dashboard and the list show the edit, not the file's version.
      final current = await container.read(currentPeriodProvider.future);
      expect(current!.categories.map((c) => c.id), ['rent', 'food']);
      final all = await container.read(allPeriodsProvider.future);
      expect(all.single.categories.map((c) => c.id), ['rent', 'food']);

      // An edit made from the dashboard's period builds on the waiting one.
      final next = current.copyWith(
        categories: [
          ...current.categories,
          const Category(id: 'fun', name: 'Fun'),
        ],
      );
      markEdited(current, next);
      unawaited(repo.saveLater(next));
      workspace.failWrites = false;
      await Future<void>.delayed(_afterDebounce);

      expect(await workspace.listFiles(), [repo.filenameForPeriod('p1')]);
      expect((await onDisk()).categories.map((c) => c.id), [
        'rent',
        'food',
        'fun',
      ]);
    });

    test('goes to the vault on screen after a slow vault finished loading '
        'too late', () async {
      // Vault B holds a period of the same id and loads slowly.
      final slow = _SlowWorkspace();
      final b = PeriodRepository(workspace: slow);
      await b.savePeriod(_period(description: 'B'));
      slow.gate = Completer<void>();

      // Switch to B: its load hangs.
      switchTo(b);
      container.read(periodProvider('p1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // Back to A, opened anew; it loads at once.
      final a = PeriodRepository(workspace: workspace);
      switchTo(a);
      await container.read(periodProvider('p1').future);
      expect(
        identical(await container.read(periodRepositoryProvider.future), a),
        isTrue,
      );

      // B's load finishes now, long after the switch back.
      slow.gate!.complete();
      slow.gate = null;
      await Future<void>.delayed(const Duration(milliseconds: 20));

      notifier().addCategory(const Category(id: 'food', name: 'Food'));
      await Future<void>.delayed(_afterDebounce);

      expect((await onDisk()).categories.map((c) => c.id), ['rent', 'food']);
      final inB = (await PeriodRepository(workspace: slow).loadAllPeriods());
      expect(inB.single.categories.map((c) => c.id), ['rent']);
    });

    test(
      'taken over from an earlier repository shows on the open screen',
      () async {
        final notes = VaultNotes(MemoryWorkspace());
        final earlier = PeriodRepository(workspace: workspace, notes: notes);
        final fromEarlier = (await earlier.loadAllPeriods()).single;
        await earlier.dispose();
        final live = PeriodRepository(workspace: workspace, notes: notes);
        switchTo(live);
        await container.read(periodProvider('p1').future);

        // A dialog still holding the earlier repository saves into it.
        await earlier.saveLater(
          markEdited(
            fromEarlier,
            fromEarlier.copyWith(
              categories: [
                ...fromEarlier.categories,
                const Category(id: 'late', name: 'Late'),
              ],
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await container.read(periodProvider('p1').future);

        expect(onScreen().categories.map((c) => c.id), ['rent', 'late']);
        expect((await onDisk()).categories.map((c) => c.id), ['rent', 'late']);
      },
    );

    test('goes to the repository the period was loaded from', () async {
      final other = PeriodRepository(workspace: MemoryWorkspace());
      final saved = Completer<void>();
      repo.events.listen((e) {
        if (e is PeriodSaved && !saved.isCompleted) saved.complete();
      });

      notifier().addCategory(const Category(id: 'food', name: 'Food'));
      // The vault switches before the debounce runs out.
      switchTo(other);
      expect(
        identical(await container.read(periodRepositoryProvider.future), other),
        isTrue,
      );
      await saved.future.timeout(const Duration(seconds: 2));

      expect((await onDisk()).categories, hasLength(2));
      expect(await other.workspace.listFiles(), isEmpty);
    });
  });
}
