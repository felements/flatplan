import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:flatplan/src/components/sync_lifecycle_bridge.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/all_periods_provider.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/storage/period_yaml.dart';
import 'package:flatplan/src/storage/vault_access_problem.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flatplan/src/sync/sync_journal.dart';
import 'package:flatplan/src/sync/sync_scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'sync/in_memory_remote_store.dart';

final _local = Vault(
  id: 'l',
  name: 'Local',
  location: const VaultLocation.local(path: '/budget'),
  createdAt: DateTime.utc(2026, 1, 1),
);

Period _december({String currency = 'EUR'}) => Period(
  id: 'p1',
  name: 'December',
  startDate: DateTime(2026, 12, 1),
  baseCurrency: currency,
  lastModified: DateTime(2026, 12, 1),
);

/// The bridge over a local vault held in [files]; returns the container.
Future<ProviderContainer> _pumpLocal(
  WidgetTester tester,
  MemoryWorkspace workspace,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        openVaultProvider.overrideWith(
          (ref) async => OpenVault(vault: _local, workspace: workspace),
        ),
      ],
      child: const MaterialApp(home: SyncLifecycleBridge(child: SizedBox())),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(SizedBox)));
}

void main() {
  testWidgets('pausing the app pushes pending changes', (tester) async {
    final files = <String, String>{};
    final journal = SyncJournal();
    final remote = InMemoryRemoteStore();
    final scheduler = SyncScheduler(
      engine: SyncEngine(
        mirror: MemoryWorkspace(files: files),
        remote: remote,
        journal: journal,
        policy: periodConflictPolicy,
      ),
      onStatus: (_) {},
      idleDelay: const Duration(hours: 1),
    );
    journal.onDirty = scheduler.noteChange;
    final workspace = MemoryWorkspace(files: files, changeListener: journal);
    final vault = Vault(
      id: 'r',
      name: 'Remote',
      location: const VaultLocation.remote(kind: 'memory'),
      createdAt: DateTime.utc(2026, 1, 1),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          openVaultProvider.overrideWith(
            (ref) async => OpenVault(
              vault: vault,
              workspace: workspace,
              scheduler: scheduler,
            ),
          ),
        ],
        child: const MaterialApp(home: SyncLifecycleBridge(child: SizedBox())),
      ),
    );
    await tester.pumpAndSettle();
    await workspace.writeString('a.yaml', 'a');
    expect(remote.files, isEmpty);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pumpAndSettle();

    expect(remote.files.keys, ['a.yaml']);
    scheduler.dispose();
  });

  testWidgets('pausing saves a waiting edit before the push', (tester) async {
    final files = <String, String>{};
    final journal = SyncJournal();
    final remote = InMemoryRemoteStore();
    final scheduler = SyncScheduler(
      engine: SyncEngine(
        mirror: MemoryWorkspace(files: files),
        remote: remote,
        journal: journal,
        policy: periodConflictPolicy,
      ),
      onStatus: (_) {},
      idleDelay: const Duration(hours: 1),
    );
    journal.onDirty = scheduler.noteChange;
    final workspace = MemoryWorkspace(files: files, changeListener: journal);
    final vault = Vault(
      id: 'r',
      name: 'Remote',
      location: const VaultLocation.remote(kind: 'memory'),
      createdAt: DateTime.utc(2026, 1, 1),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          openVaultProvider.overrideWith(
            (ref) async => OpenVault(
              vault: vault,
              workspace: workspace,
              scheduler: scheduler,
            ),
          ),
        ],
        child: const MaterialApp(home: SyncLifecycleBridge(child: SizedBox())),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SizedBox)),
    );
    final repo = await container.read(periodRepositoryProvider.future);
    unawaited(repo.saveLater(_december(), delay: const Duration(hours: 1)));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pumpAndSettle();

    expect(remote.files.keys, ['2026-12-december.yaml']);
    scheduler.dispose();
  });

  testWidgets('losing focus saves a waiting edit at once', (tester) async {
    final workspace = MemoryWorkspace();
    final container = await _pumpLocal(tester, workspace);
    final repo = await container.read(periodRepositoryProvider.future);
    unawaited(repo.saveLater(_december(), delay: const Duration(hours: 1)));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();

    expect(workspace.files.keys, ['2026-12-december.yaml']);
  });

  testWidgets('quitting saves a waiting edit first', (tester) async {
    final workspace = MemoryWorkspace();
    final container = await _pumpLocal(tester, workspace);
    final repo = await container.read(periodRepositoryProvider.future);
    unawaited(repo.saveLater(_december(), delay: const Duration(hours: 1)));

    final response = await tester.binding.handleRequestAppExit();

    expect(response, AppExitResponse.exit);
    expect(workspace.files.keys, ['2026-12-december.yaml']);
  });

  testWidgets('regaining focus reads files changed outside the app', (
    tester,
  ) async {
    final workspace = MemoryWorkspace(
      files: {'2026-12-december.yaml': encodePeriodYaml(_december().toJson())},
    );
    final container = await _pumpLocal(tester, workspace);
    container.listen(allPeriodsProvider, (_, _) {});
    await tester.runAsync(() => container.read(allPeriodsProvider.future));
    await tester.pumpAndSettle();

    // Changed by a sync client, with no hint from the folder.
    workspace.files['2026-12-december.yaml'] = encodePeriodYaml(
      _december(currency: 'CZK').toJson(),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    final periods = await tester.runAsync(
      () => container.read(allPeriodsProvider.future),
    );
    expect(periods!.single.baseCurrency, 'CZK');
  });

  testWidgets('regaining focus opens a missing folder again', (tester) async {
    var opens = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          openVaultProvider.overrideWith((ref) async {
            opens++;
            return OpenVault(
              vault: _local,
              accessError: const VaultFolderMissing('/budget'),
            );
          }),
        ],
        child: const MaterialApp(home: SyncLifecycleBridge(child: SizedBox())),
      ),
    );
    await tester.pumpAndSettle();
    expect(opens, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(opens, 2);
  });
}
