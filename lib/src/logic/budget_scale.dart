import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';

import 'period_stats.dart';

part 'budget_scale.freezed.dart';

/// What a piece of a budget-scale bar stands for.
enum ScaleSegmentKind {
  /// Spent, up to the limit.
  spent,

  /// Spent beyond the limit.
  overLimit,

  /// Held back for small purchases still to come.
  reserve,

  /// Left for shops, once the reserve is held back.
  shops,

  /// Left of the budget, when there is no basket advice.
  remaining,

  /// Further spending projected at last period's rate, up to the limit.
  projected,

  /// Further spending projected beyond the limit.
  projectedOver,
}

/// One piece of a budget-scale bar.
@freezed
sealed class ScaleSegment with _$ScaleSegment {
  const factory ScaleSegment({
    required ScaleSegmentKind kind,
    required double amount,

    /// Equal slices the segment is cut into; null when it is one piece.
    double? slices,
  }) = _ScaleSegment;
}

/// A daily-allowance category's figures laid out on one axis: what is spent,
/// what is held back and what is left, and where the period lands at last
/// period's pace.
@freezed
sealed class BudgetScale with _$BudgetScale {
  const BudgetScale._();

  const factory BudgetScale({
    /// The axis runs from zero to this: the largest of the limit, what is
    /// spent and the projection.
    required double axisMax,
    required double limit,

    /// The Budget bar's segments, in drawing order.
    required List<ScaleSegment> budget,

    /// The Forecast bar's segments, in drawing order. Empty when there is no
    /// trend, and also when a trend has nothing to draw: nothing spent and
    /// nothing projected.
    @Default([]) List<ScaleSegment> forecast,

    /// Spent beyond the limit; zero when within it.
    @Default(0) double overLimit,

    /// How far under the limit the projection lands; null when over or no
    /// trend.
    double? forecastUnderLimit,

    /// Typical purchases the remaining budget affords; null without one.
    double? typicalPurchasesLeft,

    /// Basket advice applies and its small-purchase reserve is spent.
    @Default(false) bool reserveUsedUp,
  }) = _BudgetScale;

  /// Where the limit sits along the axis, from 0 to 1.
  double get limitFraction => limit / axisMax;
}

/// The budget scale for [stats], or null when the limit is zero or less:
/// there is no axis to draw against.
///
/// Reads only what [CategoryStats] already derived; the arithmetic here is
/// the splitting of those figures into bar segments.
BudgetScale? budgetScaleFor(CategoryStats stats) {
  final limit = stats.limit;
  if (limit <= 0) return null;

  final spent = stats.totalSpent;
  // isOverBudget compares whole cents, so a float hair over the limit stays
  // within it.
  final over = stats.isOverBudget ? spent - limit : 0.0;
  final spentSegments = [
    ScaleSegment(kind: ScaleSegmentKind.spent, amount: spent - over),
    ScaleSegment(kind: ScaleSegmentKind.overLimit, amount: over),
  ];

  final basket = stats.basket;
  final typical = stats.typical;
  final remaining = stats.remaining;
  final typicalPurchasesLeft = basket == null && typical != null
      ? remaining / typical.amount
      : null;

  final budget = [
    ...spentSegments,
    if (basket != null) ...[
      ScaleSegment(kind: ScaleSegmentKind.reserve, amount: basket.snackReserve),
      ScaleSegment(
        kind: ScaleSegmentKind.shops,
        amount: basket.basketBudget,
        slices: basket.tripsLeft,
      ),
    ] else
      ScaleSegment(
        kind: ScaleSegmentKind.remaining,
        amount: remaining,
        slices: typicalPurchasesLeft,
      ),
  ];

  final trend = stats.trend;
  final forecast = trend == null
      ? const <ScaleSegment>[]
      : [
          ...spentSegments,
          ScaleSegment(
            kind: ScaleSegmentKind.projected,
            amount: math.min(trend.projectedTotal, limit) - spent,
          ),
          ScaleSegment(
            kind: ScaleSegmentKind.projectedOver,
            amount: trend.projectedTotal - math.max(limit, spent),
          ),
        ];

  return BudgetScale(
    axisMax: [limit, spent, trend?.projectedTotal ?? 0].reduce(math.max),
    limit: limit,
    budget: _drawn(budget),
    forecast: _drawn(forecast),
    overLimit: over,
    forecastUnderLimit: trend != null && !trend.isOverProjected
        ? limit - trend.projectedTotal
        : null,
    typicalPurchasesLeft: typicalPurchasesLeft,
    reserveUsedUp: basket != null && basket.snackReserve <= 0,
  );
}

/// [segments] without the ones that have nothing to draw: under a cent, as
/// [exceedsByACent] counts, so a float remainder (0.3 against a limit of
/// 0.1 + 0.2) is not drawn as a sliver named "Remaining 0".
List<ScaleSegment> _drawn(List<ScaleSegment> segments) => [
  for (final s in segments)
    if ((s.amount * 100).round() > 0) s,
];
