import 'package:flatplan/l10n/app_localizations.dart';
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

Future<void> _pumpDashboard(
  WidgetTester tester,
  PeriodRepository repo,
  String periodId,
) async {
  tester.view.physicalSize = const Size(2400, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.runAsync(() async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [periodRepositoryProvider.overrideWith((ref) => repo)],
        child: localizedApp(DashboardView(periodId: periodId)),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await tester.pump();
  });
}

Period _period(
  String id,
  DateTime start, {
  List<Category> categories = const [],
}) => Period(
  id: id,
  name: id,
  startDate: start,
  baseCurrency: 'EUR',
  lastModified: start,
  categories: categories,
);

/// A repository whose only period is running now and ends [untilEnd] from
/// now. It is the last period, so it runs 30 days from its start; the start
/// is an exact instant (UTC), so the daylight-saving rules of the machine
/// running the test cannot move the end by an hour.
Future<PeriodRepository> _repoEndingIn(Duration untilEnd) async {
  final repo = PeriodRepository(workspace: MemoryWorkspace());
  final end = DateTime.now().toUtc().add(untilEnd);
  await repo.savePeriod(
    _period('live', end.subtract(const Duration(days: 30))),
  );
  return repo;
}

Category _groceries({
  required String id,
  required double limit,
  List<FactExpense> facts = const [],
}) => Category(
  id: id,
  name: 'Groceries',
  type: CategoryType.optionalExpense,
  limit: limit,
  isDailyAllowance: true,
  factExpenses: facts,
);

FactExpense _fact(String id, double amount, int daysAgo) => FactExpense(
  id: id,
  amount: amount,
  timestamp: _midnightDaysAgo(daysAgo).add(const Duration(hours: 12)),
);

/// A repository whose current period buys groceries at [limit], after a
/// period of three 1,000 purchases: the typical purchase is 1,000 and the
/// cadence follows from the limit alone.
Future<PeriodRepository> _repoWithGroceriesLimit(double limit) async {
  final repo = PeriodRepository(workspace: MemoryWorkspace());
  await repo.savePeriod(
    _period(
      'previous',
      _midnightDaysAgo(40),
      categories: [
        _groceries(
          id: 'old-groceries',
          limit: 14000,
          facts: [
            _fact('o1', 1000, 35),
            _fact('o2', 1000, 30),
            _fact('o3', 1000, 25),
          ],
        ),
      ],
    ),
  );
  await repo.savePeriod(
    _period(
      'current',
      _midnightDaysAgo(1),
      categories: [_groceries(id: 'new-groceries', limit: limit)],
    ),
  );
  return repo;
}

Category _overLimit(String id) => Category(
  id: id,
  name: id,
  type: CategoryType.optionalExpense,
  limit: 100,
  factExpenses: [_fact('$id-1', 170, 1)],
);

