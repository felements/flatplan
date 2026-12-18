import 'package:flatplan/src/app_theme.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/views/category_detail_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/localized_app.dart';

DateTime _midnightDaysAgo(int days) {
  final d = DateTime.now().subtract(Duration(days: days));
  return DateTime(d.year, d.month, d.day);
}

FactExpense _fact(String id, double amount, int daysAgo) => FactExpense(
  id: id,
  amount: amount,
  timestamp: _midnightDaysAgo(daysAgo).add(const Duration(hours: 12)),
);

/// A daily allowance with enough history for every part of the budget scale
/// under the header's title row: per-day pace, shop basket and last period's
/// trend.
Category _groceries(String id, List<FactExpense> facts) => Category(
  id: id,
  name: 'Groceries',
  type: CategoryType.optionalExpense,
  limit: 14000,
  isDailyAllowance: true,
  bigPurchaseThreshold: 500,
  factExpenses: facts,
);

Future<PeriodRepository> _repository() async {
  final repo = PeriodRepository(workspace: MemoryWorkspace());
  await repo.savePeriod(
    Period(
      id: 'older',
      name: 'Older',
      startDate: _midnightDaysAgo(62),
      baseCurrency: 'EUR',
      lastModified: _midnightDaysAgo(62),
      categories: [
        _groceries('older-groceries', [
          _fact('a1', 100, 60),
          _fact('a2', 100, 55),
          _fact('a3', 1000, 50),
          _fact('a4', 1000, 45),
        ]),
      ],
    ),
  );
  await repo.savePeriod(
    Period(
      id: 'previous',
      name: 'Previous',
      startDate: _midnightDaysAgo(32),
      baseCurrency: 'EUR',
      lastModified: _midnightDaysAgo(32),
      categories: [
        _groceries('old-groceries', [
          _fact('o1', 100, 28),
          _fact('o2', 200, 22),
          _fact('o3', 300, 16),
          _fact('o4', 600, 10),
          _fact('o5', 1400, 5),
        ]),
      ],
    ),
  );
  await repo.savePeriod(
    Period(
      id: 'current',
      name: 'Current',
      startDate: _midnightDaysAgo(2),
      baseCurrency: 'EUR',
      lastModified: _midnightDaysAgo(2),
      categories: [
        _groceries('groceries', [_fact('n1', 1234.56, 1)]),
        // Five-figure amounts and a plan over the limit, which adds the
        // warning icon after "Spent / Limit".
        Category(
          id: 'housing',
          name: 'Utilities and housing',
          type: CategoryType.mandatoryExpense,
          limit: 25000,
          plannedExpenses: [
            PlannedExpense(
              id: 'rent',
              description: 'Rent and service charges',
              amount: 26000,
              dueDate: DueDate.exact(date: _midnightDaysAgo(-20)),
            ),
          ],
          factExpenses: [_fact('h1', 12345.67, 1)],
        ),
        // The longest subtitle, "Received: … / Expected: …".
        Category(
          id: 'salary',
          name: 'Salary',
          type: CategoryType.income,
          limit: 250000,
          factExpenses: [_fact('s1', 123456.78, 1)],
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

  // The screen's own width; the app's 220 px sidebar comes on top, so 400
  // here is a 620 px window.
  for (final (categoryId, widths) in [
    ('groceries', [760.0, 640.0, 520.0, 400.0]),
    ('salary', [760.0, 640.0, 520.0, 400.0]),
    ('housing', [760.0, 640.0, 520.0, 400.0]),
  ]) {
    for (final width in widths) {
      testWidgets('$categoryId fits a ${width.round()} px wide screen', (
        tester,
      ) async {
        await _pumpScreen(tester, categoryId, Size(width, 1000));

        expect(find.byType(CategoryDetailView), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  // A short window, or large text, on a narrow screen: the budget scale must
  // not take the room the lists and the quick-add row need.
  for (final (size, textScale) in [
    (const Size(400, 480), 1.0),
    (const Size(540, 600), 1.5),
    (const Size(400, 800), 1.5),
  ]) {
    testWidgets('groceries keeps its quick-add row on a '
        '${size.width.round()} x ${size.height.round()} screen '
        'at text scale $textScale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await _pumpScreen(tester, 'groceries', size);

      expect(tester.takeException(), isNull);
      final amount = tester.getRect(find.byType(TextField).first);
      expect(amount.bottom, lessThanOrEqualTo(size.height));
    });
  }

  testWidgets('the budget scale switches layout with the lists', (
    tester,
  ) async {
    const card = Key('budget-scale-card');

    await _pumpScreen(tester, 'groceries', const Size(1000, 1000));
    expect(
      tester.getTopRight(find.text('safe per shop')).dx,
      lessThanOrEqualTo(tester.getTopLeft(find.byKey(card)).dx),
    );

    await _pumpScreen(tester, 'groceries', const Size(540, 1000));
    expect(
      tester.getBottomLeft(find.text('per day left')).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byKey(card)).dy),
    );
  });
}

/// The category screen for [categoryId] on a screen of [size], loaded.
Future<void> _pumpScreen(
  WidgetTester tester,
  String categoryId,
  Size size,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  // The repository loads asynchronously, so the whole load runs on the real
  // clock rather than the test's fake one.
  await tester.runAsync(() async {
    final repo = await _repository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [periodRepositoryProvider.overrideWith((ref) => repo)],
        child: localizedApp(
          CategoryDetailView(periodId: 'current', categoryId: categoryId),
          theme: AppTheme.darkTheme,
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await tester.pump();
  });
}
