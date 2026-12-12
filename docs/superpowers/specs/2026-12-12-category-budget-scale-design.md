# Category budget scale: the allowance figures as one infographic

**Date:** 2026-12-12
**Status:** Approved

> Figures in this document are illustrative. Each example reconciles with itself.

## Intent

On the category screen, the block under the Remaining badge is three to five lines of
prose: safe per shop, per day left, the small-purchase reserve, the money left for
shops, the usual shop, and last period's pace with its projection. It reads like
generated text, the numbers' relations to each other are lost in sentences, and the
lines break the header's layout.

The app is about to be shown to more people than its author. The block is replaced by
one widget, the **budget scale**, that shows the same figures and how they add up.

## Goals, non-goals, anti-goals

Goals:

- Every figure the block shows today stays reachable on the screen, on the scale itself
  or in a tooltip.
- A part of the widget appears only when its data exists.
- The safe-per-shop figure can still be checked by hand from what is on screen:
  remaining minus reserve is the shops money; the shops money over the shops left is
  the figure. This is the reason the detail screen carries the breakdown at all
  (`2026-09-11-category-basket-insight-design.md`).
- It holds from a 540 px wide screen up.

Non-goals:

- The dashboard `CategoryTile` lines and the AI stats markdown stay as they are.
- No change to the maths in `basket_insight.dart`, `spending_trend.dart`,
  `typical_purchase.dart` or `period_stats.dart`, and no new advice.
- Which categories get the block is unchanged: daily-allowance categories only, under
  the same condition as today.
- No animation, and no interaction beyond tooltips.

Anti-goals:

- A sentence-per-line fallback anywhere in the widget.
- Colour as the only carrier of a warning: over budget is also said in words.
- A rounded shop count. Shops left keep one decimal, as today, because the headline
  divides by the unrounded value.

## Approaches

Three were mocked up with the same data.

- **A. Three cards under the header** — per shop, where the figure comes from, pace.
  Easiest to read cold, and "shown only when relevant" falls out of a card being there
  or not. Costs about 130 px of list height.
- **B. One budget scale** — spent, reserve, shops, limit and forecast on one axis.
  Shows best how the numbers compose. One widget, so context removes segments and
  rows, not blocks.
- **C. Tiles in the header, the sum on click** — no list height lost, the breakdown
  reads like a receipt, but it is hidden and there is almost no infographic.

A fourth, a column of widgets beside the lists, was dropped before mock-up: it narrows
both lists and still needs a second layout for a narrow window.

**B was picked.** It is the most coherent and the densest. A was the first choice for
being easier on a newcomer; B won after it was drawn in eight data combinations and
held in all of them. The accepted cost is that B asks a first-time reader to read more
than A does.

## Design

### Placement

The header of `CategoryDetailView` gains a second row, full width, under the title row.
The header's right column keeps only the edit button and the Remaining badge. The row
is shown under today's condition:
`catStats.isDailyAllowance && (dailyAllowanceAmount != null || averageDailySpent != null)`.

### Anatomy

```
[<-]  Groceries                                         [edit] [Remaining: Kc18,843.00]
      Spent: Kc6,157.00 / Limit: Kc25,000.00

 Kc810              +--------------------------------------------------------------+
 safe per shop      |                                          | Limit Kc25,000    |
 usual shop Kc1,480 | Budget   ####======|||||||||||||||||||||||                   |
                    |          * Spent Kc6,157  * Small purchases Kc7,299 - 32% of |
 Kc725              |            limit  * Shops Kc11,544 = 14.3 x Kc810 - one      |
 per day left       |            every 1.8 days                                    |
                    | Forecast ####......................|/////////////////////    |
                    |          At last period's pace, Kc1,026 / day -> Kc32,825 -  |
                    |          Kc7,825 over budget                                 |
                    +--------------------------------------------------------------+
```

Left: one or two headline figures. Right: the scale card (16 px radius, 0.5 px
`outlineVariant` border, per `doc/08_design_guidelines.md`) holding a Budget row
always and a Forecast row when there is a trend. Each row is a 14 px bar with a
wrapping legend under it. Amounts are rounded to whole currency units, as today.

### Axis

Both bars share one axis, from 0 to `max(limit, spent, projectedTotal)`. A solid mark
crosses each bar at `limit / axisMax`. Its label, `Limit Kc25,000`, sits above the
Budget bar to the right of the mark when at least 120 px of the bar remain there, and
to the left of it otherwise, so it never leaves the card.

### Budget row

Segments, in this order:

1. Spent up to the limit — `secondary` (teal).
2. Spent beyond the limit — `error` (coral), solid.
3. With basket advice: the small-purchase reserve (`snackReserve`, omitted when zero)
   in a muted neutral, then the shops money (`basketBudget`) in `primary` (gold), cut
   into `tripsLeft` equal slices.
4. Without basket advice but with a typical purchase: the remaining budget in gold,
   cut into `remaining / typical.amount` slices.
5. Otherwise, when something remains: the remaining budget in gold, uncut.

The Budget bar has no track behind it: it ends where the money ends.

Legend items, in segment order, each a colour dot, a label and a value:

- `Spent Kc6,157` — always.
- `Kc1,400 over the limit` (coral) — when spent exceeds the limit.
- `Small purchases Kc7,299 - 32% of limit`; when the reserve is used up, a dotless
  `Small purchases reserve used up` instead.
