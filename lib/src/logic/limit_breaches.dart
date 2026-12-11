import '../models/models.dart';
import 'period_stats.dart';

/// One category that ended up beyond its limit: an expense category that
/// spent more than its budget, or an income category that brought in more
/// than planned.
class LimitBreach {
  const LimitBreach({
    required this.name,
    required this.type,
    required this.limit,
    required this.actual,
  });

  final String name;
  final CategoryType type;

  /// The effective limit: the budget of an expense category, the planned
  /// amount of an income one.
  final double limit;

  /// What was spent, or received for an income category.
  final double actual;

  /// How far beyond the limit.
  double get excess => actual - limit;

  /// [excess] as a share of [limit]; null when there was no limit to
  /// measure it against.
  double? get excessShare => limit > 0 ? excess / limit : null;
}

/// The categories of one period that ended up beyond their limits.
class LimitBreaches {
  const LimitBreaches({required this.overspent, required this.extraIncome});

  /// Expense categories over their budget: the bad news.
  final List<LimitBreach> overspent;

  /// Income categories above plan: the good news.
  final List<LimitBreach> extraIncome;

  bool get isEmpty => overspent.isEmpty && extraIncome.isEmpty;

  /// How far, in all, the expense categories went over their budgets.
  double get overspentTotal => _sumOfExcess(overspent);

  /// How much more, in all, the income categories brought in than planned.
  double get extraIncomeTotal => _sumOfExcess(extraIncome);

  static double _sumOfExcess(List<LimitBreach> breaches) =>
      breaches.fold<double>(0, (sum, b) => sum + b.excess);
}

/// The categories in [stats] beyond their limits, each list ordered by how
/// far beyond, largest first.
///
/// "Beyond" is [CategoryStats.isOverBudget], the test the dashboard and
/// the over-budget total use, so every figure agrees on which categories
/// are over.
LimitBreaches limitBreachesOf(PeriodStats stats) {
  final overspent = <LimitBreach>[];
  final extraIncome = <LimitBreach>[];

  for (final c in stats.categoryStats) {
    if (!c.isOverBudget) continue;
    final breach = LimitBreach(
      name: c.name,
      type: c.type,
      limit: c.limit,
      actual: c.totalSpent,
    );
    (c.type == CategoryType.income ? extraIncome : overspent).add(breach);
  }

  // Tie-break by name: the input arrives in heat order, which shifts when
  // unrelated figures change, so without it two categories over by the
  // same amount would swap places from one write of the file to the next.
  int largestFirst(LimitBreach a, LimitBreach b) {
    final byExcess = b.excess.compareTo(a.excess);
    return byExcess != 0 ? byExcess : a.name.compareTo(b.name);
  }

  return LimitBreaches(
    overspent: overspent..sort(largestFirst),
    extraIncome: extraIncome..sort(largestFirst),
  );
}
