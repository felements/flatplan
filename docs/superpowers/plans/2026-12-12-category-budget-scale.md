# Category Budget Scale Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** On the category screen, replace the lines of prose under the Remaining badge with one budget-scale widget that shows the same figures on a shared axis.

**Architecture:** A pure function in `lib/src/logic/budget_scale.dart` turns a `CategoryStats` into a `BudgetScale`: the axis, both bars' segments and the few derived figures the legend needs. `CategoryBudgetScale` in `lib/src/components/` draws it: headline figures on the left, a card with a Budget bar and an optional Forecast bar, each with a wrapping legend. `CategoryDetailView` shows it as a second header row and loses `_buildDailyAllowanceRow`.

**Tech Stack:** Flutter (`package:material_ui`), freezed, intl `NumberFormat`, flutter_test.

**Spec:** `docs/superpowers/specs/2026-12-12-category-budget-scale-design.md` — read it first; its "eight states" table and anatomy sketch are the reference for every task. The approved mock-up of those states is a local file under the repository's main checkout, not in the worktree: `.superpowers/brainstorm/4120018-1797031703/content/b-states-v2.html` (open it in a browser if it is still there).

**Execution notes:** The branch `feat/category-budget-scale` exists and holds the spec and this plan; it is checked out in the worktree `.claude/worktrees/feat+category-budget-scale`, where the work happens. Baseline there on 2026-12-12: `flutter analyze` clean, `flutter test` 992 passed, 48 skipped. The user has allowed review subagents to run on Fable (`model: "fable"`).

## Global Constraints

- Amounts are formatted with `NumberFormat.simpleCurrency(name: currency, decimalDigits: 0)`. Shops left keep one decimal (`toStringAsFixed(1)`); the typical-purchase count is rounded to a whole number.
- Exact copy (`{…}` are formatted values):
  - Row labels `Budget`, `Forecast`; limit label `Limit {limit}`.
  - Legend: `Spent {spent}` · `{over} over the limit` · `Small purchases {reserve} · {pct}% of limit` · `Small purchases reserve used up` · `Shops {basketBudget} = {tripsLeft} × {safeBasket} · {cadence}` · `Remaining {remaining} ≈ {count} × {typical} · from {n} past purchases` · `Remaining {remaining}`.
  - `{cadence}` is today's `_cadenceSentence`: `one every day`, `one every 2 days`, `one every 1.8 days`.
  - Forecast legend: `At last period's pace, {rate} / day → {projected} · {overshoot} over budget`, or `… → {projected} · {under} under the limit`.
  - Figure labels: `safe per shop`, `usual shop {usual}`, `per day left`, `typical purchase`, `one every day` / `one every {n} days`, `averaged per day`, `{planned} / day planned`.
  - Tooltips: on the safe-per-shop figure, `Based on your last {n} periods.`; on the small-purchases legend item, `Small purchases took up to {pct}% of the budget in your last {n} periods.`
- Colours come from the `ColorScheme` only: spent `secondary`; over the limit `error`; reserve `onSurfaceVariant` at 45 %; shops and remaining `primary`; projected `secondary` at 38 %; projected beyond the limit hatched at 135° (5 px `error`, 4 px `error` at 50 %); limit mark `onSurface`; "under the limit" text `onSecondaryContainer`; warnings `error`. Card: `surfaceContainer`, 0.5 px `outlineVariant` border, 16 px radius.
- No derived figure is computed in the widget or the view (`AGENTS.md`, decision 4). The widget formats and chooses; `budgetScaleFor` does the arithmetic.
- Untouched: `CategoryTile`, `period_stats_markdown.dart`, and the maths in `basket_insight.dart`, `spending_trend.dart`, `typical_purchase.dart`, `period_stats.dart`.
- The row shows under today's condition: `catStats.isDailyAllowance && (catStats.dailyAllowanceAmount != null || catStats.averageDailySpent != null)`.
- The user-visible change adds a `CHANGELOG.md` line under `## [Unreleased]` → Changed.
- Done means `flutter analyze` clean and the full `flutter test` green.

## Review Focus

