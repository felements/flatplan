import 'package:freezed_annotation/freezed_annotation.dart';

import 'basket_insight.dart';
import 'period_extensions.dart';
import 'spending_trend.dart';
import 'typical_purchase.dart';
import '../models/models.dart';

part 'period_stats.freezed.dart';

enum PlannedExpenseStatus { completed, pending, overdue }

@freezed
sealed class CategoryStats with _$CategoryStats {
  const CategoryStats._();

  const factory CategoryStats({
    required String categoryId,
    required String name,
    required CategoryType type,
    required double limit,
    required double totalSpent,
    required double totalPlanned,
    required double remaining,
    required double heatPercentage,
    required bool isOverBudget,
    required bool isDailyAllowance,
    @Default(false) bool plannedExceedsLimit,
    @Default([]) List<PlannedExpenseStatus> plannedExpenseStatuses,
    double? dailyAllowanceAmount,

    /// What was spent per day across a finished period. Takes the place of
    /// [dailyAllowanceAmount], which has nothing left to divide once the
    /// period is over.
    double? averageDailySpent,

    /// What the budget allowed per day across a finished period, or null
    /// when there was no budget to pace against.
    double? plannedDailyPace,

    /// Where this period lands at the previous period's rate.
    SpendingTrend? trend,

    /// What is safe to spend on the next shop.
    BasketAdvice? basket,

    /// A typical purchase and how often the budget affords one. The
    /// counterpart to [basket], for categories with no threshold set.
    TypicalPurchase? typical,
  }) = _CategoryStats;

  /// Whether an expense category is shown as overspent, in the error colour.
  ///
  /// With a limit, that is from 5% past it. A zero limit has no percentage
  /// to go by ([heatPercentage] stays 0), so any spending against it counts.
  bool get isCriticalExpense =>
      type != CategoryType.income &&
      (limit > 0 ? heatPercentage >= 1.05 : isOverBudget);

  /// Whether a finished period was spent faster than its budget allowed.
  bool get isOverPace {
    final average = averageDailySpent;
    final planned = plannedDailyPace;
    return average != null && planned != null && average > planned;
  }
}

@freezed
sealed class PeriodStats with _$PeriodStats {
  const factory PeriodStats({
    required double totalMandatoryBudget,
    required double totalMandatorySpent,
    required double totalOptionalBudget,
    required double totalOptionalSpent,
    required double totalBudget,
    required double totalSpent,
    required double overallRemaining,
    required double remainingFreeBalance,
    required double totalIncome,
    required double totalFactIncome,

    /// How far the period is over budget: the sum, across expense
    /// categories, of what each spent beyond its own limit. Categories
    /// under their limit contribute nothing, so an underspend in one
    /// category never hides an overshoot in another.
    required double totalOverspent,

    /// How many expense categories are over their limit.
    required int overBudgetCount,
    required List<CategoryStats> categoryStats,
  }) = _PeriodStats;
}

/// Whether [amount] is beyond [limit] by at least a cent.
///
/// Amounts are doubles, so payments that add up to exactly the limit can
/// land a hair above it (0.1 + 0.2 is 0.30000000000000004). Comparing whole
/// cents keeps such a category within budget instead of flagging it "over
/// by 0".
bool exceedsByACent(double amount, double limit) =>
    (amount * 100).round() > (limit * 100).round();

/// Derived figures for a single [category] inside [period].
///
/// Pure: everything it needs is passed in, so the dashboard, the category
/// detail screen and the stats provider all read the same numbers.
CategoryStats categoryStatsFor({
  required Category category,
  required Period period,
  required DateTime endDate,
  required List<Period> allPeriods,
  required DateTime now,
}) {
  final spent = category.factExpenses.fold<double>(
    0,
    (previousValue, element) => previousValue + element.amount,
  );

  final planned = category.plannedTotal;

  // Effective budget: max of planned total and hard limit when a limit is
  // set, otherwise the planned total.
  final limit = category.effectiveLimit;

  final remaining = limit - spent;

  int daysLeft = wholeDaysBetween(now, endDate);
  // Over once today is past the last day; on the last day itself there is
  // still that one day left to spend.
  final isFinished = daysLeft < 0;
  // Ensure at least 1 day to prevent division by zero.
  if (daysLeft < 1) daysLeft = 1;

  final hasPastPace = category.hasDailyAllowance && isFinished;
  final lengthDays = wholeDaysBetween(period.startDate, endDate) + 1;

  final trend = spendingTrendFor(
    category: category,
    period: period,
    endDate: endDate,
    allPeriods: allPeriods,
    now: now,
  );

  final typical = typicalPurchaseFor(
    category: category,
    period: period,
    endDate: endDate,
    allPeriods: allPeriods,
    now: now,
  );

  final basket = basketAdviceFor(
    category: category,
    period: period,
    endDate: endDate,
    allPeriods: allPeriods,
    now: now,
  );

  final isActivePeriod =
      now.isAfter(period.startDate.subtract(const Duration(days: 1))) &&
      now.isBefore(endDate.add(const Duration(days: 1)));

  final plannedExpenseStatuses = <PlannedExpenseStatus>[];
  for (final exp in category.plannedExpenses) {
    if (exp.isCompleted) {
      plannedExpenseStatuses.add(PlannedExpenseStatus.completed);
      continue;
    }
    bool isOverdue = false;
    if (isActivePeriod) {
      final expDate = resolveDueDate(
        exp.dueDate,
        now: now,
        periodStart: period.startDate,
      );
      if (now.isAfter(expDate.add(const Duration(days: 1)))) {
        isOverdue = true;
      }
    }
    plannedExpenseStatuses.add(
      isOverdue ? PlannedExpenseStatus.overdue : PlannedExpenseStatus.pending,
    );
  }

  return CategoryStats(
    categoryId: category.id,
    name: category.name,
    type: category.type,
    limit: limit,
    totalSpent: spent,
    totalPlanned: planned,
    remaining: remaining,
    heatPercentage: limit > 0 ? (spent / limit) : 0.0,
    isOverBudget: exceedsByACent(spent, limit),
    isDailyAllowance: category.hasDailyAllowance,
    plannedExceedsLimit: category.plannedExceedsLimit,
    plannedExpenseStatuses: plannedExpenseStatuses,
    dailyAllowanceAmount: category.hasDailyAllowance && !isFinished
        ? (remaining > 0 ? remaining / daysLeft : 0.0)
        : null,
    averageDailySpent: hasPastPace ? spent / lengthDays : null,
    plannedDailyPace: hasPastPace && limit > 0 ? limit / lengthDays : null,
    trend: trend,
    basket: basket,
    typical: typical,
  );
}

