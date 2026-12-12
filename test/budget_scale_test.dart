import 'package:flatplan/src/logic/budget_scale.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/scale_fixtures.dart';

List<ScaleSegmentKind> kinds(List<ScaleSegment> segments) => [
  for (final s in segments) s.kind,
];

List<double> amounts(List<ScaleSegment> segments) => [
  for (final s in segments) s.amount,
];

Matcher closeToAll(List<double> expected) => pairwiseCompare<double, double>(
  expected,
  (e, actual) => (actual - e).abs() < 0.01,
  'within 0.01 of',
);

void main() {
  test('basket and a trend over the limit', () {
    final scale = budgetScaleFor(stateBasketOver)!;

    expect(scale.axisMax, closeTo(32825, 0.01));
    expect(scale.limitFraction, closeTo(0.7616, 0.0001));
    expect(kinds(scale.budget), [
      ScaleSegmentKind.spent,
      ScaleSegmentKind.reserve,
      ScaleSegmentKind.shops,
    ]);
    expect(amounts(scale.budget), closeToAll([6157, 7299, 11544]));
    expect(scale.budget[0].slices, isNull);
    expect(scale.budget[1].slices, isNull);
    expect(scale.budget[2].slices, closeTo(14.3, 0.01));
    expect(kinds(scale.forecast), [
      ScaleSegmentKind.spent,
      ScaleSegmentKind.projected,
      ScaleSegmentKind.projectedOver,
    ]);
    expect(amounts(scale.forecast), closeToAll([6157, 18843, 7825]));
    expect(scale.overLimit, 0);
    expect(scale.forecastUnderLimit, isNull);
    expect(scale.reserveUsedUp, isFalse);
  });

  test('a trend under the limit', () {
    final scale = budgetScaleFor(stateEarlyUnder)!;

    expect(scale.axisMax, closeTo(25000, 0.01));
    expect(kinds(scale.forecast), [
      ScaleSegmentKind.spent,
      ScaleSegmentKind.projected,
    ]);
    expect(amounts(scale.forecast), closeToAll([1240, 22040]));
    expect(scale.forecastUnderLimit, closeTo(1720, 0.01));
  });

  test('a used-up reserve leaves no reserve segment', () {
    final scale = budgetScaleFor(stateReserveUsedUp)!;

    expect(kinds(scale.budget), [
      ScaleSegmentKind.spent,
      ScaleSegmentKind.shops,
    ]);
    expect(scale.reserveUsedUp, isTrue);
  });

  test('a typical purchase slices what remains', () {
    final scale = budgetScaleFor(stateTypical)!;

    expect(kinds(scale.budget), [
      ScaleSegmentKind.spent,
      ScaleSegmentKind.remaining,
    ]);
    expect(amounts(scale.budget), closeToAll([1450, 2550]));
    expect(scale.budget[1].slices, closeTo(9.107, 0.001));
    expect(scale.typicalPurchasesLeft, closeTo(9.107, 0.001));
  });

  test('no history gives one whole remaining segment', () {
    final scale = budgetScaleFor(stateNoHistory)!;

    expect(kinds(scale.budget), [
      ScaleSegmentKind.spent,
      ScaleSegmentKind.remaining,
    ]);
    expect(amounts(scale.budget), closeToAll([6157, 18843]));
    expect(scale.budget[1].slices, isNull);
    expect(scale.forecast, isEmpty);
    expect(scale.typicalPurchasesLeft, isNull);
  });

  test('spending beyond the limit', () {
    final scale = budgetScaleFor(stateOverLimit)!;

    expect(kinds(scale.budget), [
      ScaleSegmentKind.spent,
      ScaleSegmentKind.overLimit,
    ]);
    expect(amounts(scale.budget), closeToAll([25000, 1400]));
    expect(kinds(scale.forecast), [
      ScaleSegmentKind.spent,
      ScaleSegmentKind.overLimit,
      ScaleSegmentKind.projectedOver,
    ]);
    expect(amounts(scale.forecast), closeToAll([25000, 1400, 6156]));
    expect(scale.overLimit, closeTo(1400, 0.01));
    expect(scale.axisMax, closeTo(32556, 0.01));
  });

  test('a finished period', () {
    final scale = budgetScaleFor(stateFinished)!;

    expect(kinds(scale.budget), [
      ScaleSegmentKind.spent,
      ScaleSegmentKind.overLimit,
    ]);
    expect(amounts(scale.budget), closeToAll([25000, 2590]));
    expect(scale.axisMax, closeTo(27590, 0.01));
    expect(scale.forecast, isEmpty);
  });

  test('a float hair over the limit is not over', () {
    // 0.1 + 0.2 is 0.30000000000000004: the stats call that within budget.
    final scale = budgetScaleFor(scaleStats(limit: 0.3, spent: 0.1 + 0.2))!;

    expect(kinds(scale.budget), [ScaleSegmentKind.spent]);
    expect(scale.overLimit, 0);
  });

  test('a float hair under the limit leaves nothing remaining', () {
    // The limit 0.1 + 0.2 is 0.30000000000000004: spent 0.3 leaves 5.5e-17,
    // which is not a cent to draw or name.
    final scale = budgetScaleFor(scaleStats(limit: 0.1 + 0.2, spent: 0.3))!;

    expect(kinds(scale.budget), [ScaleSegmentKind.spent]);
  });

  test('nothing spent leaves no spent segment', () {
    final scale = budgetScaleFor(scaleStats(spent: 0))!;

    expect(kinds(scale.budget), [ScaleSegmentKind.remaining]);
    expect(amounts(scale.budget), closeToAll([25000]));
  });

  test('no limit, no scale', () {
    expect(
      budgetScaleFor(scaleStats(limit: 0, spent: 500, over: true)),
      isNull,
    );
  });
}
