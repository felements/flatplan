import 'package:flatplan/src/app_theme.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/views/category_detail_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

DateTime _midnightDaysFromNow(int days) {
  final d = DateTime.now().add(Duration(days: days));
  return DateTime(d.year, d.month, d.day);
}

PlannedExpense _planned(String id, String description, double amount) =>
    PlannedExpense(
      id: id,
      description: description,
      amount: amount,
      dueDate: DueDate.exact(date: _midnightDaysFromNow(5)),
    );

Future<PeriodRepository> _repository() async {
  final repo = PeriodRepository(workspace: MemoryWorkspace());
  await repo.savePeriod(
    Period(
      id: 'current',
      name: 'Current',
      startDate: _midnightDaysFromNow(-10),
      baseCurrency: 'EUR',
      lastModified: _midnightDaysFromNow(-10),
      categories: [
        // Two planned payments and more payments than one screen holds.
        Category(
          id: 'bills',
          name: 'Bills',
          type: CategoryType.mandatoryExpense,
          limit: 5000,
          plannedExpenses: [
            _planned('rent', 'Rent', 600),
            _planned('power', 'Power', 100),
          ],
          factExpenses: [
            for (var i = 0; i < 30; i++)
              FactExpense(
                id: 'f$i',
                amount: 10.0 + i,
                description: 'Shop $i',
                timestamp: _midnightDaysFromNow(-9).add(Duration(hours: i)),
              ),
          ],
        ),
        // More planned payments than one screen holds, no payments.
        Category(
          id: 'subscriptions',
          name: 'Subscriptions',
          type: CategoryType.optionalExpense,
          limit: 500,
          plannedExpenses: [
            for (var i = 0; i < 12; i++) _planned('s$i', 'Service $i', 5.0 + i),
          ],
        ),
        const Category(
          id: 'salary',
          name: 'Salary',
          type: CategoryType.income,
          limit: 3000,
        ),
      ],
    ),
  );
  return repo;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The test font draws every glyph as a full square, far wider than the
  // app's own Outfit: load it, so the screen is measured as the user sees it.
  setUpAll(() async {
    final outfit = FontLoader('Outfit')
      ..addFont(rootBundle.load('assets/fonts/Outfit-VariableFont_wght.ttf'));
    await outfit.load();
  });

  Future<void> pumpDetail(
    WidgetTester tester, {
    required Size size,
    String categoryId = 'bills',
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // The repository loads asynchronously, so the whole load runs on the
    // real clock rather than the test's fake one.
    await tester.runAsync(() async {
      final repo = await _repository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [periodRepositoryProvider.overrideWith((ref) => repo)],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: CategoryDetailView(
              periodId: 'current',
              categoryId: categoryId,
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

  Finder amountField() => find.widgetWithText(TextField, 'Amount');

  double scrollTop(WidgetTester tester) =>
      tester.getTopLeft(find.byType(CustomScrollView)).dy;

  testWidgets('stacks planned above actual below the breakpoint', (
    tester,
  ) async {
    await pumpDetail(tester, size: const Size(700, 900));

    final planned = tester.getTopLeft(find.text('Planned Expenses'));
    final actual = tester.getTopLeft(find.text('Actual Spending'));
    expect(planned.dy, lessThan(actual.dy));
    expect(planned.dx, actual.dx);
  });

  for (final width in [categoryStackBreakpoint, 1400.0]) {
    testWidgets('keeps two columns at ${width.round()} px', (tester) async {
      await pumpDetail(tester, size: Size(width, 900));

      final planned = tester.getTopLeft(find.text('Planned Expenses'));
      final actual = tester.getTopLeft(find.text('Actual Spending'));
      // Side by side; the planned header sits 3 px lower for its + button.
      expect((planned.dy - actual.dy).abs(), lessThan(10));
      expect(actual.dx, greaterThan(planned.dx));
      expect(find.byType(CustomScrollView), findsNothing);
    });
  }

  testWidgets('pins the actual band once scrolled to the payments', (
    tester,
  ) async {
    await pumpDetail(tester, size: const Size(700, 900));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();

    final actualTop = tester.getTopLeft(find.text('Actual Spending')).dy;
    expect(actualTop - scrollTop(tester), inInclusiveRange(0, 40));
    expect(find.text('Actual Spending').hitTestable(), findsOneWidget);
    expect(find.text('Planned Expenses').hitTestable(), findsNothing);
  });

  testWidgets('pins the planned band while scrolling planned payments', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      size: const Size(700, 500),
      categoryId: 'subscriptions',
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();

    final plannedTop = tester.getTopLeft(find.text('Planned Expenses')).dy;
    expect(plannedTop - scrollTop(tester), inInclusiveRange(0, 40));
    expect(find.text('Planned Expenses').hitTestable(), findsOneWidget);
    expect(find.text('Service 0').hitTestable(), findsNothing);
  });

  testWidgets('keeps the quick-add row on screen while scrolling', (
    tester,
  ) async {
    await pumpDetail(tester, size: const Size(700, 900));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();

    expect(amountField().hitTestable(), findsOneWidget);
  });

  testWidgets('scrolls to a new payment when stacked', (tester) async {
    await pumpDetail(tester, size: const Size(700, 900));

    await tester.enterText(amountField(), '7.77');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('€7.77').hitTestable(), findsOneWidget);
    // Let PeriodNotifier's 500 ms debounced save fire.
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('scrolls to a new payment side by side', (tester) async {
    await pumpDetail(tester, size: const Size(1000, 900));

    await tester.enterText(amountField(), '7.77');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('€7.77').hitTestable(), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('a wheel scroll during the jump to a new payment wins', (
    tester,
  ) async {
    await pumpDetail(tester, size: const Size(700, 900));

    await tester.enterText(amountField(), '7.77');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    final position = tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
    // Into the scroll's animation, then the user wheels back up.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }
    expect(position.pixels, inExclusiveRange(400, position.maxScrollExtent));
    final wheel = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(find.byType(CustomScrollView)));
    await tester.sendEventToBinding(wheel.scroll(const Offset(0, -400)));
    await tester.pumpAndSettle();

    expect(position.pixels, lessThan(position.maxScrollExtent - 200));
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('a band keeps its title whole at a larger text size', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpDetail(tester, size: const Size(700, 900));

    // titleMedium at 1.5× needs about 36 px; a 30 px band cut it off.
    expect(
      tester.getSize(find.text('Planned Expenses')).height,
      greaterThan(30),
    );
    expect(
      tester.getSize(find.text('Actual Spending')).height,
      greaterThan(30),
    );
  });

  testWidgets('ticking a planned payment does not scroll to the payments', (
    tester,
  ) async {
    await pumpDetail(tester, size: const Size(700, 900));

    await tester.tap(find.text('Rent'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark paid'));
    await tester.pumpAndSettle();

    expect(find.text('Rent').hitTestable(), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('shows the empty texts inside their sections', (tester) async {
    await pumpDetail(tester, size: const Size(700, 900), categoryId: 'salary');

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Planned Incomes'), lessThan(top('No planned incomes.')));
    expect(top('No planned incomes.'), lessThan(top('Actual Income')));
    expect(top('Actual Income'), lessThan(top('No actual income yet.')));
  });

  testWidgets('keeps typed text across the breakpoint', (tester) async {
    await pumpDetail(tester, size: const Size(1000, 900));

    await tester.enterText(amountField(), '12');
    tester.view.physicalSize = const Size(700, 900);
    await tester.pumpAndSettle();

    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(tester.widget<TextField>(amountField()).controller!.text, '12');
  });
}
