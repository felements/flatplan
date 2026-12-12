import 'package:flatplan/src/logic/basket_insight.dart';
import 'package:flatplan/src/logic/period_stats.dart';
import 'package:flatplan/src/logic/spending_trend.dart';
import 'package:flatplan/src/logic/typical_purchase.dart';
import 'package:flatplan/src/models/models.dart';

/// The basket history behind every basket state below: small purchases took
/// up to 32 % of the budget, a shop came every 1.8 days, the usual shop was
/// 1,480, over the last three periods.
const basketHistory = BasketStats(
  snackShare: 0.32,
  tripSpacingDays: 1.8,
  usualBasket: 1480,
  periodsUsed: 3,
);

/// A daily-allowance category's stats with only the figures the budget scale
/// reads; the rest are neutral.
CategoryStats scaleStats({
  double limit = 25000,
  double spent = 6157,
  bool over = false,
  double? daily = 725,
  double? average,
  double? planned,
  SpendingTrend? trend,
  BasketAdvice? basket,
  TypicalPurchase? typical,
}) => CategoryStats(
  categoryId: 'c',
  name: 'Groceries',
  type: CategoryType.optionalExpense,
  limit: limit,
  totalSpent: spent,
  totalPlanned: 0,
  remaining: limit - spent,
  heatPercentage: 0,
  isOverBudget: over,
  isDailyAllowance: true,
  dailyAllowanceAmount: daily,
  averageDailySpent: average,
  plannedDailyPace: planned,
  trend: trend,
  basket: basket,
  typical: typical,
);

// The eight approved states of the spec (the eighth, a narrow screen, is
// state 1 drawn narrow). Each reconciles with itself.

/// State 1: basket advice, the trend lands over the limit.
final stateBasketOver = scaleStats(
  basket: const BasketAdvice(
    snackReserve: 7299,
    basketBudget: 11544,
    tripsLeft: 14.3,
    safeBasket: 810,
    stats: basketHistory,
  ),
  trend: const SpendingTrend(
    recentDailyRate: 1026,
    projectedTotal: 32825,
    overshoot: 7825,
  ),
);

/// State 2: early in the period, the trend lands under the limit.
final stateEarlyUnder = scaleStats(
  spent: 1240,
  daily: 819,
  basket: const BasketAdvice(
    snackReserve: 7690,
    basketBudget: 16070,
    tripsLeft: 16.1,
    safeBasket: 998,
    stats: basketHistory,
  ),
  trend: const SpendingTrend(
    recentDailyRate: 760,
    projectedTotal: 23280,
    overshoot: 0,
  ),
);

/// State 3: the small-purchase reserve is used up.
final stateReserveUsedUp = scaleStats(
  spent: 14300,
  daily: 892,
  basket: const BasketAdvice(
    snackReserve: 0,
    basketBudget: 10700,
    tripsLeft: 6.7,
    safeBasket: 1597,
    stats: basketHistory,
  ),
  trend: const SpendingTrend(
    recentDailyRate: 1026,
    projectedTotal: 26612,
    overshoot: 1612,
  ),
);

/// State 4: no threshold, a typical purchase instead.
final stateTypical = scaleStats(
  limit: 4000,
  spent: 1450,
  daily: 150,
  typical: const TypicalPurchase(amount: 280, everyDays: 2, purchasesUsed: 34),
  trend: const SpendingTrend(
    recentDailyRate: 165,
    projectedTotal: 4255,
    overshoot: 255,
  ),
);

/// State 5: a first period, no history at all.
final stateNoHistory = scaleStats();

/// State 6: the limit is already exceeded and the period is running.
final stateOverLimit = scaleStats(
  spent: 26400,
  over: true,
  daily: 0,
  trend: const SpendingTrend(
    recentDailyRate: 1026,
    projectedTotal: 32556,
    overshoot: 7556,
  ),
);

/// State 7: the period is finished, and was spent faster than planned.
final stateFinished = scaleStats(
  spent: 27590,
  over: true,
  daily: null,
  average: 890,
  planned: 806,
);
