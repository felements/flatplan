import 'package:flatplan/l10n/l10n.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/views/category_editor_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/localized_app.dart';

Period _period(List<Category> categories) => Period(
  id: 'p1',
  name: 'March 2026',
  startDate: DateTime(2026, 3, 1),
  baseCurrency: 'EUR',
  lastModified: DateTime(2026, 3, 1),
  categories: categories,
);

PlannedExpense _planned(String id) => PlannedExpense(
  id: id,
  description: 'Item $id',
  amount: 10,
  dueDate: const DueDate.dayOfMonth(day: 5),
);

void main() {
  /// Pumps the Manage Categories page over a vault holding [period], or
  /// over an empty vault when [period] is null.
  Future<void> pumpEditor(WidgetTester tester, {Period? period}) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = PeriodRepository(workspace: MemoryWorkspace());

    // The providers load through the repository asynchronously, so the
    // whole load runs on the real clock rather than the test's fake one.
    await tester.runAsync(() async {
      if (period != null) await repo.savePeriod(period);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [periodRepositoryProvider.overrideWith((ref) => repo)],
          child: localizedApp(const CategoryEditorView(periodId: 'p1')),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await tester.pump();
    });
  }

  group('the page', () {
    testWidgets('names itself and the period', (tester) async {
      await pumpEditor(tester, period: _period(const []));

      expect(find.text('Manage Categories'), findsOneWidget);
      expect(find.text('March 2026'), findsOneWidget);
      expect(find.text('Add Category'), findsOneWidget);
      expect(find.byTooltip('Back to Period'), findsOneWidget);
    });

    testWidgets('a period without categories invites to add one', (
      tester,
    ) async {
      await pumpEditor(tester, period: _period(const []));

      expect(find.text('0 categories configured'), findsOneWidget);
      expect(find.text('No categories yet'), findsOneWidget);
      expect(find.text('Tap "Add Category" to get started.'), findsOneWidget);
    });

    testWidgets('a period that does not exist says so', (tester) async {
      await pumpEditor(tester);

      expect(find.text('Period not found.'), findsOneWidget);
    });

    testWidgets('one category reads "1 category configured"', (tester) async {
      await pumpEditor(
        tester,
        period: _period(const [Category(id: 'a', name: 'Groceries')]),
      );

      expect(find.text('1 category configured'), findsOneWidget);
    });

    testWidgets('two categories read "2 categories configured"', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        period: _period(const [
          Category(id: 'a', name: 'Groceries'),
          Category(id: 'b', name: 'Fun'),
        ]),
      );

      expect(find.text('2 categories configured'), findsOneWidget);
    });
  });

  group('a category row', () {
    testWidgets('shows its scope badge, name and description', (tester) async {
      await pumpEditor(
        tester,
        period: _period(const [
          Category(
            id: 'rent',
            name: 'Rent',
            description: 'Flat and parking',
            type: CategoryType.mandatoryExpense,
          ),
          Category(id: 'fun', name: 'Fun'),
          Category(id: 'pay', name: 'Salary', type: CategoryType.income),
        ]),
      );

      expect(find.text('Mandatory'), findsOneWidget);
      expect(find.text('Optional'), findsOneWidget);
      expect(find.text('Income'), findsOneWidget);
      expect(find.text('Rent'), findsOneWidget);
      expect(find.text('Flat and parking'), findsOneWidget);
    });

    testWidgets('an expense limit reads "limit", an income "expected"', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        period: _period(const [
          Category(
            id: 'rent',
            name: 'Rent',
            type: CategoryType.mandatoryExpense,
            limit: 500,
          ),
          Category(
            id: 'pay',
            name: 'Salary',
            type: CategoryType.income,
            limit: 2500,
          ),
        ]),
      );

      expect(find.text('500 limit'), findsOneWidget);
      expect(find.text('2,500 expected'), findsOneWidget);
    });

    testWidgets('a daily allowance carries its tooltip', (tester) async {
      await pumpEditor(
        tester,
        period: _period(const [
          Category(id: 'a', name: 'Groceries', isDailyAllowance: true),
        ]),
      );

      expect(find.byTooltip('Daily allowance enabled'), findsOneWidget);
    });

    testWidgets('an income stored with a daily allowance carries no tooltip', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        period: _period(const [
          Category(
            id: 'pay',
            name: 'Salary',
            type: CategoryType.income,
            isDailyAllowance: true,
          ),
        ]),
      );

      expect(find.text('Salary'), findsOneWidget);
      expect(find.byTooltip('Daily allowance enabled'), findsNothing);
    });

    testWidgets('counts its planned expenses with the right plural', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        period: _period([
          Category(id: 'a', name: 'One', plannedExpenses: [_planned('1')]),
          Category(
            id: 'b',
            name: 'Two',
            plannedExpenses: [_planned('1'), _planned('2')],
          ),
          const Category(id: 'c', name: 'None'),
        ]),
      );

      expect(find.byTooltip('1 planned expense'), findsOneWidget);
      expect(find.byTooltip('2 planned expenses'), findsOneWidget);
      expect(find.byTooltip('0 planned expenses'), findsOneWidget);
    });

    testWidgets('counts its planned incomes with the right plural', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        period: _period([
          Category(
            id: 'a',
            name: 'One',
            type: CategoryType.income,
            plannedExpenses: [_planned('1')],
          ),
          Category(
            id: 'b',
            name: 'Two',
            type: CategoryType.income,
            plannedExpenses: [_planned('1'), _planned('2')],
          ),
        ]),
      );

      expect(find.byTooltip('1 planned income'), findsOneWidget);
      expect(find.byTooltip('2 planned incomes'), findsOneWidget);
    });
  });

  group('deleting a category', () {
    testWidgets('asks first, naming the expenses that will be lost', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        period: _period(const [Category(id: 'a', name: 'Groceries')]),
      );

      await tester.tap(find.byTooltip('Delete category'));
      await tester.pumpAndSettle();

      expect(find.text('Delete Category'), findsOneWidget);
      expect(
        find.text(
          'Are you sure you want to delete "Groceries"? '
          'All planned and recorded expenses in this category will be lost.',
        ),
        findsOneWidget,
      );
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('names the incomes of an income category', (tester) async {
      await pumpEditor(
        tester,
        period: _period(const [
          Category(id: 'a', name: 'Salary', type: CategoryType.income),
        ]),
      );

      await tester.tap(find.byTooltip('Delete category'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Are you sure you want to delete "Salary"? '
          'All planned and recorded incomes in this category will be lost.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Delete removes the category and says so', (tester) async {
      await pumpEditor(
        tester,
        period: _period(const [Category(id: 'a', name: 'Groceries')]),
      );

      await tester.tap(find.byTooltip('Delete category'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Category "Groceries" deleted'), findsOneWidget);
      expect(find.text('0 categories configured'), findsOneWidget);

      // Let the notifier's debounced save fire before the test ends.
      await tester.pump(const Duration(milliseconds: 600));
    });
  });

  group('the messages themselves', () {
    final l10n = lookupAppLocalizations(const Locale('en'));

    test('categories configured', () {
      expect(l10n.categoryEditorCount(count: 0), '0 categories configured');
      expect(l10n.categoryEditorCount(count: 1), '1 category configured');
      expect(l10n.categoryEditorCount(count: 2), '2 categories configured');
    });

    test('planned expenses', () {
      expect(
        l10n.categoryEditorPlannedExpensesTooltip(count: 1),
        '1 planned expense',
      );
      expect(
        l10n.categoryEditorPlannedExpensesTooltip(count: 2),
        '2 planned expenses',
      );
    });

    test('planned incomes', () {
      expect(
        l10n.categoryEditorPlannedIncomesTooltip(count: 1),
        '1 planned income',
      );
      expect(
        l10n.categoryEditorPlannedIncomesTooltip(count: 2),
        '2 planned incomes',
      );
    });
  });
}
