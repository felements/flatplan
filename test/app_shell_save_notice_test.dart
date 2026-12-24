import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/all_periods_provider.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/providers/vaults_provider.dart';
import 'package:flatplan/src/storage/period_lineage.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/period_yaml.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flatplan/src/views/app_shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/localized_app.dart';
import 'support/fake_vaults.dart';

void main() {
  final vault = Vault(
    id: 'v',
    name: 'Home',
    location: const VaultLocation.local(path: '/home'),
    createdAt: DateTime.utc(2026, 1, 1),
  );
  final period = Period(
    id: 'p1',
    name: 'December 2026',
    startDate: DateTime(2026, 12, 1),
    baseCurrency: 'EUR',
    lastModified: DateTime(2026, 12, 24, 9),
  );

  Future<void> pumpShell(
    WidgetTester tester,
    MemoryWorkspace workspace,
    PeriodRepository repo,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final router = GoRouter(
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => AppShell(navigationShell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const Placeholder()),
              ],
            ),
          ],
        ),
      ],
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
            (ref) async => OpenVault(vault: vault, workspace: workspace),
          ),
          periodRepositoryProvider.overrideWith((ref) => repo),
        ],
        child: localizedRouterApp(
          router,
          // The test font draws every glyph as a full square; the branding
          // title would overflow the sidebar.
          theme: ThemeData(
            textTheme: const TextTheme(titleLarge: TextStyle(fontSize: 14)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a save that met another version says where each one is', (
    tester,
  ) async {
    final workspace = MemoryWorkspace();
    final repo = PeriodRepository(
      workspace: workspace,
      policy: ConflictPolicy(
        timestampOf: periodLastModified,
        now: () => DateTime(2026, 12, 24, 14, 32),
      ),
    );
    await repo.savePeriod(period);
    await pumpShell(tester, workspace, repo);

    // The file changes on another device; then this one saves an edit made
    // from the version it had read.
    final loaded = (await repo.loadAllPeriods()).single;
    await workspace.writeString(
      '2026-12-december_2026.yaml',
      encodePeriodYaml(
        period
            .copyWith(
              baseCurrency: 'USD',
              lastModified: DateTime(2026, 12, 24, 13),
            )
            .toJson(),
      ),
    );
    await repo.savePeriod(
      markEdited(
        loaded,
        loaded.copyWith(
          baseCurrency: 'CZK',
          lastModified: DateTime(2026, 12, 24, 14),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    expect(
      find.text(
        '"December 2026" was also changed elsewhere. Your version is saved; '
        'the other one is kept in '
        '2026-12-december_2026.conflict-2026-12-24-1432.yaml.',
      ),
      findsOne,
    );
  });

  testWidgets('the period list stays while the periods are read again', (
    tester,
  ) async {
    final workspace = _SlowListWorkspace();
    final repo = PeriodRepository(workspace: workspace);
    await repo.savePeriod(period);
    await pumpShell(tester, workspace, repo);
    expect(find.text('Dec 26'), findsOne);

    // A change made outside the app: the periods are read again, slowly.
    workspace.slow = true;
    ProviderScope.containerOf(
      tester.element(find.byType(AppShell)),
    ).invalidate(periodLoadResultProvider);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Dec 26'), findsOne);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    workspace.slow = false;
    await tester.pump(const Duration(milliseconds: 300));
  });
}

/// Lists its files only after a moment while [slow] is set.
class _SlowListWorkspace extends MemoryWorkspace {
  bool slow = false;

  @override
  Future<List<String>> listFiles() async {
    if (slow) await Future<void>.delayed(const Duration(milliseconds: 200));
    return super.listFiles();
  }
}
