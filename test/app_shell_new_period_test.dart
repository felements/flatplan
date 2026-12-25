import 'dart:io' show FileSystemException;

import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/current_period_provider.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/providers/vaults_provider.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_access_problem.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/views/app_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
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

  /// A period that spans today, so it becomes the current period.
  Period activePeriod() {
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

  /// Pumps through every SnackBar the shell queues (they show one at a
  /// time, the failure notice for 10 s), checking [text] never shows.
  Future<void> expectNeverShown(WidgetTester tester, String text) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(text), findsNothing);
    }
  }

  Future<void> pumpShell(
    WidgetTester tester, {
    List<Period> periods = const [],
    MemoryWorkspace? workspace,
    VaultAccessProblem? unavailable,
  }) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});

    final repo = PeriodRepository(workspace: workspace ?? MemoryWorkspace());
    for (final p in periods) {
      await repo.savePeriod(p);
    }

    final router = GoRouter(
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => AppShell(navigationShell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const Placeholder()),
                GoRoute(
                  path: '/period/:id',
                  builder: (_, _) => const Placeholder(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/settings',
                  builder: (_, _) => const Placeholder(),
                ),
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
            (ref) async =>
                OpenVault(vault: vault, workspace: MemoryWorkspace()),
          ),
          periodRepositoryProvider.overrideWith(
            (ref) => unavailable == null
                ? repo
                : throw VaultUnavailable(unavailable),
          ),
        ],
        child: localizedRouterApp(
          router,
          // The test font renders every glyph as a full square, which makes
          // the branding title overflow the 220 px sidebar; the real Outfit
          // face is far narrower.
          theme: ThemeData(
            textTheme: const TextTheme(titleLarge: TextStyle(fontSize: 14)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('sidebar shows a wide outlined Next period button under Today', (
    tester,
  ) async {
    await pumpShell(tester, periods: [activePeriod()]);

    expect(find.text('Periods'), findsNothing);
    final buttonFinder = find.widgetWithText(OutlinedButton, 'Next period');
    final button = tester.widget<OutlinedButton>(buttonFinder);
    final shape = button.style?.shape?.resolve({}) as RoundedRectangleBorder?;
    expect(shape?.borderRadius, BorderRadius.circular(12));

    // Spans the sidebar like the nav items (220 px minus 12 px each side)
    // and sits between Today and the first period.
    expect(tester.getSize(buttonFinder).width, closeTo(196, 1));
    final todayBottom = tester.getBottomLeft(find.text('Today')).dy;
    final buttonTop = tester.getTopLeft(buttonFinder).dy;
    final firstLabel = DateFormat('MMM yy').format(activePeriod().startDate);
    final firstPeriodTop = tester.getTopLeft(find.text(firstLabel)).dy;
    expect(buttonTop, greaterThan(todayBottom));
    expect(tester.getBottomLeft(buttonFinder).dy, lessThan(firstPeriodTop));
  });

  testWidgets(
    'the plus lines up with the period dots and the label with the names',
    (tester) async {
      await pumpShell(tester, periods: [activePeriod()]);

      final dot = find
          .byWidgetPredicate(
            (w) =>
                w is Container &&
                w.constraints ==
                    const BoxConstraints.tightFor(width: 6, height: 6),
          )
          .first;
      final plus = find.byIcon(Icons.add_rounded);
      expect(tester.getCenter(plus).dx, closeTo(tester.getCenter(dot).dx, 0.5));

      final firstLabel = DateFormat('MMM yy').format(activePeriod().startDate);
      expect(
        tester.getTopLeft(find.text('Next period')).dx,
        closeTo(tester.getTopLeft(find.text(firstLabel)).dx, 0.5),
      );
    },
  );

  testWidgets('Next period on an empty vault opens the first-period dialog', (
    tester,
  ) async {
    await pumpShell(tester);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Next period'));
    await tester.pumpAndSettle();

    expect(find.text('Create First Period'), findsOneWidget);
  });

  testWidgets('a first period the vault refuses is not reported created', (
    tester,
  ) async {
    final workspace = _RefusingWorkspace();
    await pumpShell(tester, workspace: workspace);
    workspace.failWrites = true;

    await tester.tap(find.widgetWithText(OutlinedButton, 'Next period'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'January');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);

    // The vault takes it on the next try; no "created" follows the notice.
    workspace.failWrites = false;
    await expectNeverShown(tester, 'Period "January" created!');
    expect(
      (await workspace.listFiles()).where((f) => f.endsWith('.yaml')),
      hasLength(1),
    );
  });

  testWidgets('a rollover the vault refuses is not reported rolled over', (
    tester,
  ) async {
    final workspace = _RefusingWorkspace();
    await pumpShell(tester, periods: [activePeriod()], workspace: workspace);
    workspace.failWrites = true;

    await tester.tap(find.widgetWithText(OutlinedButton, 'Next period'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Next Month');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Generate'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);

    workspace.failWrites = false;
    await expectNeverShown(tester, 'Successfully rolled over to Next Month!');
    expect(
      (await workspace.listFiles()).where((f) => f.endsWith('.yaml')),
      hasLength(2),
    );
  });

  testWidgets('a first period in a vault that cannot be opened says why it '
      'was not created', (tester) async {
    await pumpShell(tester, unavailable: const VaultFolderMissing('/gone'));
    // The dashboard watches it in the app.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AppShell)),
    );
    container.listen(currentPeriodProvider, (_, _) {});

    await tester.tap(find.widgetWithText(OutlinedButton, 'Next period'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'January');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.text(
        'Period "January" was not created: The folder "/gone" could not be '
        'found. Choose it again in the vault settings.',
      ),
      findsOneWidget,
    );
    expect(find.text('Period "January" created!'), findsNothing);
    expect(tester.takeException(), isNull);
    // Nothing holds it, so nothing shows it either: the screens still say
    // the vault is unavailable.
    expect(container.read(currentPeriodProvider).hasError, isTrue);
    expect(container.read(currentPeriodProvider).value, isNull);
    await tester.pump(const Duration(seconds: 11));
  });

  testWidgets('Next period with a current period opens the generate dialog', (
    tester,
  ) async {
    await pumpShell(tester, periods: [activePeriod()]);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Next period'));
    await tester.pumpAndSettle();

    expect(find.text('Generate Next Period'), findsOneWidget);
  });

  testWidgets('Today stays highlighted while the current period is viewed', (
    tester,
  ) async {
    await pumpShell(tester, periods: [activePeriod()]);

    Color? todayColor() => tester
        .widget<Material>(
          find
              .ancestor(of: find.text('Today'), matching: find.byType(Material))
              .first,
        )
        .color;

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(
      GoRouter.of(tester.element(find.text('Today'))).state.uri.path,
      '/period/p1',
    );

    final highlight = Theme.of(
      tester.element(find.text('Today')),
    ).colorScheme.primary.withValues(alpha: 0.12);
    expect(todayColor(), highlight);
  });

  testWidgets('the generate dialog names the period used as the template', (
    tester,
  ) async {
    await pumpShell(tester, periods: [activePeriod()]);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Next period'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Categories and recurring planned payments are carried over from '
        '"This Month". One-off payments and spending are not.',
      ),
      findsOneWidget,
    );
  });
}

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
