import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/views/dashboard_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/localized_app.dart';

DateTime _midnightDaysAgo(int days) {
  final d = DateTime.now().subtract(Duration(days: days));
  return DateTime(d.year, d.month, d.day);
}

FactExpense _fact(String id, double amount) => FactExpense(
  id: id,
  amount: amount,
  timestamp: _midnightDaysAgo(1).add(const Duration(hours: 12)),
);

Future<void> _pumpDashboard(WidgetTester tester) async {
  tester.view.physicalSize = const Size(2400, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final repo = PeriodRepository(workspace: MemoryWorkspace());
  await repo.savePeriod(
    Period(
      id: 'current',
      name: 'Current',
      startDate: _midnightDaysAgo(5),
      baseCurrency: 'EUR',
      lastModified: _midnightDaysAgo(5),
      categories: [
        Category(
          id: 'salary',
          name: 'Salary',
          type: CategoryType.income,
          limit: 3000,
          factExpenses: [_fact('s1', 2500)],
        ),
        Category(
          id: 'rent',
          name: 'Rent',
          type: CategoryType.mandatoryExpense,
          limit: 1000,
          factExpenses: [_fact('r1', 1000)],
        ),
        Category(
          id: 'fun',
          name: 'Fun',
          type: CategoryType.optionalExpense,
          limit: 100,
          factExpenses: [_fact('f1', 170)],
        ),
      ],
    ),
  );

  await tester.runAsync(() async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [periodRepositoryProvider.overrideWith((ref) => repo)],
        child: localizedApp(
          const DashboardView(periodId: 'current'),
          // The test font renders every glyph as a full square, which makes
          // "Manage Categories" overflow its menu row; the real Outfit face
          // is far narrower.
          theme: ThemeData(
            popupMenuTheme: const PopupMenuThemeData(
              labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: 10)),
            ),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await tester.pump();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // These pin the English wording the dashboard had before its texts moved
  // into app_en.arb.
  testWidgets('the header greets, dates the revision and counts the days', (
    tester,
  ) async {
    await _pumpDashboard(tester);

    expect(
      find.textContaining(
        RegExp(
          r'^Good (Morning|Afternoon|Evening) • Last revised on '
          r'[A-Z][a-z]+ \d{1,2}, \d{1,2}:\d{2} [AP]M$',
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('Current'), findsOneWidget);
    expect(
      find.textContaining(
        RegExp(
          r'^[A-Z][a-z]{2} \d{1,2} – [A-Z][a-z]{2} \d{1,2} • \d+ days remaining$',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the summary cards read as they always did', (tester) async {
    await _pumpDashboard(tester);

    expect(find.text('Total Budget (plan)'), findsOneWidget);
    expect(find.text('of €3,000'), findsOneWidget);
    expect(
      find.byTooltip(
        'Your total planned expenses compared to your planned income. Colors indicate your planned budget safety margin.',
      ),
      findsOneWidget,
    );

    expect(find.text('Total Spent (fact)'), findsOneWidget);
    expect(find.text('vs €2,500 income'), findsOneWidget);
    expect(
      find.byTooltip(
        'Your actual total spending so far compared to your actual income received. Colors indicate your current spending safety margin.',
      ),
      findsOneWidget,
    );

    expect(find.text('Over Budget'), findsOneWidget);
    expect(find.text('1 of 2 categories over limit'), findsOneWidget);
    expect(
      find.byTooltip(
        'How far you are over plan: the sum of what each category has spent beyond its own limit. Categories still under their limit do not offset it, so this is the money you had to find beyond the plan.',
      ),
      findsOneWidget,
    );

    expect(find.text('Free Money'), findsOneWidget);
    expect(find.text('fact income – plan expenses'), findsOneWidget);
    expect(
      find.byTooltip(
        'The absolute free balance strictly available to you right now. Calculated as actual income received minus total planned expenses required for the period.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the category sections keep their headings', (tester) async {
    await _pumpDashboard(tester);

    expect(find.text('Mandatory Expenses'), findsOneWidget);
    expect(find.text('Optional Living Pool'), findsOneWidget);
    expect(find.text('Incomes'), findsOneWidget);
  });

  testWidgets('the period menu keeps its tooltip and items', (tester) async {
    await _pumpDashboard(tester);

    await tester.tap(find.byTooltip('Period actions'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Period'), findsOneWidget);
    expect(find.text('Manage Categories'), findsOneWidget);
  });
}
