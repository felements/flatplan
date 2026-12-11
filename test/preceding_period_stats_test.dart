import 'package:flatplan/src/logic/period_extensions.dart';
import 'package:flatplan/src/logic/period_stats.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

Period _month(String id, int month, {List<Category> categories = const []}) =>
    Period(
      id: id,
      name: id,
      startDate: DateTime(2026, month, 1),
      baseCurrency: 'EUR',
      lastModified: DateTime(2026, month, 1),
      categories: categories,
    );

void main() {
  final jan = _month('jan', 1);
  final feb = _month(
    'feb',
    2,
    categories: [
      Category(
        id: 'fun',
        name: 'Fun',
        type: CategoryType.optionalExpense,
        limit: 100,
        factExpenses: [
          FactExpense(id: 'f1', amount: 180, timestamp: DateTime(2026, 2, 3)),
        ],
      ),
    ],
  );
  final mar = _month('mar', 3);
  final apr = _month('apr', 4);
  final may = _month('may', 5);
  // Deliberately out of order: callers pass periods as storage lists them.
  final all = [mar, may, jan, apr, feb];

  test('periodsBefore returns the newest earlier periods first', () {
    expect(periodsBefore(may, all, count: 3).map((p) => p.id), [
      'apr',
      'mar',
      'feb',
    ]);
  });

  test('periodsBefore ignores later periods and returns fewer when history '
      'is short', () {
    expect(periodsBefore(feb, all, count: 3).map((p) => p.id), ['jan']);
    expect(periodsBefore(jan, all, count: 3), isEmpty);
  });

  test(
    'precedingPeriodStats pairs each period with its end date and stats',
    () {
      final result = precedingPeriodStats(
        period: mar,
        allPeriods: all,
        now: DateTime(2026, 3, 10),
      );

      expect(result.map((r) => r.period.id), ['feb', 'jan']);
      final febStats = result.first;
      expect(febStats.endDate, DateTime(2026, 2, 28));
      expect(febStats.stats.overBudgetCount, 1);
      expect(febStats.stats.totalOverspent, 80);
    },
  );
}
