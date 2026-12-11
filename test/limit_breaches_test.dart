import 'package:flatplan/src/logic/limit_breaches.dart';
import 'package:flatplan/src/logic/period_stats.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

CategoryStats _cat(
  String name, {
  CategoryType type = CategoryType.optionalExpense,
  required double limit,
  required double spent,
}) => CategoryStats(
  categoryId: name.toLowerCase(),
  name: name,
  type: type,
  limit: limit,
  totalSpent: spent,
  totalPlanned: 0,
  remaining: limit - spent,
  heatPercentage: limit > 0 ? spent / limit : 0,
  isOverBudget: spent > limit,
  isDailyAllowance: false,
);

PeriodStats _stats(List<CategoryStats> categories) => PeriodStats(
  totalMandatoryBudget: 0,
  totalMandatorySpent: 0,
  totalOptionalBudget: 0,
  totalOptionalSpent: 0,
  totalBudget: 0,
  totalSpent: 0,
  overallRemaining: 0,
  remainingFreeBalance: 0,
  totalIncome: 0,
  totalFactIncome: 0,
  totalOverspent: 0,
  overBudgetCount: 0,
  categoryStats: categories,
);

void main() {
  test(
    'overspent lists expense categories over their limit, largest first',
    () {
      final breaches = limitBreachesOf(
        _stats([
          _cat('A', limit: 100, spent: 150),
          _cat(
            'B',
            limit: 100,
            spent: 400,
            type: CategoryType.mandatoryExpense,
          ),
          _cat('C', limit: 100, spent: 10),
        ]),
      );

      expect(breaches.overspent.map((b) => b.name), ['B', 'A']);
      final b = breaches.overspent.first;
      expect(b.type, CategoryType.mandatoryExpense);
      expect(b.limit, 100);
      expect(b.actual, 400);
      expect(b.excess, 300);
      expect(b.excessShare, 3.0);
      expect(breaches.extraIncome, isEmpty);
    },
  );

  test('extraIncome lists income categories above plan', () {
    final breaches = limitBreachesOf(
      _stats([
        _cat('Salary', type: CategoryType.income, limit: 3500, spent: 4000),
        _cat('Bonus', type: CategoryType.income, limit: 1000, spent: 200),
      ]),
    );

    expect(breaches.extraIncome.map((b) => b.name), ['Salary']);
    expect(breaches.extraIncome.single.excess, 500);
    expect(breaches.overspent, isEmpty);
  });

  test('zero limit has no share', () {
    final breaches = limitBreachesOf(
      _stats([_cat('Taxi', limit: 0, spent: 300)]),
    );

    expect(breaches.overspent.single.excess, 300);
    expect(breaches.overspent.single.excessShare, isNull);
  });

  test('ties are ordered by name', () {
    final breaches = limitBreachesOf(
      _stats([
        _cat('Zed', limit: 100, spent: 150),
        _cat('Abe', limit: 200, spent: 250),
      ]),
    );

    expect(breaches.overspent.map((b) => b.name), ['Abe', 'Zed']);
  });

  test('nothing beyond limits is empty', () {
    final breaches = limitBreachesOf(
      _stats([
        _cat('A', limit: 100, spent: 100),
        _cat('Salary', type: CategoryType.income, limit: 3500, spent: 3500),
      ]),
    );

    expect(breaches.isEmpty, isTrue);
    expect(
      limitBreachesOf(_stats([_cat('A', limit: 1, spent: 2)])).isEmpty,
      isFalse,
    );
  });

  test('totals sum how far each list went beyond', () {
    final breaches = limitBreachesOf(
      _stats([
        _cat('A', limit: 100, spent: 150),
        _cat('B', limit: 100, spent: 400),
        _cat('Salary', type: CategoryType.income, limit: 3500, spent: 4000),
      ]),
    );

    expect(breaches.overspentTotal, 350);
    expect(breaches.extraIncomeTotal, 500);
    expect(limitBreachesOf(_stats([])).overspentTotal, 0);
  });
}