- A sum a float hair over the limit (0.1 + 0.2 against 0.3): no over-limit segment and no "over the limit" text. Follow `CategoryStats.isOverBudget`, never `totalSpent > limit`. (Task 1)
- A 400 px screen with six-figure amounts at text scale 1.5: nothing overflows, the limit label stays inside the card. (Task 2)
- 45 shops left, or less than one typical purchase affordable: the segment is drawn whole, nothing throws. (Task 2)
- Nothing spent yet: no spent segment, and the legend still reads `Spent {0}`. (Tasks 1 and 2)
- The light theme, whose scheme is seeded and not hand-written: the widget renders without exceptions. (Task 2)

---

### Task 1: The scale's figures — `budgetScaleFor`

**Files:**
- Create: `lib/src/logic/budget_scale.dart` (+ generated `budget_scale.freezed.dart`, committed like its siblings)
- Create: `test/support/scale_fixtures.dart`
- Test: `test/budget_scale_test.dart`

**Interfaces:**
- Consumes: `CategoryStats` (`lib/src/logic/period_stats.dart`), `BasketAdvice`, `SpendingTrend`, `TypicalPurchase`.
- Produces:

```dart
enum ScaleSegmentKind { spent, overLimit, reserve, shops, remaining, projected, projectedOver }

@freezed
sealed class ScaleSegment with _$ScaleSegment {
  const factory ScaleSegment({
    required ScaleSegmentKind kind,
    required double amount,
    /// Equal slices the segment is cut into; null when it is one piece.
    double? slices,
  }) = _ScaleSegment;
}

@freezed
sealed class BudgetScale with _$BudgetScale {
  const BudgetScale._();
  const factory BudgetScale({
    required double axisMax,
    required double limit,
    required List<ScaleSegment> budget,
    /// Empty when there is no trend.
    @Default([]) List<ScaleSegment> forecast,
    /// Spent beyond the limit; zero when within it.
    @Default(0) double overLimit,
    /// How far under the limit the projection lands; null when over or no trend.
    double? forecastUnderLimit,
    /// Typical purchases the remaining budget affords; null without one.
    double? typicalPurchasesLeft,
    /// Basket advice applies and its small-purchase reserve is spent.
    @Default(false) bool reserveUsedUp,
  }) = _BudgetScale;

  double get limitFraction => limit / axisMax;
}

/// Null when the limit is zero or less: there is no axis to draw against.
BudgetScale? budgetScaleFor(CategoryStats stats);
```

- `test/support/scale_fixtures.dart` produces, for this task and Task 2:

```dart
const basketHistory = BasketStats(snackShare: 0.32, tripSpacingDays: 1.8, usualBasket: 1480, periodsUsed: 3);

CategoryStats scaleStats({
  double limit = 25000, double spent = 6157, bool over = false,
  double? daily = 725, double? average, double? planned,
  SpendingTrend? trend, BasketAdvice? basket, TypicalPurchase? typical,
}); // categoryId 'c', name 'Groceries', optionalExpense, isDailyAllowance true,
    // remaining = limit - spent, isOverBudget = over, dailyAllowanceAmount = daily,
    // averageDailySpent = average, plannedDailyPace = planned

final stateBasketOver = scaleStats(
  basket: const BasketAdvice(snackReserve: 7299, basketBudget: 11544, tripsLeft: 14.3, safeBasket: 810, stats: basketHistory),
  trend: const SpendingTrend(recentDailyRate: 1026, projectedTotal: 32825, overshoot: 7825));
final stateEarlyUnder = scaleStats(spent: 1240, daily: 819,
  basket: const BasketAdvice(snackReserve: 7690, basketBudget: 16070, tripsLeft: 16.1, safeBasket: 998, stats: basketHistory),
  trend: const SpendingTrend(recentDailyRate: 760, projectedTotal: 23280, overshoot: 0));
final stateReserveUsedUp = scaleStats(spent: 14300, daily: 892,
  basket: const BasketAdvice(snackReserve: 0, basketBudget: 10700, tripsLeft: 6.7, safeBasket: 1597, stats: basketHistory),
  trend: const SpendingTrend(recentDailyRate: 1026, projectedTotal: 26612, overshoot: 1612));
final stateTypical = scaleStats(limit: 4000, spent: 1450, daily: 150,
  typical: const TypicalPurchase(amount: 280, everyDays: 2, purchasesUsed: 34),
  trend: const SpendingTrend(recentDailyRate: 165, projectedTotal: 4255, overshoot: 255));
final stateNoHistory = scaleStats();
final stateOverLimit = scaleStats(spent: 26400, over: true, daily: 0,
  trend: const SpendingTrend(recentDailyRate: 1026, projectedTotal: 32556, overshoot: 7556));
final stateFinished = scaleStats(spent: 27590, over: true, daily: null, average: 890, planned: 806);
```

