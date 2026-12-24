import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/period_notifier_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/views/category_detail_view.dart';

import 'helpers/localized_app.dart';

DateTime _midnightDaysFromNow(int days) {
  final d = DateTime.now().add(Duration(days: days));
  return DateTime(d.year, d.month, d.day);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PeriodRepository repo;
  late ProviderContainer container;

  Period period({CategoryType type = CategoryType.mandatoryExpense}) => Period(
    id: 'current',
    name: 'Current',
    startDate: _midnightDaysFromNow(-10),
    baseCurrency: 'EUR',
    lastModified: _midnightDaysFromNow(-10),
    categories: [
      Category(
        id: 'bills',
        name: 'Bills',
        type: type,
        limit: 1000,
        plannedExpenses: [
          PlannedExpense(
            id: 'rent',
            description: 'Rent',
            amount: 600,
            dueDate: DueDate.exact(date: _midnightDaysFromNow(5)),
          ),
          PlannedExpense(
            id: 'water',
            description: 'Water',
            amount: 50,
            dueDate: DueDate.exact(date: _midnightDaysFromNow(-3)),
            isCompleted: true,
          ),
        ],
        factExpenses: [
          FactExpense(
            id: 'water-paid',
            amount: 47.5,
            description: 'Water',
            timestamp: _midnightDaysFromNow(-3),
            linkedPlannedExpenseId: 'water',
          ),
        ],
      ),
    ],
  );

  Future<void> pumpDetail(
    WidgetTester tester, {
    CategoryType type = CategoryType.mandatoryExpense,
    Size size = const Size(1400, 1800),
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // The repository loads asynchronously, so the whole load runs on the
    // real clock rather than the test's fake one.
    await tester.runAsync(() async {
      repo = PeriodRepository(workspace: MemoryWorkspace());
      await repo.savePeriod(period(type: type));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [periodRepositoryProvider.overrideWith((ref) => repo)],
          child: localizedApp(
            CategoryDetailView(periodId: 'current', categoryId: 'bills'),
            locale: locale,
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await tester.pump();
    });
    container = ProviderScope.containerOf(
      tester.element(find.byType(CategoryDetailView)),
    );
  }

  Category bills() =>
      container.read(periodProvider('current')).value!.categories.single;

  /// The planned list sits left of the payments list, so its row comes first.
  Finder checkboxOf(String description) => find.descendant(
    of: find
        .ancestor(
          of: find.text(description).first,
          matching: find.byType(InkWell),
        )
        .first,
    matching: find.byType(Checkbox),
  );

  Finder dialogField() => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.byType(TextField),
  );

  /// Lets PeriodNotifier's 500 ms debounced save fire so no timer is left
  /// pending when the test ends.
  Future<void> flushSave(WidgetTester tester) =>
      tester.pump(const Duration(milliseconds: 600));

  testWidgets('ticking a planned payment asks how much was paid', (
    tester,
  ) async {
    await pumpDetail(tester);

    await tester.tap(checkboxOf('Rent'));
    await tester.pumpAndSettle();

    expect(find.text('Mark as paid'), findsOneWidget);
    final field = tester.widget<TextField>(dialogField());
    expect(field.decoration?.labelText, 'Amount paid');
    expect(field.controller!.text, '600.00');
    // Not paid until the amount is confirmed.
    expect(bills().plannedExpenses.first.isCompleted, isFalse);
  });

  testWidgets('the planned amount is filled in as the language writes it', (
    tester,
  ) async {
    await pumpDetail(tester, locale: const Locale('de'));

    await tester.tap(checkboxOf('Rent'));
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(dialogField()).controller!.text, '600,00');
  });

  testWidgets('the amount typed in is recorded as the payment', (tester) async {
    await pumpDetail(tester);

    await tester.tap(checkboxOf('Rent'));
    await tester.pumpAndSettle();
    await tester.enterText(dialogField(), '615,40');
    await tester.tap(find.text('Mark paid'));
    await tester.pumpAndSettle();

    final category = bills();
    expect(category.plannedExpenses.first.isCompleted, isTrue);
    expect(category.plannedExpenses.first.amount, 600);
    final fact = category.factExpenses.singleWhere(
      (f) => f.linkedPlannedExpenseId == 'rent',
    );
    expect(fact.amount, 615.40);
    expect(find.byType(AlertDialog), findsNothing);
    await flushSave(tester);
  });

  testWidgets('thousands typed with a comma are thousands', (tester) async {
    await pumpDetail(tester);

    await tester.tap(checkboxOf('Rent'));
    await tester.pumpAndSettle();
    await tester.enterText(dialogField(), '1,615');
    await tester.tap(find.text('Mark paid'));
    await tester.pumpAndSettle();

    final fact = bills().factExpenses.singleWhere(
      (f) => f.linkedPlannedExpenseId == 'rent',
    );
    expect(fact.amount, 1615);
    await flushSave(tester);
  });

  testWidgets('the dialog says when the amount is no number', (tester) async {
    await pumpDetail(tester);

    await tester.tap(checkboxOf('Rent'));
    await tester.pumpAndSettle();
    await tester.enterText(dialogField(), 'abc');
    await tester.pump();

    expect(find.text('Enter a number, e.g. 1,234.50'), findsOneWidget);
  });

  testWidgets('the quick-add row reads thousands and refuses words', (
    tester,
  ) async {
    await pumpDetail(tester);
    final amount = find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.labelText == 'Amount',
    );

    await tester.enterText(amount, 'abc');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text('Enter a number, e.g. 1,234.50'), findsOneWidget);
    expect(bills().factExpenses, hasLength(1));

    // `double.parse` takes it, and saving it made the period unreadable.
    await tester.enterText(amount, 'Infinity');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text('Enter a number, e.g. 1,234.50'), findsOneWidget);
    expect(bills().factExpenses, hasLength(1));

    await tester.enterText(amount, '1,000');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Enter a number, e.g. 1,234.50'), findsNothing);
    expect(bills().factExpenses.last.amount, 1000);
    await flushSave(tester);
  });

  testWidgets('a grouped million is no error while it is typed', (
    tester,
  ) async {
    await pumpDetail(tester);
    final amount = find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.labelText == 'Amount',
    );
    final error = find.text('Enter a number, e.g. 1,234.50');

    for (final typed in ['1,234,', '1,234,5', '1,234,56', '1,234,567']) {
      await tester.enterText(amount, typed);
      await tester.pump();
      expect(error, findsNothing, reason: typed);
    }

    // Entered half-typed it is refused, and says why.
    await tester.enterText(amount, '1,234,5');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(error, findsOneWidget);
    expect(bills().factExpenses, hasLength(1));

    // Typing on, then leaving the field half-typed, as well.
    await tester.enterText(amount, '1,234,56');
    await tester.pump();
    expect(error, findsNothing);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(error, findsOneWidget);
    expect(bills().factExpenses, hasLength(1));
  });

  testWidgets('a refused amount leaves the quick-add row in line', (
    tester,
  ) async {
    await pumpDetail(tester);
    Finder field(String label) => find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.labelText == label,
    );
    final amount = field('Amount');
    final comment = field('Comment / Merchant (Optional)');
    final button = find.byType(FloatingActionButton);

    for (final text in ['12', 'abc']) {
      await tester.enterText(amount, text);
      await tester.pumpAndSettle();

      expect(tester.getRect(amount).top, tester.getRect(comment).top);
      expect(
        tester.getCenter(button).dy,
        moreOrLessEquals(tester.getCenter(comment).dy, epsilon: 0.5),
      );
    }
  });

  testWidgets('Enter confirms the planned amount as it stands', (tester) async {
    await pumpDetail(tester);

    await tester.tap(checkboxOf('Rent'));
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    final fact = bills().factExpenses.singleWhere(
      (f) => f.linkedPlannedExpenseId == 'rent',
    );
    expect(fact.amount, 600);
    await flushSave(tester);
  });

  testWidgets('cancelling leaves the payment unpaid', (tester) async {
    await pumpDetail(tester);

    await tester.tap(checkboxOf('Rent'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    final category = bills();
    expect(category.plannedExpenses.first.isCompleted, isFalse);
    expect(
      category.factExpenses.where((f) => f.linkedPlannedExpenseId == 'rent'),
      isEmpty,
    );
  });

  testWidgets('an amount that is not a positive number cannot be saved', (
    tester,
  ) async {
    await pumpDetail(tester);

    await tester.tap(checkboxOf('Rent'));
    await tester.pumpAndSettle();

    for (final input in ['', 'abc', '0', '-5']) {
      await tester.enterText(dialogField(), input);
      await tester.pump();
      final button = tester.widget<ButtonStyleButton>(
        find.ancestor(
          of: find.text('Mark paid'),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      );
      expect(button.onPressed, isNull, reason: 'input "$input"');
    }

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(bills().plannedExpenses.first.isCompleted, isFalse);
  });

  testWidgets('unticking a paid payment asks nothing and drops its record', (
    tester,
  ) async {
    await pumpDetail(tester);

    await tester.tap(checkboxOf('Water'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    final category = bills();
    expect(category.plannedExpenses.last.isCompleted, isFalse);
    expect(category.factExpenses, isEmpty);
    await flushSave(tester);
  });

  testWidgets('a paid row shows what was paid when it differs from plan', (
    tester,
  ) async {
    await pumpDetail(tester);

    expect(find.text('paid €47.50'), findsOneWidget);
  });

  testWidgets('a paid row still fits a narrow window', (tester) async {
    // About the narrowest the screen's header fits; the planned list gets a
    // third of it.
    await pumpDetail(tester, size: const Size(1000, 1200));

    expect(tester.takeException(), isNull);
    expect(find.text('paid €47.50'), findsOneWidget);
  });

  testWidgets('an income asks how much was received', (tester) async {
    await pumpDetail(tester, type: CategoryType.income);

    await tester.tap(checkboxOf('Rent'));
    await tester.pumpAndSettle();

    expect(find.text('Mark as received'), findsOneWidget);
    expect(find.text('Mark received'), findsOneWidget);
    expect(
      tester.widget<TextField>(dialogField()).decoration?.labelText,
      'Amount received',
    );
    expect(find.text('received €47.50'), findsOneWidget);
  });
}