/// Derived figures for a whole [period], current or historical.
PeriodStats periodStatsFor({
  required Period period,
  required List<Period> allPeriods,
  required DateTime now,
}) {
  final endDate = effectiveEndDate(period, allPeriods);

  double totalMandatoryBudget = 0;
  double totalMandatorySpent = 0;
  double totalOptionalBudget = 0;
  double totalOptionalSpent = 0;
  double totalIncome = 0;
  double totalFactIncome = 0;
  double effectiveTotalExpenseForFreeBalance = 0;
  double totalOverspent = 0;
  int overBudgetCount = 0;

  final categoryStatsList = <CategoryStats>[];

  for (final category in period.categories) {
    final stats = categoryStatsFor(
      category: category,
      period: period,
      endDate: endDate,
      allPeriods: allPeriods,
      now: now,
    );

    if (category.type != CategoryType.income && stats.isOverBudget) {
      totalOverspent += stats.totalSpent - stats.limit;
      overBudgetCount += 1;
    }

    switch (category.type) {
      case CategoryType.mandatoryExpense:
        totalMandatoryBudget += stats.limit;
        totalMandatorySpent += stats.totalSpent;
        effectiveTotalExpenseForFreeBalance += stats.isOverBudget
            ? stats.totalSpent
            : stats.limit;
      case CategoryType.optionalExpense:
        totalOptionalBudget += stats.limit;
        totalOptionalSpent += stats.totalSpent;
        effectiveTotalExpenseForFreeBalance += stats.isOverBudget
            ? stats.totalSpent
            : stats.limit;
      case CategoryType.income:
        totalIncome += stats.limit;
        totalFactIncome += stats.totalSpent;
    }

    categoryStatsList.add(stats);
  }

  // Sort categories by highest heat percentage (closest to over budget).
  categoryStatsList.sort(
    (a, b) => b.heatPercentage.compareTo(a.heatPercentage),
  );

  final totalBudget = totalMandatoryBudget + totalOptionalBudget;
  final totalSpent = totalMandatorySpent + totalOptionalSpent;

  return PeriodStats(
    totalMandatoryBudget: totalMandatoryBudget,
    totalMandatorySpent: totalMandatorySpent,
    totalOptionalBudget: totalOptionalBudget,
    totalOptionalSpent: totalOptionalSpent,
    totalBudget: totalBudget,
    totalSpent: totalSpent,
    overallRemaining: totalBudget - totalSpent,
    remainingFreeBalance: totalFactIncome - effectiveTotalExpenseForFreeBalance,
    totalIncome: totalIncome,
    totalFactIncome: totalFactIncome,
    totalOverspent: totalOverspent,
    overBudgetCount: overBudgetCount,
    categoryStats: categoryStatsList,
  );
}

/// A finished period with its end date and its figures.
typedef PastPeriodStats = ({
  Period period,
  DateTime endDate,
  PeriodStats stats,
});

/// The [count] periods before [period], newest first, each with the
/// figures [periodStatsFor] gives it — the same ones its dashboard showed.
List<PastPeriodStats> precedingPeriodStats({
  required Period period,
  required List<Period> allPeriods,
  required DateTime now,
  int count = 3,
}) => [
  for (final p in periodsBefore(period, allPeriods, count: count))
    (
      period: p,
      endDate: effectiveEndDate(p, allPeriods),
      stats: periodStatsFor(period: p, allPeriods: allPeriods, now: now),
    ),
];