- [ ] **Step 1: Write the fixtures and the failing tests** in `test/budget_scale_test.dart`. Helpers: `kinds(List<ScaleSegment> s) => [for (final x in s) x.kind]`, `amounts(...)` likewise. Compare doubles with `closeTo(…, 0.01)`.
  - `basket and a trend over the limit` — `stateBasketOver`: `axisMax` 32825; `limitFraction` ≈ 0.7616; budget kinds `[spent, reserve, shops]`, amounts `[6157, 7299, 11544]`, the shops segment's `slices` 14.3 and the others' null; forecast kinds `[spent, projected, projectedOver]`, amounts `[6157, 18843, 7825]`; `overLimit` 0; `forecastUnderLimit` null; `reserveUsedUp` false.
  - `a trend under the limit` — `stateEarlyUnder`: `axisMax` 25000; forecast kinds `[spent, projected]`, amounts `[1240, 22040]`; `forecastUnderLimit` 1720.
  - `a used-up reserve leaves no reserve segment` — `stateReserveUsedUp`: budget kinds `[spent, shops]`; `reserveUsedUp` true.
  - `a typical purchase slices what remains` — `stateTypical`: budget kinds `[spent, remaining]`, amounts `[1450, 2550]`, remaining `slices` ≈ 9.107; `typicalPurchasesLeft` ≈ 9.107.
  - `no history gives one whole remaining segment` — `stateNoHistory`: budget kinds `[spent, remaining]`, amounts `[6157, 18843]`, `slices` null; `forecast` empty; `typicalPurchasesLeft` null.
  - `spending beyond the limit` — `stateOverLimit`: budget kinds `[spent, overLimit]`, amounts `[25000, 1400]`; forecast kinds `[spent, overLimit, projectedOver]`, amounts `[25000, 1400, 6156]`; `overLimit` 1400; `axisMax` 32556.
  - `a finished period` — `stateFinished`: budget kinds `[spent, overLimit]`, amounts `[25000, 2590]`; `axisMax` 27590; `forecast` empty.
  - `a float hair over the limit is not over` — `scaleStats(limit: 0.3, spent: 0.1 + 0.2)`: budget kinds `[spent]`; `overLimit` 0.
  - `nothing spent leaves no spent segment` — `scaleStats(spent: 0)`: budget kinds `[remaining]`, amounts `[25000]`.
  - `no limit, no scale` — `scaleStats(limit: 0, spent: 500, over: true)` returns null.

- [ ] **Step 2: Run** `flutter test test/budget_scale_test.dart` — FAIL, `budget_scale.dart` does not exist.

- [ ] **Step 3: Implement `budgetScaleFor`** in `lib/src/logic/budget_scale.dart`, then run `dart run build_runner build --delete-conflicting-outputs`. The rules the signature does not settle:
  - `over = stats.isOverBudget ? totalSpent - limit : 0`; the spent segment is `totalSpent - over`.
  - Segments with an amount of zero or less are left out.
  - Budget order: spent, overLimit, then exactly one of: reserve (`basket.snackReserve`) + shops (`basket.basketBudget`, `slices: basket.tripsLeft`); or remaining with `slices: remaining / typical.amount` when there is a typical purchase; or remaining, whole.
  - Forecast (only with a trend): spent, overLimit, projected = `min(projectedTotal, limit) - totalSpent`, projectedOver = `projectedTotal - max(limit, totalSpent)`.
  - `axisMax = max(limit, totalSpent, trend?.projectedTotal ?? 0)`.
  - `forecastUnderLimit = limit - projectedTotal` when there is a trend and `!trend.isOverProjected`.

