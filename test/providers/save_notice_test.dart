import 'dart:async';
import 'dart:io' show FileSystemException;

import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/providers/save_notice_provider.dart';
import 'package:flatplan/src/storage/period_lineage.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/period_save_problem.dart';
import 'package:flatplan/src/storage/period_yaml.dart';
import 'package:flatplan/src/storage/vault_access_problem.dart';
import 'package:flatplan/src/storage/vault_notes.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// A fresh value per use: a period value remembers which file it was
/// written to, and every in-memory workspace reads as the same place.
Period _december() => Period(
  id: 'p1',
  name: 'December',
  startDate: DateTime(2026, 12, 1),
  baseCurrency: 'EUR',
  lastModified: DateTime(2026, 12, 24, 9),
);

final _vault = Vault(
  id: 'v',
  name: 'Home',
  location: const VaultLocation.local(path: '/home'),
  createdAt: DateTime.utc(2026, 1, 1),
);

/// Refuses writes while [failWrites] is set, as a read-only folder does.
class _RefusingWorkspace extends MemoryWorkspace {
  bool failWrites = false;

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
  group('saveNoticeProvider', () {
    test('says what the last save of a closing repository met', () async {
      final ws = MemoryWorkspace();
      final closing = PeriodRepository(workspace: ws);
      await closing.savePeriod(_december());
      var open = closing;
      final container = ProviderContainer(
        overrides: [
          periodRepositoryProvider.overrideWith((ref) {
            final repo = open;
            ref.onDispose(() => unawaited(repo.dispose()));
            return repo;
          }),
        ],
      );
      addTearDown(container.dispose);
      final notices = <PeriodRepositoryEvent>[];
      container.listen(saveNoticeProvider, (_, next) {
        if (next case AsyncData(:final value)) notices.add(value);
      });
      await container.read(periodRepositoryProvider.future);

      // An edit waits on the debounce while another device changes the file.
      final loaded = (await closing.loadAllPeriods()).single;
      unawaited(
        closing.saveLater(
          markEdited(
            loaded,
            loaded.copyWith(
              name: 'Mine',
              lastModified: DateTime(2026, 12, 24, 12),
            ),
          ),
          delay: const Duration(hours: 1),
        ),
      );
      final file = closing.filenameForPeriod('p1')!;
      ws.files[file] = encodePeriodYaml(
        _december()
            .copyWith(
              baseCurrency: 'USD',
              lastModified: DateTime(2026, 12, 24, 10),
            )
            .toJson(),
      );

      // The vault switches before the debounce runs out.
      open = PeriodRepository(workspace: MemoryWorkspace());
      container.invalidate(periodRepositoryProvider);
      await container.read(periodRepositoryProvider.future);
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(
        notices.whereType<PeriodSaveConflict>().single.kind,
        ConflictKind.keptMine,
      );
    });
  });

  test('a failure two repositories report for one edit is said once, '
      'until the period saves', () async {
    final ws = _RefusingWorkspace();
    final first = PeriodRepository(
      workspace: ws,
      retryDelay: (_) => const Duration(hours: 1),
    );
    await first.savePeriod(_december());
    var open = first;
    final container = ProviderContainer(
      overrides: [periodRepositoryProvider.overrideWith((ref) => open)],
    );
    addTearDown(container.dispose);
    final notices = <PeriodRepositoryEvent>[];
    container.listen(saveNoticeProvider, (_, next) {
      if (next case AsyncData(:final value)) notices.add(value);
    });
    await container.read(periodRepositoryProvider.future);

    ws.failWrites = true;
    final loaded = (await first.loadAllPeriods()).single;
    final edit = markEdited(loaded, loaded.copyWith(name: 'Renamed'));
    await first.saveLater(edit, delay: Duration.zero);
    await pumpEventQueue();

    // The vault is opened again; the new repository fails the same way.
    final second = PeriodRepository(
      workspace: ws,
      retryDelay: (_) => const Duration(milliseconds: 50),
    );
    open = second;
    container.invalidate(periodRepositoryProvider);
    await container.read(periodRepositoryProvider.future);
    await second.saveLater(
      markEdited(loaded, loaded.copyWith(name: 'Renamed')),
      delay: Duration.zero,
    );
    await pumpEventQueue();
    expect(notices.whereType<PeriodSaveFailed>(), hasLength(1));

    // Once saved, a new failure is said again.
    ws.failWrites = false;
    await Future<void>.delayed(const Duration(milliseconds: 150));
    ws.failWrites = true;
    final saved = (await second.loadAllPeriods()).single;
    await second.saveLater(
      markEdited(saved, saved.copyWith(name: 'Later')),
      delay: Duration.zero,
    );
    await pumpEventQueue();
    expect(notices.whereType<PeriodSaveFailed>(), hasLength(2));
    ws.failWrites = false;
  });

  group('unsavedEditsProvider', () {
    test('lists an edit whose save failed until it is saved', () async {
      final ws = _RefusingWorkspace();
      final repo = PeriodRepository(
        workspace: ws,
        retryDelay: (_) => const Duration(milliseconds: 50),
      );
      await repo.savePeriod(_december());
      final container = ProviderContainer(
        overrides: [periodRepositoryProvider.overrideWith((ref) => repo)],
      );
      addTearDown(container.dispose);
      container.listen(unsavedEditsProvider, (_, _) {});
      expect(await container.read(unsavedEditsProvider.future), isEmpty);

      ws.failWrites = true;
      final loaded = (await repo.loadAllPeriods()).single;
      await repo.saveLater(
        markEdited(loaded, loaded.copyWith(name: 'Renamed')),
        delay: Duration.zero,
      );
      await pumpEventQueue();

      final unsaved = await container.read(unsavedEditsProvider.future);
      expect(unsaved.single.periodName, 'Renamed');
      expect(unsaved.single.problem, isA<PeriodSaveFailedWith>());

      ws.failWrites = false;
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(await container.read(unsavedEditsProvider.future), isEmpty);
    });

    test('lists the kept edits of a vault that cannot be opened', () async {
      final notes = VaultNotes(MemoryWorkspace());
      await notes.keepEdit(
        VaultNotes.newKey(),
        UnsavedEdit(period: _december().copyWith(name: 'Kept')),
      );
      final container = ProviderContainer(
        overrides: [
          openVaultProvider.overrideWith(
            (ref) async => OpenVault(
              vault: _vault,
              accessError: const VaultFolderMissing('/home'),
              notes: notes,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(unsavedEditsProvider, (_, _) {});

      final unsaved = await container.read(unsavedEditsProvider.future);

      expect(unsaved.single.periodName, 'Kept');
      expect(unsaved.single.problem, const PeriodSaveVaultUnavailable());
    });
  });
}