- `Shops Kc11,544 = 14.3 x Kc810 - one every 1.8 days`.
- `Remaining Kc2,550 ~ 9 x Kc280 - from 34 past purchases` (typical purchase).
- `Remaining Kc18,843` (plain).

### Forecast row

Shown when `trend != null`. Segments: spent (teal, coral beyond the limit), then the
further spending projected at last period's rate — soft teal up to the limit, hatched
coral beyond it. This bar has a track, so room left under the limit is visible.

Legend, one line:
`At last period's pace, Kc1,026 / day -> Kc32,825 - Kc7,825 over budget` (the last
part coral), or `... -> Kc23,280 - Kc1,720 under the limit` (calm green) when on track.

### Headline figures

| Context | First | Second |
|---|---|---|
| Basket advice | `Kc810` safe per shop / usual shop Kc1,480 | `Kc725` per day left |
| Typical purchase | `Kc150` per day left | `Kc280` typical purchase / one every 2 days |
| Neither, period running | `Kc725` per day left | — |
| Limit already exceeded, period running | `Kc0` per day left, coral / Kc1,400 over the limit | — |
| Period finished | `Kc890` averaged per day, coral when over pace / Kc806 / day planned | — |

### The eight states that were approved

| # | Data | What shows |
|---|---|---|
| 1 | Basket, trend over the limit | two figures; spent, reserve, sliced shops; forecast with hatched overshoot |
| 2 | Early in the period, trend under the limit | as 1; forecast stops short of the limit mark, which sits at the right edge |
| 3 | Reserve used up | spent and sliced shops only; "reserve used up" in the legend |
| 4 | No threshold, typical purchase | per day first, typical purchase second; remaining cut into typical purchases |
| 5 | First period, no history | one figure, one bar; no forecast row |
| 6 | Limit exceeded, period running | `Kc0` per day in coral; solid coral over-limit segment; forecast |
| 7 | Period finished | averaged per day against planned; one bar; no forecast row |
| 8 | Narrow screen, 540 px | figures in a row above the scale card; legend wraps |

Local mock-up of all eight (not in the repository):
`.superpowers/brainstorm/4120018-1797031703/content/b-states-v2.html`.

### Where each of today's figures goes

| Today's text | On the scale |
|---|---|
| `Kc810 safe per shop - Kc725 / day left` | headline figures |
| `Reserved for small purchases: Kc7,299 (32% historically)` | reserve segment and legend; "historically" in a tooltip |
| `Left for shops: Kc11,544 across 14.3 shops, one every 1.8 days` | shops segment and legend |
| `Usual shop Kc1,480, from the last 3 periods` | under the first figure; "last 3 periods" in a tooltip |
| `A typical purchase is ...` | second figure and the Remaining legend item |
| `Averaging ... / day last period - projected ..., ... over budget` | forecast row |
| `Averaged ... / day of ... / day planned` | first figure, finished period |

## Calls made by the designer

These were not asked for in so many words; they were shown in the mock-ups and approved.

- Labels are a wrapping legend under each bar, not captions over the segments, so a
  narrow segment cannot break them.
- The limit is a solid mark on each bar, not a line through the whole card, so it
  never crosses legend text.
- A category without a threshold gets its remaining budget cut into typical purchases,
  the same visual language as shops.
- A first period shows no hint that more will appear later.
- "From the last 3 periods" and "historically" move to tooltips.
- When on track, the forecast states how far under the limit it lands (a new derived
  figure, `limit - projectedTotal`); today's text says only "within budget".

Not shown in the mock-ups, decided here:

- Slices are not drawn when there would be more than 30 of them or a slice would be
  under 6 px wide; the segment is then uncut and the legend still gives the count.
- A daily-allowance category with a limit of zero shows the headline figures and no
  scale card: there is no axis to draw against.
- Below 760 px of screen width the figures move above the card (state 8): the same
  `categoryStackBreakpoint` that stacks the lists, so both switch together.

## Where the code goes

- `lib/src/logic/budget_scale.dart` (new) — a pure function from `CategoryStats` to a
  `BudgetScale`: the axis maximum, the limit's position, both rows' segments with
  amounts and slice counts, and the small derived figures the legend needs (amount
  over the limit, amount under it in the forecast, typical purchases affordable).
  Per `AGENTS.md`, no such maths in a view or a widget.
- `lib/src/components/category_budget_scale.dart` (new) — the widget. Takes the stats,
  the currency and whether the screen is stacked; asks `budgetScaleFor` for the scale;
  reads no provider.
- `lib/src/views/category_detail_view.dart` — `_buildDailyAllowanceRow` and
  `_cadenceSentence` go; the header gains the second row.
- No colour is added to `AppTheme`: every colour comes from the `ColorScheme`, the
  reserve being `onSurfaceVariant` at 45 % opacity, which holds in both themes.
- Tests — the scale function per state; the widget per state; the two existing widget
  tests that read the old text (`category_detail_pace_test.dart`,
  `category_detail_narrow_test.dart`) follow the new one.
- `doc/08_design_guidelines.md` gains the component; `CHANGELOG.md` gets a Changed line.

## Left to the builder

Exact sizes and paddings, how the hatch and the slices are painted, tooltip wording,
`Semantics` for the bars, and the smallest width a non-zero segment may have.