- [ ] **Step 4: Run** `flutter test test/budget_scale_test.dart` — PASS.

- [ ] **Step 5: Commit** `feat: derive the budget scale from a category's stats` (the two test files, the logic file and its generated part).

---

### Task 2: The widget — `CategoryBudgetScale`

**Files:**
- Create: `lib/src/components/category_budget_scale.dart`
- Test: `test/category_budget_scale_test.dart`

**Interfaces:**
- Consumes: Task 1's `budgetScaleFor`, `BudgetScale`, `ScaleSegment`, `ScaleSegmentKind`, and the fixtures in `test/support/scale_fixtures.dart`.
- Produces:

```dart
class CategoryBudgetScale extends StatelessWidget {
  const CategoryBudgetScale({super.key, required this.stats, required this.currency, required this.stacked});
  final CategoryStats stats;
  final String currency;   // the period's base currency
  final bool stacked;      // figures above the card instead of beside it
}

/// Whether a segment [width] px wide is cut into [slices]: only when
/// 1 < slices <= 30 and each slice is at least 6 px.
bool drawsSlices({required double slices, required double width});

/// Pixel widths for [amounts] on an axis of [axisMax] drawn [width] px wide.
/// A non-zero amount gets at least 3 px; the surplus comes off the widest.
List<double> scaleSegmentWidths({required List<double> amounts, required double axisMax, required double width});
```

  Keys: `Key('budget-scale-card')` on the card, `Key('budget-scale-forecast')` on the Forecast bar, `Key('budget-scale-limit-label')` on the limit label.

- [ ] **Step 1: Write the failing tests.** Load Outfit as `test/category_detail_narrow_test.dart` does. Pump helper: `MaterialApp(theme: theme ?? AppTheme.darkTheme, home: Scaffold(body: Align(alignment: Alignment.topLeft, child: SizedBox(width: width, child: CategoryBudgetScale(stats: stats, currency: 'CZK', stacked: stacked)))))`, default width 1000, `stacked: false`. Legend lines are `Text.rich`, so find them with `find.text(…, findRichText: true)`.
  - `basket and a trend over the limit` — `stateBasketOver`: finds `Kč810`, `safe per shop`, `usual shop Kč1,480`, `Kč725`, `per day left`, `Budget`, `Forecast`, `Limit Kč25,000`, `Spent Kč6,157`, `Small purchases Kč7,299 · 32% of limit`, `Shops Kč11,544 = 14.3 × Kč810 · one every 1.8 days`, `At last period's pace, Kč1,026 / day → Kč32,825 · Kč7,825 over budget`; `find.byTooltip('Based on your last 3 periods.')` and `find.byTooltip('Small purchases took up to 32% of the budget in your last 3 periods.')` each find one.
  - `a trend under the limit says how far under` — `stateEarlyUnder`: finds `At last period's pace, Kč760 / day → Kč23,280 · Kč1,720 under the limit`.
  - `a used-up reserve is said in words` — `stateReserveUsedUp`: finds `Small purchases reserve used up`; `find.textContaining('% of limit', findRichText: true)` finds nothing.
  - `a typical purchase comes second` — `stateTypical`: `per day left` is above `typical purchase` (compare `getTopLeft(...).dy`); finds `Kč280`, `one every 2 days`, `Remaining Kč2,550 ≈ 9 × Kč280 · from 34 past purchases`.
  - `no history shows one figure and one bar` — `stateNoHistory`: finds `Kč725`, `Remaining Kč18,843`; `Forecast` and `Key('budget-scale-forecast')` find nothing.
  - `a limit already exceeded` — `stateOverLimit`: finds `Kč0`; `Kč1,400 over the limit` finds two (under the figure and in the legend); finds `At last period's pace, Kč1,026 / day → Kč32,556 · Kč7,556 over budget`.
  - `a finished period` — `stateFinished`: finds `Kč890`, `averaged per day`, `Kč806 / day planned`, `Kč2,590 over the limit`; `per day left` and `Forecast` find nothing.
  - `nothing spent still names the spent figure` — `scaleStats(spent: 0)`: finds `Spent Kč0`.
  - `no limit shows the figures without a card` — `scaleStats(limit: 0, spent: 500, over: true, daily: 0)`: finds `per day left`; `Key('budget-scale-card')` finds nothing.
  - `figures sit beside the card when wide, above it when stacked` — `stateBasketOver`: at 1000, `getTopRight(find.text('safe per shop')).dx <= getTopLeft(card).dx`; at 540 with `stacked: true`, `getBottomLeft(find.text('per day left')).dy <= getTopLeft(card).dy`.
  - `the limit label stays inside the card` — for `stateBasketOver` and `stateEarlyUnder`, at 1000 and at 352 (`stacked: true`): the label's left edge `>=` the card's and its right edge `<=` the card's.
  - `six-figure amounts at text scale 1.5 fit a 400 px screen` — width 352, `stacked: true`, with `tester.platformDispatcher.textScaleFactorTestValue = 1.5` (cleared in a tear-down), stats: `scaleStats(limit: 250000, spent: 61570, daily: 7250, basket: BasketAdvice(snackReserve: 72990, basketBudget: 115440, tripsLeft: 14.3, safeBasket: 8100, stats: basketHistory), trend: SpendingTrend(recentDailyRate: 10260, projectedTotal: 328250, overshoot: 78250))`: `tester.takeException()` is null.
  - `renders in the light theme` — `stateBasketOver`, `theme: AppTheme.lightTheme`: finds `safe per shop`, `tester.takeException()` is null.
  - `drawsSlices` — `(14.3, 400)` true; `(45, 400)` false; `(14.3, 60)` false; `(1.0, 400)` false; `(0.4, 400)` false.
  - `scaleSegmentWidths` — `([6157, 7299, 11544], 32825, 1000)` ≈ `[187.57, 222.36, 351.68]`; `([50, 24950], 25000, 500)` is `[3, 497]`; `([0, 100], 100, 200)` is `[0, 200]`.

