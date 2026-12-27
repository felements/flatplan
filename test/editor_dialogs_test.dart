import 'package:flatplan/l10n/l10n.dart';
import 'package:flatplan/src/components/category_dialog.dart';
import 'package:flatplan/src/components/period_dialogs.dart';
import 'package:flatplan/src/components/planned_expense_dialog.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/current_period_provider.dart';
import 'package:flatplan/src/providers/period_notifier_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/localized_app.dart';

/// The English wording of the dialogs that edit a category, a planned expense
/// and a period, which read their texts through `context.l10n`.
void main() {
  setUpAll(initializeDateFormatting);

  late WidgetRef capturedRef;

  /// Pumps a button that runs [open], over a vault holding [periods].
  Future<void> pumpOpener(
    WidgetTester tester,
    void Function(BuildContext context, WidgetRef ref) open, {
    List<Period> periods = const [],
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = PeriodRepository(workspace: MemoryWorkspace());

    // The providers load through the repository asynchronously, so the
    // whole load runs on the real clock rather than the test's fake one.
    await tester.runAsync(() async {
      for (final period in periods) {
        await repo.savePeriod(period);
      }
      await tester.pumpWidget(
        ProviderScope(
          overrides: [periodRepositoryProvider.overrideWith((ref) => repo)],
          child: localizedApp(
            Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                // Warm up the providers the dialogs read.
                ref.watch(currentPeriodProvider);
                for (final period in periods) {
                  ref.watch(periodProvider(period.id));
                }
                return Scaffold(
                  body: Builder(
                    builder: (context) => TextButton(
                      onPressed: () => open(context, ref),
                      child: const Text('open'),
                    ),
                  ),
                );
              },
            ),
            locale: locale,
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await tester.pump();
    });

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  /// Lets the notifiers' debounced saves fire before the test ends.
  Future<void> settleSaves(WidgetTester tester) =>
      tester.pump(const Duration(milliseconds: 600));

  /// Lets a save the dialog awaits finish: the repository's queue was
  /// started on the real clock, in [pumpOpener].
  Future<void> awaitSave(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Period period(
    String id,
    String name,
    DateTime start, {
    List<Category> categories = const [],
  }) => Period(
    id: id,
    name: name,
    startDate: start,
    baseCurrency: 'EUR',
    lastModified: DateTime(2026, 1, 1),
    categories: categories,
  );

  Finder fieldLabelled(String label) => find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.labelText == label,
  );

  group('the category dialog', () {
    final p1 = period(
      'p1',
      'P1',
      DateTime(2026, 1, 1),
      categories: const [
        Category(id: 'rent', name: 'Rent', type: CategoryType.mandatoryExpense),
        Category(id: 'pay', name: 'Salary', type: CategoryType.income),
        Category(id: 'food', name: 'Food', isDailyAllowance: true),
      ],
    );

    testWidgets('a new category reads as before', (tester) async {
      await pumpOpener(
        tester,
        (context, ref) =>
            showCategoryDialog(context, ref, null, periodId: 'p1'),
        periods: [p1],
      );

      expect(find.text('New Category'), findsOneWidget);
      expect(fieldLabelled('Category Name'), findsOneWidget);
      expect(find.text('e.g. Groceries, Rent'), findsOneWidget);
      expect(fieldLabelled('Description (optional)'), findsOneWidget);
      expect(fieldLabelled('Spending Limit (optional)'), findsOneWidget);
      expect(find.text('e.g. 500.00'), findsOneWidget);
      expect(find.text('Category Type'), findsOneWidget);
      // The kind it opens on, in the field (and in its menu, built unseen).
      expect(find.text('Optional Expense'), findsWidgets);
      expect(find.text('Daily Allowance'), findsOneWidget);
      expect(
        find.text('Show per-day remaining budget for this category.'),
        findsOneWidget,
      );
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Add'), findsOneWidget);
    });

    testWidgets('the type menu offers the three kinds', (tester) async {
      await pumpOpener(
        tester,
        (context, ref) =>
            showCategoryDialog(context, ref, null, periodId: 'p1'),
        periods: [p1],
      );

      await tester.tap(find.byType(DropdownMenu<CategoryType>));
      await tester.pumpAndSettle();

      expect(find.text('Mandatory Expense'), findsWidgets);
      expect(find.text('Optional Expense'), findsWidgets);
      expect(find.text('Income'), findsWidgets);
    });

    testWidgets('adding says "added"', (tester) async {
      await pumpOpener(
        tester,
        (context, ref) =>
            showCategoryDialog(context, ref, null, periodId: 'p1'),
        periods: [p1],
      );

      await tester.enterText(fieldLabelled('Category Name'), 'Groceries');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Add'));
      await tester.pumpAndSettle();

      expect(find.text('Category "Groceries" added'), findsOneWidget);
      await settleSaves(tester);
    });

    testWidgets('an income is edited with an expected amount', (tester) async {
      await pumpOpener(
        tester,
        (context, ref) =>
            showCategoryDialog(context, ref, p1.categories[1], periodId: 'p1'),
        periods: [p1],
      );

      expect(find.text('Edit Category'), findsOneWidget);
      expect(fieldLabelled('Expected Amount (optional)'), findsOneWidget);
      expect(fieldLabelled('Spending Limit (optional)'), findsNothing);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('Category "Salary" updated'), findsOneWidget);
      await settleSaves(tester);
    });

    group('has no daily allowance for an income', () {
      final allowance = find.text('Daily Allowance');
      final threshold = fieldLabelled('Big-purchase threshold');
      final withTips = period(
        'p5',
        'P5',
        DateTime(2026, 5, 1),
        categories: const [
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
            id: 'food',
            name: 'Food',
            isDailyAllowance: true,
            bigPurchaseThreshold: 75.5,
          ),
        ],
      );
      Category saved(String id) => capturedRef
          .read(periodProvider('p5'))
          .value!
          .categories
          .firstWhere((c) => c.id == id);
      Future<void> open(WidgetTester tester, Category? category) => pumpOpener(
        tester,
        (context, ref) =>
            showCategoryDialog(context, ref, category, periodId: 'p5'),
        periods: [withTips],
      );
      Future<void> pickType(WidgetTester tester, String label) async {
        await tester.tap(find.byType(DropdownMenu<CategoryType>));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(MenuItemButton, label).last);
        await tester.pumpAndSettle();
      }

      testWidgets('nor a threshold, when it opens on one', (tester) async {
        await open(tester, withTips.categories.first);

        expect(allowance, findsNothing);
        expect(threshold, findsNothing);
      });

      testWidgets('from the moment the type is switched, and back', (
        tester,
      ) async {
        await open(tester, withTips.categories.last);
        expect(allowance, findsOneWidget);
        expect(threshold, findsOneWidget);

        await pickType(tester, 'Income');
        expect(allowance, findsNothing);
        expect(threshold, findsNothing);

        // A type picked by mistake costs nothing: the switch and the
        // threshold are as they were.
        await pickType(tester, 'Optional Expense');
        expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
        expect(tester.widget<TextField>(threshold).controller!.text, '75.5');
      });

      testWidgets('saving one stored with it clears both', (tester) async {
        await open(tester, withTips.categories.first);
        await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
        await tester.pumpAndSettle();

        expect(saved('tips').isDailyAllowance, isFalse);
        expect(saved('tips').bigPurchaseThreshold, isNull);
        expect(saved('tips').limit, 300);
        await settleSaves(tester);
      });

      testWidgets('an expense turned into one is saved without both', (
        tester,
      ) async {
        await open(tester, withTips.categories.last);
        // Hidden with the type, so a text that is no number cannot block
        // Save either.
        await tester.enterText(threshold, 'abc');
        await pickType(tester, 'Income');
        await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
        await tester.pumpAndSettle();

        expect(saved('food').type, CategoryType.income);
        expect(saved('food').isDailyAllowance, isFalse);
        expect(saved('food').bigPurchaseThreshold, isNull);
        await settleSaves(tester);
      });

      testWidgets('a new one is added without it', (tester) async {
        await open(tester, null);
        await tester.enterText(fieldLabelled('Category Name'), 'Bonus');
        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();
        await pickType(tester, 'Income');
        await tester.tap(find.widgetWithText(ElevatedButton, 'Add'));
        await tester.pumpAndSettle();

        final added = capturedRef
            .read(periodProvider('p5'))
            .value!
            .categories
            .last;
        expect(added.name, 'Bonus');
        expect(added.isDailyAllowance, isFalse);
        await settleSaves(tester);
      });
    });

    testWidgets('editing a category removed elsewhere says so', (tester) async {
      const removed = Category(id: 'gone', name: 'Gone');
      await pumpOpener(
        tester,
        (context, ref) =>
            showCategoryDialog(context, ref, removed, periodId: 'p1'),
        periods: [p1],
      );

      await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'This category was removed elsewhere, so the change was not applied',
        ),
        findsOneWidget,
      );
      final onScreen = capturedRef.read(periodProvider('p1')).value!;
      expect(onScreen.categories.map((c) => c.id), ['rent', 'pay', 'food']);
      await settleSaves(tester);
    });

    testWidgets('amounts left as shown keep a limit set elsewhere meanwhile', (
      tester,
    ) async {
      // Stored with more decimals than the field shows (it shows six):
      // read back from the field they would come out rounded and count as
      // changed.
      final food = Category(
        id: 'food',
        name: 'Food',
        limit: 0.1 + 0.2,
        isDailyAllowance: true,
        bigPurchaseThreshold: 12.345678901,
      );
      final odd = period('p3', 'P3', DateTime(2026, 3, 1), categories: [food]);
      await pumpOpener(
        tester,
        (context, ref) =>
            showCategoryDialog(context, ref, food, periodId: 'p3'),
        periods: [odd],
      );

      // Another device changes the limit while the dialog is open.
      final notifier = capturedRef.read(periodProvider('p3').notifier);
      notifier.updateCategory(food, food.copyWith(limit: 500));
      await tester.enterText(fieldLabelled('Category Name'), 'Groceries');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
      await tester.pumpAndSettle();

      final saved = capturedRef
          .read(periodProvider('p3'))
          .value!
          .categories
          .single;
      expect(saved.name, 'Groceries');
      expect(saved.limit, 500);
      expect(saved.bigPurchaseThreshold, 12.345678901);
      await settleSaves(tester);
    });

    testWidgets('a limit typed with a decimal comma is kept', (tester) async {
      final capped = period(
        'p2',
        'P2',
        DateTime(2026, 2, 1),
        categories: const [Category(id: 'food', name: 'Food', limit: 100)],
      );
      await pumpOpener(
        tester,
        (context, ref) => showCategoryDialog(
          context,
          ref,
          capped.categories.first,
          periodId: 'p2',
        ),
        periods: [capped],
      );

      await tester.enterText(
        fieldLabelled('Spending Limit (optional)'),
        '500,50',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
      await tester.pumpAndSettle();

      final saved = capturedRef.read(periodProvider('p2')).value!;
      expect(saved.categories.first.limit, 500.5);
      await settleSaves(tester);
    });

    testWidgets('a threshold typed with a decimal comma is kept', (
      tester,
    ) async {
      final allowance = period(
        'p3',
        'P3',
        DateTime(2026, 3, 1),
        categories: const [
          Category(id: 'food', name: 'Food', isDailyAllowance: true),
        ],
      );
      await pumpOpener(
        tester,
        (context, ref) => showCategoryDialog(
          context,
          ref,
          allowance.categories.first,
          periodId: 'p3',
        ),
        periods: [allowance],
      );

      await tester.enterText(fieldLabelled('Big-purchase threshold'), '75,5');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
      await tester.pumpAndSettle();

      final saved = capturedRef.read(periodProvider('p3')).value!;
      expect(saved.categories.first.bigPurchaseThreshold, 75.5);
      await settleSaves(tester);
    });

    group('an amount', () {
      final capped = period(
        'p4',
        'P4',
        DateTime(2026, 4, 1),
        categories: const [
          Category(
            id: 'food',
            name: 'Food',
            limit: 1100,
            isDailyAllowance: true,
            bigPurchaseThreshold: 75.5,
          ),
        ],
      );
      Category saved() =>
          capturedRef.read(periodProvider('p4')).value!.categories.first;
      Future<void> openCapped(
        WidgetTester tester, [
        Locale locale = const Locale('en'),
      ]) => pumpOpener(
        tester,
        (context, ref) => showCategoryDialog(
          context,
          ref,
          capped.categories.first,
          periodId: 'p4',
        ),
        periods: [capped],
        locale: locale,
      );
      String textOf(WidgetTester tester, String label) =>
          tester.widget<TextField>(fieldLabelled(label)).controller!.text;

      testWidgets('is read the way the language writes it', (tester) async {
        final l10n = lookupAppLocalizations(const Locale('de'));
        await openCapped(tester, const Locale('de'));

        expect(textOf(tester, l10n.categoryDialogLimitLabel), '1100,00');
        expect(textOf(tester, l10n.categoryDialogThresholdLabel), '75,5');

        await tester.enterText(
          fieldLabelled(l10n.categoryDialogLimitLabel),
          '1.234,50',
        );
        await tester.tap(find.widgetWithText(ElevatedButton, l10n.commonSave));
        await tester.pumpAndSettle();

        expect(saved().limit, 1234.5);
        await settleSaves(tester);
      });

      testWidgets('left untouched stays as it was', (tester) async {
        await openCapped(tester);
        await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
        await tester.pumpAndSettle();

        expect(saved().limit, 1100);
        expect(saved().bigPurchaseThreshold, 75.5);
        await settleSaves(tester);
      });

      for (final label in [
        'Spending Limit (optional)',
        'Big-purchase threshold',
      ]) {
        testWidgets('that is no number is refused, not erased: $label', (
          tester,
        ) async {
          await openCapped(tester);
          expect(find.text('Enter a number, e.g. 1,234.50'), findsNothing);

          await tester.enterText(fieldLabelled(label), '1.2.3');
          await tester.pump();
          expect(find.text('Enter a number, e.g. 1,234.50'), findsOneWidget);
          await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
          await tester.pumpAndSettle();

          // Still open, and nothing changed.
          expect(find.text('Edit Category'), findsOneWidget);
          expect(saved().limit, 1100);
          expect(saved().bigPurchaseThreshold, 75.5);
        });
      }

      testWidgets('emptied is removed', (tester) async {
        await openCapped(tester);
        await tester.enterText(fieldLabelled('Spending Limit (optional)'), '');
        await tester.enterText(fieldLabelled('Big-purchase threshold'), '');
        await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
        await tester.pumpAndSettle();

        expect(saved().limit, isNull);
        expect(saved().bigPurchaseThreshold, isNull);
        await settleSaves(tester);
      });

      testWidgets('hidden with the daily allowance does not block Save', (
        tester,
      ) async {
        await openCapped(tester);
        await tester.enterText(fieldLabelled('Big-purchase threshold'), 'abc');
        await tester.tap(find.byType(SwitchListTile));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
        await tester.pumpAndSettle();

        expect(find.text('Category "Food" updated'), findsOneWidget);
        await settleSaves(tester);
      });
    });

    testWidgets('the threshold explains itself without a suggestion', (
      tester,
    ) async {
      await pumpOpener(
        tester,
        (context, ref) =>
            showCategoryDialog(context, ref, p1.categories[2], periodId: 'p1'),
        periods: [p1],
      );

      expect(fieldLabelled('Big-purchase threshold'), findsOneWidget);
      expect(
        find.text(
          'Amounts at or above this count as a shop; below it as small '
          'incidental spending. Leave empty to skip the per-shop advice.',
        ),
        findsOneWidget,
      );
    });

    test('the suggested threshold reads in full', () {
      expect(
        lookupAppLocalizations(
          const Locale('en'),
        ).categoryDialogThresholdHelperSuggested(amount: '550'),
        'Suggested from your history: 550 — amounts at or above this count '
        'as a shop; below it as small incidental spending. Leave empty to '
        'skip the per-shop advice.',
      );
    });
  });

  group('the planned expense dialog', () {
    final p1 = period(
      'p1',
      'P1',
      DateTime(2026, 1, 1),
      categories: const [Category(id: 'rent', name: 'Rent')],
    );

    testWidgets('a new planned expense reads as before', (tester) async {
      await pumpOpener(
        tester,
        (context, ref) => showPlannedExpenseDialog(
          context,
          ref,
          'rent',
          null,
          periodId: 'p1',
          isIncome: false,
        ),
        periods: [p1],
      );

      expect(find.text('New Planned Expense'), findsOneWidget);
      expect(fieldLabelled('Description'), findsOneWidget);
      expect(find.text('e.g. Rent, Insurance'), findsOneWidget);
      expect(fieldLabelled('Amount'), findsOneWidget);
      expect(find.text('e.g. 150.00'), findsOneWidget);
      expect(find.text('Due Date'), findsOneWidget);
      expect(find.text('Day of Month'), findsOneWidget);
      expect(find.text('Exact Date'), findsOneWidget);
      expect(fieldLabelled('Day (1-31)'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Add'), findsOneWidget);
    });

    testWidgets('an exact date asks to be picked', (tester) async {
      await pumpOpener(
        tester,
        (context, ref) => showPlannedExpenseDialog(
          context,
          ref,
          'rent',
          null,
          periodId: 'p1',
          isIncome: false,
        ),
        periods: [p1],
      );

      await tester.tap(find.text('Exact Date'));
      await tester.pumpAndSettle();

      expect(find.text('Date'), findsOneWidget);
      expect(find.text('Select a date'), findsOneWidget);
      expect(fieldLabelled('Day (1-31)'), findsNothing);
    });

    testWidgets('adding says "added"', (tester) async {
      await pumpOpener(
        tester,
        (context, ref) => showPlannedExpenseDialog(
          context,
          ref,
          'rent',
          null,
          periodId: 'p1',
          isIncome: false,
        ),
        periods: [p1],
      );

      await tester.enterText(fieldLabelled('Description'), 'Flat');
      await tester.enterText(fieldLabelled('Amount'), '600');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Add'));
      await tester.pumpAndSettle();

      expect(find.text('Planned expense "Flat" added'), findsOneWidget);
      await settleSaves(tester);
    });

    testWidgets('an amount that is no number is said so', (tester) async {
      await pumpOpener(
        tester,
        (context, ref) => showPlannedExpenseDialog(
          context,
          ref,
          'rent',
          null,
          periodId: 'p1',
          isIncome: false,
        ),
        periods: [p1],
      );

      await tester.enterText(fieldLabelled('Description'), 'Flat');
      await tester.enterText(fieldLabelled('Amount'), '6oo');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Add'));
      await tester.pumpAndSettle();

      expect(find.text('New Planned Expense'), findsOneWidget);
      expect(find.text('Enter a number, e.g. 1,234.50'), findsOneWidget);

      await tester.enterText(fieldLabelled('Amount'), '1,600');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Add'));
      await tester.pumpAndSettle();

      final planned = capturedRef
          .read(periodProvider('p1'))
          .value!
          .categories
          .first
          .plannedExpenses;
      expect(planned.single.amount, 1600);
      await settleSaves(tester);
    });

    testWidgets('an amount left as shown keeps one set elsewhere meanwhile', (
      tester,
    ) async {
      final odd = PlannedExpense(
        id: 'flat',
        description: 'Flat',
        amount: 600.0000000049,
        dueDate: const DueDate.dayOfMonth(day: 5),
      );
      final withOdd = period(
        'p4',
        'P4',
        DateTime(2026, 4, 1),
        categories: [
          Category(
            id: 'rent',
            name: 'Rent',
            type: CategoryType.mandatoryExpense,
            plannedExpenses: [odd],
          ),
        ],
      );
      await pumpOpener(
        tester,
        (context, ref) => showPlannedExpenseDialog(
          context,
          ref,
          'rent',
          odd,
          periodId: 'p4',
          isIncome: false,
        ),
        periods: [withOdd],
      );

      // Another device changes the amount while the dialog is open.
      capturedRef
          .read(periodProvider('p4').notifier)
          .updatePlannedExpense('rent', odd, odd.copyWith(amount: 700));
      await tester.enterText(fieldLabelled('Description'), 'Flat rent');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
      await tester.pumpAndSettle();

      final saved = capturedRef
          .read(periodProvider('p4'))
          .value!
          .categories
          .single
          .plannedExpenses
          .single;
      expect(saved.description, 'Flat rent');
      expect(saved.amount, 700);
      await settleSaves(tester);
    });

    testWidgets('an edited amount starts as the language writes it', (
      tester,
    ) async {
      final existing = PlannedExpense(
        id: 'flat',
        description: 'Flat',
        amount: 1600,
        dueDate: const DueDate.dayOfMonth(day: 5),
      );
      await pumpOpener(
        tester,
        (context, ref) => showPlannedExpenseDialog(
          context,
          ref,
          'rent',
          existing,
          periodId: 'p1',
          isIncome: false,
        ),
        periods: [p1],
        locale: const Locale('de'),
      );

      expect(find.text('1600,00'), findsOneWidget);
    });

    final flat = PlannedExpense(
      id: 'flat',
      description: 'Flat',
      amount: 600,
      dueDate: DueDate.exact(date: DateTime(2026, 5, 26)),
    );

    testWidgets('editing says "updated" and shows the chosen date', (
      tester,
    ) async {
      final withFlat = period(
        'p1',
        'P1',
        DateTime(2026, 1, 1),
        categories: [
          Category(id: 'rent', name: 'Rent', plannedExpenses: [flat]),
        ],
      );
      await pumpOpener(
        tester,
        (context, ref) => showPlannedExpenseDialog(
          context,
          ref,
          'rent',
          flat,
          periodId: 'p1',
          isIncome: false,
        ),
        periods: [withFlat],
      );

      expect(find.text('Edit Planned Expense'), findsOneWidget);
      expect(find.text('May 26, 2026'), findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('Planned expense "Flat" updated'), findsOneWidget);
      await settleSaves(tester);
    });

    group('of an income category', () {
      final pay = flat.copyWith(id: 'pay', description: 'Pay');
      Period withPlanned(List<PlannedExpense> planned) => period(
        'p1',
        'P1',
        DateTime(2026, 1, 1),
        categories: [
          Category(
            id: 'salary',
            name: 'Salary',
            type: CategoryType.income,
            plannedExpenses: planned,
          ),
        ],
      );
      Future<void> open(
        WidgetTester tester,
        PlannedExpense? existing, {
        List<PlannedExpense> planned = const [],
      }) => pumpOpener(
        tester,
        (context, ref) => showPlannedExpenseDialog(
          context,
          ref,
          'salary',
          existing,
          periodId: 'p1',
          isIncome: true,
        ),
        periods: [withPlanned(planned)],
      );

      testWidgets('a new one is a planned income', (tester) async {
        await open(tester, null);

        expect(find.text('New Planned Income'), findsOneWidget);
        expect(find.text('e.g. Salary, Bonus'), findsOneWidget);
        expect(find.text('Expected Date'), findsOneWidget);
        expect(find.text('Due Date'), findsNothing);

        await tester.enterText(fieldLabelled('Description'), 'Pay');
        await tester.enterText(fieldLabelled('Amount'), '600');
        await tester.tap(find.widgetWithText(ElevatedButton, 'Add'));
        await tester.pumpAndSettle();

        expect(find.text('Planned income "Pay" added'), findsOneWidget);
        await settleSaves(tester);
      });

      testWidgets('editing one names it an income', (tester) async {
        await open(tester, pay, planned: [pay]);

        expect(find.text('Edit Planned Income'), findsOneWidget);

        await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
        await tester.pumpAndSettle();

        expect(find.text('Planned income "Pay" updated'), findsOneWidget);
        await settleSaves(tester);
      });

      testWidgets('one removed elsewhere is said to be an income', (
        tester,
      ) async {
        await open(tester, pay);

        await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'This planned income was removed elsewhere, so the change was '
            'not applied',
          ),
          findsOneWidget,
        );
        await settleSaves(tester);
      });
    });

    testWidgets('editing a payment removed elsewhere says so', (tester) async {
      // p1's Rent holds no payment: another device removed it while the
      // dialog was open.
      await pumpOpener(
        tester,
        (context, ref) => showPlannedExpenseDialog(
          context,
          ref,
          'rent',
          flat,
          periodId: 'p1',
          isIncome: false,
        ),
        periods: [p1],
      );

      await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'This planned expense was removed elsewhere, so the change was '
          'not applied',
        ),
        findsOneWidget,
      );
      final onScreen = capturedRef.read(periodProvider('p1')).value!;
      expect(onScreen.categories.single.plannedExpenses, isEmpty);
      await settleSaves(tester);
    });
  });

  group('the period dialogs', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Built in the tests: the date data is loaded in setUpAll.
    String todayLabel() => AppFormats('en').fullDate().format(today);

    testWidgets('the first period dialog reads as before', (tester) async {
      await pumpOpener(
        tester,
        (context, ref) => showNewPeriodDialog(context, ref),
      );

      expect(find.text('Create First Period'), findsOneWidget);
      expect(fieldLabelled('Period Name (e.g. February 2026)'), findsOneWidget);
      expect(fieldLabelled('Base Currency (e.g. EUR, USD)'), findsOneWidget);
      expect(find.text('EUR'), findsOneWidget);
      expect(find.text('Start Date:'), findsOneWidget);
      expect(find.text(todayLabel()), findsOneWidget);
      expect(
        find.text(
          'End date is computed automatically: 30 days from start, '
          'or until the next period begins.',
        ),
        findsOneWidget,
      );
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Create'), findsOneWidget);
    });

    testWidgets(
      'creating the first period says "created" and defaults to EUR',
      (tester) async {
        await pumpOpener(
          tester,
          (context, ref) => showNewPeriodDialog(context, ref),
        );

        await tester.enterText(
          fieldLabelled('Period Name (e.g. February 2026)'),
          'Spring',
        );
        await tester.enterText(
          fieldLabelled('Base Currency (e.g. EUR, USD)'),
          '',
        );
        await tester.tap(find.widgetWithText(ElevatedButton, 'Create'));
        await awaitSave(tester);

        expect(find.text('Period "Spring" created!'), findsOneWidget);
        expect(
          capturedRef.read(currentPeriodProvider).value?.baseCurrency,
          'EUR',
        );
        await settleSaves(tester);
      },
    );

    testWidgets('the generate dialog reads as before', (tester) async {
      await pumpOpener(
        tester,
        (context, ref) => showNewPeriodDialog(context, ref),
        periods: [period('cur', 'This Month', today)],
      );

      expect(find.text('Generate Next Period'), findsOneWidget);
      expect(
        fieldLabelled('New Period Name (e.g. March 2026)'),
        findsOneWidget,
      );
      expect(find.text('Start Date:'), findsOneWidget);
      expect(find.text(todayLabel()), findsOneWidget);
      expect(
        find.text(
          'The previous period will automatically end the day before this '
          'start date.',
        ),
        findsOneWidget,
      );
      expect(find.widgetWithText(ElevatedButton, 'Generate'), findsOneWidget);
    });

    testWidgets('generating says "rolled over"', (tester) async {
      await pumpOpener(
        tester,
        (context, ref) => showNewPeriodDialog(context, ref),
        periods: [period('cur', 'This Month', today)],
      );

      await tester.enterText(
        fieldLabelled('New Period Name (e.g. March 2026)'),
        'Next Month',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Generate'));
      await awaitSave(tester);

      expect(
        find.text('Successfully rolled over to Next Month!'),
        findsOneWidget,
      );
      await settleSaves(tester);
    });

    group('the edit dialog', () {
      final a = period('a', 'Alpha', DateTime(2026, 9, 1));
      final b = period('b', 'Beta', DateTime(2026, 9, 5));
      final c = period('c', 'Gamma', DateTime(2026, 9, 10));
      final d = period('d', 'Delta', DateTime(2026, 9, 15));

      Future<void> openEdit(WidgetTester tester) => pumpOpener(
        tester,
        (context, ref) => showEditPeriodDialog(
          context,
          ref,
          period: a,
          allPeriods: [a, b, c, d],
        ),
        periods: [a, b, c, d],
      );

      Future<void> pickDay(WidgetTester tester, int day) async {
        await tester.tap(find.text('Sep 1, 2026'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(DatePickerDialog),
            matching: find.text('$day'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
      }

      testWidgets('reads as before', (tester) async {
        await openEdit(tester);

        expect(find.text('Edit Period'), findsOneWidget);
        expect(fieldLabelled('Period Name'), findsOneWidget);
        expect(find.text('Start Date:'), findsOneWidget);
        expect(find.text('Sep 1, 2026'), findsOneWidget);
        expect(
          find.text(
            'The previous period will end the day before this start date.',
          ),
          findsOneWidget,
        );
        expect(find.text('Cancel'), findsOneWidget);
        expect(find.widgetWithText(ElevatedButton, 'Save'), findsOneWidget);
      });

      testWidgets('names one period it moves past', (tester) async {
        await openEdit(tester);
        await pickDay(tester, 7);

        expect(
          find.text(
            'This moves the period past "Beta". Periods run in start-date '
            'order, so the sidebar order and the current period may change.',
          ),
          findsOneWidget,
        );
      });

      testWidgets('names two periods with "and"', (tester) async {
        await openEdit(tester);
        await pickDay(tester, 12);

        expect(
          find.text(
            'This moves the period past "Beta" and "Gamma". Periods run in '
            'start-date order, so the sidebar order and the current period '
            'may change.',
          ),
          findsOneWidget,
        );
      });

      testWidgets('names three periods with commas and "and"', (tester) async {
        await openEdit(tester);
        await pickDay(tester, 20);

        expect(
          find.text(
            'This moves the period past "Beta", "Gamma" and "Delta". Periods '
            'run in start-date order, so the sidebar order and the current '
            'period may change.',
          ),
          findsOneWidget,
        );
      });

      testWidgets('saving a new name says "updated"', (tester) async {
        await openEdit(tester);

        await tester.enterText(fieldLabelled('Period Name'), 'Renamed');
        await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
        await tester.pumpAndSettle();
        // The save reads and writes the vault on the real clock.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Period "Renamed" updated.'), findsOneWidget);
        await settleSaves(tester);
      });
    });
  });
}
