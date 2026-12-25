import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/providers/vaults_provider.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_access_problem.dart';
import 'package:flatplan/src/storage/vault_notes.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/sync_problem.dart';
import 'package:flatplan/src/sync/sync_status.dart';
import 'package:flatplan/src/views/dashboard_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'helpers/localized_app.dart';
import 'support/fake_vaults.dart';

void main() {
  final vault = Vault(
    id: 'v',
    name: 'Home',
    location: const VaultLocation.local(path: '/gone'),
    createdAt: DateTime.utc(2026, 1, 1),
  );

  testWidgets('an unavailable vault shows its error and a settings button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultsProvider.overrideWith(
            () => FakeVaults(
              VaultRegistry(lastSelectedVaultId: 'v', vaults: [vault]),
            ),
          ),
          openVaultProvider.overrideWith(
            (ref) async => OpenVault(
              vault: vault,
              accessError: const VaultFolderMissing('/gone'),
            ),
          ),
          periodRepositoryProvider.overrideWith(
            (ref) => throw const VaultUnavailable(VaultFolderMissing('/gone')),
          ),
        ],
        child: localizedApp(const DashboardView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Vault unavailable'), findsOneWidget);
    expect(
      find.text(
        'The folder "/gone" could not be found. '
        'Choose it again in the vault settings.',
      ),
      findsOneWidget,
    );
    expect(find.text('Open vault settings'), findsOneWidget);
  });

  testWidgets('an unavailable vault names the edits it still keeps', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final notes = VaultNotes(MemoryWorkspace());
    await notes.keepEdit(
      VaultNotes.newKey(),
      UnsavedEdit(
        period: Period(
          id: 'p1',
          name: 'December',
          startDate: DateTime(2026, 12, 1),
          baseCurrency: 'EUR',
          lastModified: DateTime(2026, 12, 24),
        ),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultsProvider.overrideWith(
            () => FakeVaults(
              VaultRegistry(lastSelectedVaultId: 'v', vaults: [vault]),
            ),
          ),
          openVaultProvider.overrideWith(
            (ref) async => OpenVault(
              vault: vault,
              accessError: const VaultFolderMissing('/gone'),
              notes: notes,
            ),
          ),
          periodRepositoryProvider.overrideWith(
            (ref) => throw const VaultUnavailable(VaultFolderMissing('/gone')),
          ),
        ],
        child: localizedApp(const DashboardView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Vault unavailable'), findsOneWidget);
    expect(
      find.text(
        'Changes to "December" are not saved yet: the vault cannot be '
        'opened. FlatPlan keeps these changes and saves them when it can.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a broken registry shows a dismissible banner', (tester) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final fake = FakeVaults(
      VaultRegistry(
        lastSelectedVaultId: 'v',
        vaults: [vault],
        brokenRegistryFile: '/support/vaults.json.broken',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultsProvider.overrideWith(() => fake),
          openVaultProvider.overrideWith(
            (ref) async =>
                OpenVault(vault: vault, workspace: MemoryWorkspace()),
          ),
          periodRepositoryProvider.overrideWith(
            (ref) => PeriodRepository(workspace: MemoryWorkspace()),
          ),
        ],
        child: localizedApp(const DashboardView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Your vault list could not be read. It was moved to '
        '/support/vaults.json.broken and a fresh list was created. '
        'Your period files are untouched.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Dismiss'));
    await tester.pumpAndSettle();

    expect(find.textContaining('vaults.json.broken'), findsNothing);
  });

  testWidgets(
    'a sync failure that needs attention shows a bar leading to the vault settings',
    (tester) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final remote = Vault(
        id: 'g',
        name: 'Budget',
        location: const VaultLocation.remote(kind: 'gitlab'),
        createdAt: DateTime.utc(2026, 1, 1),
      );
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const DashboardView()),
          GoRoute(
            path: '/settings/vaults/:id/edit',
            builder: (_, state) => Text('EDIT ${state.pathParameters['id']}'),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            vaultsProvider.overrideWith(
              () => FakeVaults(
                VaultRegistry(lastSelectedVaultId: 'g', vaults: [remote]),
              ),
            ),
            openVaultProvider.overrideWith(
              (ref) async =>
                  OpenVault(vault: remote, workspace: MemoryWorkspace()),
            ),
            periodRepositoryProvider.overrideWith(
              (ref) async => PeriodRepository(workspace: MemoryWorkspace()),
            ),
            currentSyncStatusProvider.overrideWith(
              () => _FixedStatus(
                const SyncStatus(
                  state: SyncState.error,
                  dirtyCount: 2,
                  lastProblem: RemoteAuthRejected(
                    provider: RemoteProvider.gitlab,
                    reason: 'Token is expired',
                  ),
                  needsAttention: true,
                ),
              ),
            ),
          ],
          child: localizedRouterApp(router),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'GitLab rejected the token: Token is expired. '
          'Replace it in the vault settings. '
          '2 changes are waiting to sync.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Open vault settings'));
      await tester.pumpAndSettle();

      expect(find.text('EDIT g'), findsOneWidget);
    },
  );

  testWidgets('an attention error without a reason falls back to a message', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final remote = Vault(
      id: 'g',
      name: 'Budget',
      location: const VaultLocation.remote(kind: 'gitlab'),
      createdAt: DateTime.utc(2026, 1, 1),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultsProvider.overrideWith(
            () => FakeVaults(
              VaultRegistry(lastSelectedVaultId: 'g', vaults: [remote]),
            ),
          ),
          openVaultProvider.overrideWith(
            (ref) async =>
                OpenVault(vault: remote, workspace: MemoryWorkspace()),
          ),
          periodRepositoryProvider.overrideWith(
            (ref) async => PeriodRepository(workspace: MemoryWorkspace()),
          ),
          currentSyncStatusProvider.overrideWith(
            () => _FixedStatus(
              const SyncStatus(
                state: SyncState.error,
                dirtyCount: 1,
                needsAttention: true,
              ),
            ),
          ),
        ],
        child: localizedApp(const DashboardView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Sync needs your attention. 1 change is waiting to sync.'),
      findsOneWidget,
    );
  });

  testWidgets('an ordinary sync error shows no attention bar', (tester) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final remote = Vault(
      id: 'g',
      name: 'Budget',
      location: const VaultLocation.remote(kind: 'gitlab'),
      createdAt: DateTime.utc(2026, 1, 1),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultsProvider.overrideWith(
            () => FakeVaults(
              VaultRegistry(lastSelectedVaultId: 'g', vaults: [remote]),
            ),
          ),
          openVaultProvider.overrideWith(
            (ref) async =>
                OpenVault(vault: remote, workspace: MemoryWorkspace()),
          ),
          periodRepositoryProvider.overrideWith(
            (ref) async => PeriodRepository(workspace: MemoryWorkspace()),
          ),
          currentSyncStatusProvider.overrideWith(
            () => _FixedStatus(
              const SyncStatus(
                state: SyncState.error,
                dirtyCount: 0,
                lastProblem: UnknownSyncProblem(detail: 'boom'),
              ),
            ),
          ),
        ],
        child: localizedApp(const DashboardView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Open vault settings'), findsNothing);
  });
}

class _FixedStatus extends CurrentSyncStatus {
  _FixedStatus(this.fixed);
  final SyncStatus? fixed;

  @override
  SyncStatus? build() => fixed;
}