- [ ] **Step 2: Run** `flutter test test/category_budget_scale_test.dart` — FAIL, the widget does not exist.

- [ ] **Step 3: Implement the widget.** What the tests and the spec do not settle:
  - Which figures show is the spec's "Headline figures" table, tested in this order: finished (`averageDailySpent != null`) → limit exceeded (`isOverBudget`) → basket → typical → per day alone. The first figure is 26 px bold, the second 20 px bold; coral cases use `error` for the value and its sub-line. The "over the limit" sub-line reads `scale.overLimit` and is left out when there is no scale.
  - Sizes from the approved mock-up: bars 14 px high, 6 px radius; 2 px gaps between slices; the limit mark 2 px wide, reaching 5 px above and below each bar; legend text 12 px in a `Wrap` (spacing 18, run spacing 2) with an 8 px colour dot per item (a sibling of the text, not a `WidgetSpan` inside it, so the text matches the exact copy); row-label column 62 px (54 when stacked); card padding 10 top, 18 sides, 14 bottom; figures column at least 168 px wide with a 28 px gap to the card; stacked, the figures are a `Wrap` above the card with 12 px between.
  - The Budget bar has no track; the Forecast bar has one (`surfaceContainerHigh`), full axis width.
  - The limit label goes right of the mark when at least 120 px of the bar remain there, otherwise left of it.
  - Each bar is one `CustomPainter` wrapped in `ExcludeSemantics`: the legend already says everything in text.
  - `_cadenceSentence` moves here from `category_detail_view.dart`, unchanged.
  - With a null scale (zero limit), build the figures only.

- [ ] **Step 4: Run** `flutter test test/category_budget_scale_test.dart` — PASS.

- [ ] **Step 5: Commit** `feat: draw a category's budget scale`.

---

### Task 3: Show the scale on the category screen

