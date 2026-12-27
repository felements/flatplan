import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flatplan/src/components/category_tile.dart';
import 'package:flatplan/src/logic/period_stats.dart';

import 'helpers/localized_app.dart';

Widget _tile({
  required bool plannedExceedsLimit,
  List<PlannedExpenseStatus> plannedExpenseStatuses = const [],
  bool isIncome = false,
}) => localizedApp(
  Scaffold(
    body: CategoryTile(
      title: 'Rent',
      spentAmount: '€500',
      limitAmount: '€1,200',
      heatPercentage: 0.42,
      isOverBudget: false,
      isCriticalExpense: false,
      isIncome: isIncome,
      plannedExceedsLimit: plannedExceedsLimit,
      plannedExpenseStatuses: plannedExpenseStatuses,
      onTap: () {},
    ),
  ),
);

void main() {
  testWidgets('shows amber warning icon when planned exceeds limit', (
    tester,
  ) async {
    await tester.pumpWidget(_tile(plannedExceedsLimit: true));

    final iconFinder = find.byIcon(Icons.warning_amber_rounded);
    expect(iconFinder, findsOneWidget);

    final tooltip = find.ancestor(
      of: iconFinder,
      matching: find.byType(Tooltip),
    );
    expect(tooltip, findsOneWidget);
    expect(
      tester.widget<Tooltip>(tooltip).message,
      'Planned expenses exceed the limit',
    );
  });

  testWidgets('no warning icon when flag is false', (tester) async {
    await tester.pumpWidget(_tile(plannedExceedsLimit: false));
    expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
  });

  testWidgets('each planned-expense dot names its status', (tester) async {
    await tester.pumpWidget(
      _tile(
        plannedExceedsLimit: false,
        plannedExpenseStatuses: PlannedExpenseStatus.values,
      ),
    );

    expect(find.byTooltip('Planned Expense: completed'), findsOneWidget);
    expect(find.byTooltip('Planned Expense: pending'), findsOneWidget);
    expect(find.byTooltip('Planned Expense: overdue'), findsOneWidget);
  });

  testWidgets('an income category names its planned incomes', (tester) async {
    await tester.pumpWidget(
      _tile(
        isIncome: true,
        plannedExceedsLimit: true,
        plannedExpenseStatuses: PlannedExpenseStatus.values,
      ),
    );

    expect(find.byTooltip('Planned Income: received'), findsOneWidget);
    expect(find.byTooltip('Planned Income: pending'), findsOneWidget);
    expect(find.byTooltip('Planned Income: overdue'), findsOneWidget);
    expect(
      find.byTooltip('Planned incomes exceed the expected amount'),
      findsOneWidget,
    );
  });
}
