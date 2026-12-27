import 'package:flatplan/src/components/category_budget_scale.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/views/category_detail_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/localized_app.dart';

DateTime _midnightDaysFromNow(int days) {
  final d = DateTime.now().add(Duration(days: days));
  return DateTime(d.year, d.month, d.day);
}

/// A period of an expense category over its planned limit and an income
/// category that received more than expected.
Period _period() => Period(
  id: 'current',
  name: 'Current',
  startDate: _midnightDaysFromNow(-10),
  baseCurrency: 'EUR',
  lastModified: _midnightDaysFromNow(-10),
  categories: [
    Category(
      id: 'bills',
      name: 'Bills',
      type: CategoryType.mandatoryExpense,
      limit: 500,
      plannedExpenses: [
        PlannedExpense(
          id: 'rent',
          description: 'Rent',
          amount: 600,
          dueDate: DueDate.exact(date: _midnightDaysFromNow(5)),
        ),
      ],
      factExpenses: [
        FactExpense(
          id: 'shop',
          amount: 40,
          description: 'Shop',
          timestamp: _midnightDaysFromNow(-3),
        ),
      ],
    ),
    Category(
      id: 'salary',
      name: 'Salary',
      type: CategoryType.income,
      limit: 3000,
      factExpenses: [
        FactExpense(
          id: 'pay',
          amount: 3500,
          description: 'Pay',
          timestamp: _midnightDaysFromNow(-3),
        ),
      ],
    ),
    Category(
      id: 'gifts',
      name: 'Gifts',
      type: CategoryType.optionalExpense,
      limit: 100,
    ),
    Category(id: 'bonus', name: 'Bonus', type: CategoryType.income, limit: 100),
    // As older versions could save it.
    Category(
      id: 'tips',
      name: 'Tips',
      type: CategoryType.income,
      limit: 300,
      isDailyAllowance: true,
      bigPurchaseThreshold: 50,
    ),
    Category(
      id: 'letting',
      name: 'Letting',
      type: CategoryType.income,
      limit: 500,
      plannedExpenses: [
        PlannedExpense(
          id: 'flat',
          description: 'Flat',
          amount: 700,
          dueDate: const DueDate.dayOfMonth(day: 5),
        ),
      ],
    ),
  ],
);

Future<void> _pump(
  WidgetTester tester, {
  String periodId = 'current',
  String categoryId = 'bills',
}) async {
  tester.view.physicalSize = const Size(1600, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final repo = PeriodRepository(workspace: MemoryWorkspace());
  // The repository loads asynchronously, so the whole load runs on the real
  // clock rather than the test's fake one.
  await tester.runAsync(() async {
    await repo.savePeriod(_period());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [periodRepositoryProvider.overrideWith((ref) => repo)],
        child: localizedApp(
          CategoryDetailView(periodId: periodId, categoryId: categoryId),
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

  testWidgets('an income stored with a daily allowance has no budget scale', (
    tester,
  ) async {
    await _pump(tester, categoryId: 'tips');

    expect(find.text('Tips'), findsOneWidget);
    expect(find.byType(CategoryBudgetScale), findsNothing);
  });

  testWidgets('an expense category reads Spent / Limit and Remaining', (
    tester,
  ) async {
    await _pump(tester);

    // The limit shown is the larger of the limit (500) and the plan (600).
    expect(find.text('Spent: €40.00 / Limit: €600.00'), findsOneWidget);
    expect(find.text('Remaining: €560.00'), findsOneWidget);
    expect(find.text('Planned Expenses'), findsOneWidget);
    expect(find.text('Actual Spending'), findsOneWidget);
    // Planned 600 against a limit of 500.
    expect(find.byTooltip('Planned expenses exceed the limit'), findsOneWidget);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Remove'), findsOneWidget);
    expect(find.byTooltip('Remove expense'), findsOneWidget);
    expect(find.byTooltip('Remove income'), findsNothing);
    expect(find.text('Amount'), findsOneWidget);
    expect(find.text('Comment / Merchant (Optional)'), findsOneWidget);
  });

  testWidgets('an income category reads Received / Expected and Extra', (
    tester,
  ) async {
    await _pump(tester, categoryId: 'salary');

    expect(
      find.text('Received: €3,500.00 / Expected: €3,000.00'),
      findsOneWidget,
    );
    expect(find.text('Extra: €500.00'), findsOneWidget);
    expect(find.text('Planned Incomes'), findsOneWidget);
    expect(find.text('Actual Income'), findsOneWidget);
    expect(find.text('No planned incomes.'), findsOneWidget);
    expect(find.byTooltip('Remove income'), findsOneWidget);
    expect(find.byTooltip('Remove expense'), findsNothing);
    // An income has no merchant.
    expect(find.text('Comment / Source (Optional)'), findsOneWidget);
    expect(find.text('Comment / Merchant (Optional)'), findsNothing);
  });

  testWidgets('empty lists say so', (tester) async {
    await _pump(tester, categoryId: 'gifts');
    expect(find.text('No planned expenses.'), findsOneWidget);
    expect(find.text('No actual spending yet.'), findsOneWidget);

    await _pump(tester, categoryId: 'bonus');
    expect(find.text('No planned incomes.'), findsOneWidget);
    expect(find.text('No actual income yet.'), findsOneWidget);
  });

  testWidgets('a missing period or category is said so', (tester) async {
    await _pump(tester, periodId: 'gone');
    expect(find.text('Period not found.'), findsOneWidget);

    await _pump(tester, categoryId: 'gone');
    expect(find.text('Category not found.'), findsOneWidget);
  });

  testWidgets('removing a planned expense asks first', (tester) async {
    await _pump(tester);

    await tester.tap(find.byTooltip('Remove').first);
    await tester.pumpAndSettle();

    expect(find.text('Remove Planned Expense?'), findsOneWidget);
    expect(
      find.text('This will remove "Rent" and any linked actual record.'),
      findsOneWidget,
    );
    expect(find.text('Cancel'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Remove'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('an income category calls its planned payments incomes', (
    tester,
  ) async {
    await _pump(tester, categoryId: 'letting');

    expect(
      find.byTooltip('Planned incomes exceed the expected amount'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Remove Planned Income?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Planned Income'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('New Planned Income'), findsOneWidget);
  });

  testWidgets('ticking a planned expense opens the Mark as paid dialog', (
    tester,
  ) async {
    await _pump(tester);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('Mark as paid'), findsOneWidget);
    expect(find.text('Planned €600.00'), findsOneWidget);
    expect(find.text('Amount paid'), findsOneWidget);
    expect(find.text('Mark paid'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });
}