**Files:**
- Modify: `lib/src/views/category_detail_view.dart` (`build`, `_buildHeader`; delete `_buildDailyAllowanceRow` ~372–474 and `_cadenceSentence` ~1223)
- Modify: `test/category_detail_pace_test.dart`, `test/category_detail_narrow_test.dart` (comment only)
- Modify: `doc/03_ui_pages_components.md`, `doc/08_design_guidelines.md`, `AGENTS.md`, `CHANGELOG.md`

**Interfaces:**
- Consumes: `CategoryBudgetScale({required CategoryStats stats, required String currency, required bool stacked})`.
- Produces: nothing later tasks use.

- [ ] **Step 1: Rewrite the two widget tests** in `test/category_detail_pace_test.dart` (fixtures unchanged, amounts are in EUR):
  - Rename the first to `detail view shows the budget scale for a daily allowance`. It expects: `find.text('safe per shop')` one; `find.text('Budget')` and `find.text('Forecast')` one each; `find.textContaining(RegExp(r'= \d+\.\d × '), findRichText: true)` one (the shop count keeps its decimal); `find.textContaining('under the limit', findRichText: true)` one; `find.textContaining('Reserved for small purchases')` nothing.
  - `a finished period shows how it was paced per day` expects: `find.text('averaged per day')` one; `find.textContaining(RegExp(r'^\D*87$'))` one; `find.textContaining(RegExp(r'^\D*467 / day planned$'))` one; `find.text('per day left')` and `find.text('Forecast')` nothing.

- [ ] **Step 2: Run** `flutter test test/category_detail_pace_test.dart` — FAIL, the old text is still there.

- [ ] **Step 3: Change the view.**
  - In `build`, wrap the `Column` (header + content) in a `LayoutBuilder` and take `final stacked = constraints.maxWidth < categoryStackBreakpoint;`. The body uses that flag in place of its own `LayoutBuilder`; `_buildHeader` gains a `bool stacked` parameter.
  - The header's content becomes a `Column`: today's `Row`, then, under the unchanged condition (Global Constraints), a 16 px gap and `CategoryBudgetScale(stats: catStats, currency: period.baseCurrency, stacked: stacked)`.
  - The right column keeps the edit button and the badge. Its half-width cap stays; reword its comment, which still speaks of "the lines under the badge".
  - Delete `_buildDailyAllowanceRow` and `_cadenceSentence`.

- [ ] **Step 4: Run** `flutter test test/category_detail_pace_test.dart test/category_detail_narrow_test.dart test/category_detail_stacked_test.dart test/category_detail_overdue_test.dart` — PASS. In `category_detail_narrow_test.dart`, update the fixture comment that describes "every line the header can show under its Remaining badge".

- [ ] **Step 5: Update the documents.**
  - `CHANGELOG.md`, Changed: "On the category screen, a daily-allowance category's figures are one budget scale instead of lines of text under the Remaining badge. The headline figures (safe per shop, per day left) stand on the left; beside them a bar splits the budget into spent, the reserve for small purchases and the money left for shops, cut into the shops still to come, with the limit marked. A second bar shows where the period lands at last period's pace. Each part appears only when there is data for it."
  - `doc/03_ui_pages_components.md`, Category Detail Page → Components: after Top Bar, a "Budget scale" bullet describing the row, its two bars and when each part shows.
  - `doc/08_design_guidelines.md`, Component Standards: a "Budget Scale" entry with the colours and sizes from Global Constraints and Task 2.
  - `AGENTS.md`, Key Architecture: add `budget_scale.dart` to the `lib/src/logic/` line and `CategoryBudgetScale` to the `lib/src/components/` line.

- [ ] **Step 6: Verify.** `flutter analyze` — "No issues found!". `flutter test` — "All tests passed!".

- [ ] **Step 7: Look at it in the running app.** Start the Linux desktop build, open a daily-allowance category with a big-purchase threshold, and compare with the spec's states 1 and 8 (drag the window below 760 px of screen width). Check a category without a threshold and a finished period too. Anything that reads as broken layout is a defect of this change: fix it before the PR.

- [ ] **Step 8: Commit, push, open the PR.** Commit `feat: show a category's allowance figures as one budget scale`; push the branch; open a PR against `main` with that headline and a body naming the spec, the eight states and how it was verified.