Category _withinLimit(String id) => Category(
  id: id,
  name: id,
  type: CategoryType.optionalExpense,
  limit: 100,
  factExpenses: [_fact('$id-1', 10, 1)],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('days remaining', () {
    testWidgets('one day left reads "1 day remaining"', (tester) async {
      final repo = await _repoEndingIn(const Duration(hours: 12));
      await _pumpDashboard(tester, repo, 'live');

      expect(
        find.textContaining(RegExp(r'• 1 day remaining$')),
        findsOneWidget,
      );
    });

    testWidgets('two days left read "2 days remaining"', (tester) async {
      final repo = await _repoEndingIn(const Duration(hours: 36));
      await _pumpDashboard(tester, repo, 'live');

      expect(
        find.textContaining(RegExp(r'• 2 days remaining$')),
        findsOneWidget,
      );
    });
  });

  group('period length', () {
    // A finished period shows its length instead of the days left. One
    // that ends the day it starts (the next period starts the day after) is
    // one day long.
    Future<PeriodRepository> repoWithPeriodDays(int days) async {
      final repo = PeriodRepository(workspace: MemoryWorkspace());
      final start = DateTime.utc(2020, 1, 10);
      await repo.savePeriod(_period('first', start));
      await repo.savePeriod(_period('second', start.add(Duration(days: days))));
      return repo;
    }

    testWidgets('a one-day period reads "1 day"', (tester) async {
      await _pumpDashboard(tester, await repoWithPeriodDays(1), 'first');

      expect(find.textContaining(RegExp(r'• 1 day$')), findsOneWidget);
    });

    testWidgets('a two-day period reads "2 days"', (tester) async {
      await _pumpDashboard(tester, await repoWithPeriodDays(2), 'first');

      expect(find.textContaining(RegExp(r'• 2 days$')), findsOneWidget);
    });
  });

  group('spending cadence hint', () {
    // The live period has about 29 days left; the typical purchase is 1,000.
    // A limit of 29,000 affords one every day, 14,500 one every other day.
    testWidgets('a purchase every day reads "about one every 1 day"', (
      tester,
    ) async {
      await _pumpDashboard(
        tester,
        await _repoWithGroceriesLimit(29000),
        'current',
      );

      expect(
        find.textContaining(
          RegExp(r'usually \D*1,000, about one every 1 day$'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a purchase every other day reads "about one every 2 days"', (
      tester,
    ) async {
      await _pumpDashboard(
        tester,
        await _repoWithGroceriesLimit(14500),
        'current',
      );

      expect(
        find.textContaining(
          RegExp(r'usually \D*1,000, about one every 2 days$'),
        ),
        findsOneWidget,
      );
    });
  });

  group('categories over limit', () {
    Future<PeriodRepository> repoWith(List<Category> categories) async {
      final repo = PeriodRepository(workspace: MemoryWorkspace());
      await repo.savePeriod(
        _period('current', _midnightDaysAgo(5), categories: categories),
      );
      return repo;
    }

    testWidgets('one of one category reads "category" in the singular', (
      tester,
    ) async {
      await _pumpDashboard(
        tester,
        await repoWith([_overLimit('a')]),
        'current',
      );

      expect(find.text('1 of 1 category over limit'), findsOneWidget);
    });

    testWidgets('two of two categories read "categories"', (tester) async {
      await _pumpDashboard(
        tester,
        await repoWith([_overLimit('a'), _overLimit('b')]),
        'current',
      );

      expect(find.text('2 of 2 categories over limit'), findsOneWidget);
    });

    testWidgets('one of two categories reads "categories"', (tester) async {
      await _pumpDashboard(
        tester,
        await repoWith([_overLimit('a'), _withinLimit('b')]),
        'current',
      );

      expect(find.text('1 of 2 categories over limit'), findsOneWidget);
    });
  });

  group('the plural messages themselves', () {
    final l10n = lookupAppLocalizations(const Locale('en'));

    test('days remaining', () {
      expect(l10n.dashboardDaysRemaining(count: 1), '1 day remaining');
      expect(l10n.dashboardDaysRemaining(count: 2), '2 days remaining');
    });

    test('period length', () {
      expect(l10n.dashboardPeriodLength(count: 1), '1 day');
      expect(l10n.dashboardPeriodLength(count: 2), '2 days');
    });

    test('purchase cadence', () {
      expect(
        l10n.dashboardTypicalLine(amount: '€60', days: 1),
        'usually €60, about one every 1 day',
      );
      expect(
        l10n.dashboardTypicalLine(amount: '€60', days: 2),
        'usually €60, about one every 2 days',
      );
    });

    test('categories over limit', () {
      expect(
        l10n.dashboardOverBudgetCount(over: 1, total: 1),
        '1 of 1 category over limit',
      );
      expect(
        l10n.dashboardOverBudgetCount(over: 1, total: 2),
        '1 of 2 categories over limit',
      );
    });
  });
}
