import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_access_problem.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/views/settings_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/localized_app.dart';

/// The English wording of the Settings page, which moved into `app_en.arb`:
/// each text must read exactly as it did when it was written in the view.
void main() {
  Vault vaultAt(VaultLocation location) => Vault(
    id: 'v',
    name: 'Home',
    location: location,
    createdAt: DateTime.utc(2026, 1, 1),
  );

  Future<void> pumpSettings(
    WidgetTester tester, {
    required Vault vault,
    List<Period> periods = const [],
    Object? openError,
    VaultAccessProblem? accessError,
  }) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'FlatPlan',
      packageName: 'app.flatplan',
      version: '1.2.3',
      buildNumber: '45',
      buildSignature: '',
    );

    final repo = PeriodRepository(workspace: MemoryWorkspace());
    for (final p in periods) {
      await repo.savePeriod(p);
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          openVaultProvider.overrideWith(
            (ref) async => openError != null
                ? throw openError
                : OpenVault(
                    vault: vault,
                    workspace: accessError == null ? MemoryWorkspace() : null,
                    accessError: accessError,
                  ),
          ),
          periodRepositoryProvider.overrideWith((ref) => repo),
        ],
        child: localizedApp(const SettingsView()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Period currentPeriod() {
    final start = DateTime.now().subtract(const Duration(days: 5));
    return Period(
      id: 'p1',
      name: 'This Month',
      startDate: DateTime(start.year, start.month, start.day),
      baseCurrency: 'EUR',
      lastModified: DateTime(2026, 1, 1),
      categories: const [],
    );
  }

  testWidgets('a tracked period reads as before, under every section', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      vault: vaultAt(const VaultLocation.local(path: '/home/me/vault')),
      periods: [currentPeriod()],
    );

    for (final text in [
      'Settings',
      'Vault',
      'Home',
      '/home/me/vault',
      'A vault is a folder of period files. Switch or manage '
          'vaults from the bottom of the sidebar.',
      'Manage vaults',
      'AI Insights Data',
      'Generate current period stats',
      'Writes a current_stats.md snapshot next to your period '
          'files on every change, ready to feed AI spending insights. '
          'Disabling removes the file.',
      'Active Tracking Instance',
      'Current Period: This Month',
      'Base Currency: EUR',
      'Total Categories: 0',
      'About',
      'FlatPlan is a local-first budgeting application.',
      'Version: 1.2.3+45',
      'Budget icons created by Freepik - Flaticon',
      'Open-source licenses',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('the value of a Base Currency row stands out from its label', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      vault: vaultAt(const VaultLocation.local(path: '/home/me/vault')),
      periods: [currentPeriod()],
    );

    final row = tester.widget<Text>(find.text('Base Currency: EUR'));
    final spans = (row.textSpan! as TextSpan).children!.cast<TextSpan>();
    expect(spans.map((s) => s.text), ['Base Currency: ', 'EUR']);
    expect(spans.last.style?.fontWeight, FontWeight.w500);
  });

  testWidgets('with no period it asks for a template', (tester) async {
    await pumpSettings(
      tester,
      vault: vaultAt(const VaultLocation.local(path: '/home/me/vault')),
    );

    expect(find.text('No active period found.'), findsOneWidget);
    expect(
      find.text(
        'You need to generate or load a period template to begin tracking.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Current Period:'), findsNothing);
  });

  testWidgets('a remote vault names its kind where a folder shows its path', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      vault: vaultAt(const VaultLocation.remote(kind: 'gitlab')),
    );

    // Fix 4: the kind's label ("GitLab"), not its id ("gitlab").
    expect(find.text('GitLab vault'), findsOneWidget);
    expect(find.text('gitlab vault'), findsNothing);
  });

  testWidgets('every remote kind is named by its label', (tester) async {
    await pumpSettings(
      tester,
      vault: vaultAt(const VaultLocation.remote(kind: 'gitea')),
    );
    expect(find.text('Gitea / Forgejo vault'), findsOneWidget);
  });

  testWidgets('a remote kind this build does not know is named as such', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      vault: vaultAt(const VaultLocation.remote(kind: 'teleport')),
      accessError: const VaultKindUnsupported('teleport'),
    );

    expect(find.text('Unsupported (teleport) vault'), findsOneWidget);
  });

  testWidgets('a vault that cannot be used says why, in the red box', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      vault: vaultAt(const VaultLocation.local(path: '/home/me/vault')),
      accessError: const VaultFolderMissing('/home/me/vault'),
    );

    expect(
      find.text(
        'The folder "/home/me/vault" could not be found. '
        'Choose it again in the vault settings.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a vault that cannot be opened shows the error', (tester) async {
    await pumpSettings(
      tester,
      vault: vaultAt(const VaultLocation.local(path: '/home/me/vault')),
      openError: StateError('boom'),
    );

    expect(find.text('Error opening vault: Bad state: boom'), findsOneWidget);
  });

  testWidgets('About opens the open-source licenses', (tester) async {
    await pumpSettings(
      tester,
      vault: vaultAt(const VaultLocation.local(path: '/home/me/vault')),
      periods: [currentPeriod()],
    );

    await tester.ensureVisible(find.text('Open-source licenses'));
    await tester.tap(find.text('Open-source licenses'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(LicensePage), findsOneWidget);
  });
}
