# Categories Beyond Their Limits in `current_stats.md` Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** List, by name, the expense categories over their limit and the income categories above plan, for the current period and each of the three before it.

**Architecture:** A pure `limitBreachesOf(PeriodStats)` in `lib/src/logic/` turns the stats every screen already uses into two sorted lists. The sync provider hands the markdown renderer the preceding periods' stats, computed by the same `periodStatsFor`; the renderer prints the lists.

**Tech Stack:** Dart / Flutter, Riverpod 3, `intl` `NumberFormat`, `flutter_test`.

**Spec:** `docs/superpowers/specs/2026-12-11-stats-md-limit-breaches-design.md`

## Global Constraints

- Over = `CategoryStats.isOverBudget` (spent > effective limit). No second copy of that maths (`AGENTS.md` §4).
- Money as `NumberFormat('#,##0.##')`, percentages as `NumberFormat('#,##0')` with a leading `+`.
- Empty list → `None.`; zero limit → `with no budget` (expense) / `with nothing planned` (income), no percentage.
- Each list sorted by excess, largest first, ties by name.
- `CHANGELOG.md` gets an `### Added` line under `## [Unreleased]`.

## Review Focus

- A category spent with a zero limit (unbudgeted): no `+Infinity%`, no "of 0" → covered in Task 1 (`excessShare` null) and Task 3 (render).
- Two categories with the same overshoot: order must be deterministic → Task 1 tie test.
- Only one or zero earlier periods: show what exists; zero says so → Task 2 and Task 3.
- An income category in the table's "Over?" column must not read as a problem → Task 3.
- Future periods after the current one must not leak into "previous" → Task 2.

---

### Task 1: `limitBreachesOf`

**Files:**
- Create: `lib/src/logic/limit_breaches.dart`
- Test: `test/limit_breaches_test.dart`

**Interfaces:**
- Produces:
  - `class LimitBreach { const LimitBreach({required String name, required CategoryType type, required double limit, required double actual}); double get excess; double? get excessShare; }` — `excessShare` is `excess / limit`, null when `limit <= 0`.
  - `class LimitBreaches { const LimitBreaches({required List<LimitBreach> overspent, required List<LimitBreach> extraIncome}); bool get isEmpty; }`
  - `LimitBreaches limitBreachesOf(PeriodStats stats)`

- [ ] **Step 1: Write the failing tests**
  - `overspent lists expense categories over their limit, largest first`: A (limit 100, spent 150), B (limit 100, spent 400), C (limit 100, spent 10) → `overspent.map(name) == ['B', 'A']`, `B.excess == 300`, `B.excessShare == 3.0`.
  - `extraIncome lists income categories above plan`: Salary (income, limit 3500, spent 4000), Bonus (income, limit 1000, spent 200) → `extraIncome.map(name) == ['Salary']`, `excess == 500`; Salary absent from `overspent`.
  - `zero limit has no share`: expense limit 0 spent 300 → `excessShare == null`, `excess == 300`.
  - `ties are ordered by name`: Zed and Abe both over by 50 → `['Abe', 'Zed']`.
  - `nothing beyond limits is empty`: → `isEmpty`.
- [ ] **Step 2: Run** `flutter test test/limit_breaches_test.dart` — expect FAIL (file missing).
- [ ] **Step 3: Implement** in `lib/src/logic/limit_breaches.dart` from `stats.categoryStats`, `actual = totalSpent`.
- [ ] **Step 4: Run** the same command — expect PASS.
- [ ] **Step 5: Commit** `feat: derive the categories beyond their limits`.

### Task 2: the periods before the current one

**Files:**
- Modify: `lib/src/logic/period_extensions.dart` (after `effectiveEndDate`)
- Modify: `lib/src/logic/period_stats.dart` (after `periodStatsFor`)
- Test: `test/preceding_period_stats_test.dart`

**Interfaces:**
- Produces:
  - `List<Period> periodsBefore(Period period, List<Period> allPeriods, {required int count})` — periods whose `startDate` is before `period.startDate`, newest first, at most `count`.
  - `typedef PastPeriodStats = ({Period period, DateTime endDate, PeriodStats stats});`
  - `List<PastPeriodStats> precedingPeriodStats({required Period period, required List<Period> allPeriods, required DateTime now, int count = 3})`

- [ ] **Step 1: Write the failing tests**
  - `periodsBefore returns the newest earlier periods first`: five monthly periods Jan–May given unsorted, current = May, count 3 → ids `[apr, mar, feb]`.
  - `periodsBefore ignores later periods and returns fewer when history is short`: current = Feb → `[jan]`; current = Jan → `[]`.
  - `precedingPeriodStats pairs each period with its end date and stats`: current = Mar; result for Feb has `endDate == DateTime(2026, 2, 28)` and `stats.overBudgetCount` matching a Feb category over its limit.
- [ ] **Step 2: Run** `flutter test test/preceding_period_stats_test.dart` — expect FAIL.
- [ ] **Step 3: Implement** both; `precedingPeriodStats` maps `periodsBefore` through `effectiveEndDate` and `periodStatsFor`.
- [ ] **Step 4: Run** — expect PASS.
- [ ] **Step 5: Commit** `feat: stats for the periods before the current one`.

### Task 3: render the blocks

**Files:**
- Modify: `lib/src/logic/period_stats_markdown.dart`
- Test: `test/period_stats_markdown_test.dart`

**Interfaces:**
- Consumes: `limitBreachesOf`, `LimitBreach`, `PastPeriodStats`.
- Produces: `formatCurrentPeriodStatsMarkdown({..., List<PastPeriodStats> previousPeriods = const []})`.

Exact copy (the spec's sample):

```
## Beyond limits
### Overspent (negative) — 2 categories, 31,168 over in total
- Home Essentials (Optional): spent 24,868 of 500 — over by 24,368 (+4,874%)
### Income above plan (positive) — 1 category, 500 extra in total
- Salary: received 4,000 of 3,500 planned — extra 500 (+14%)

## Beyond limits — previous 3 periods
### January 2026 (2026-01-01 → 2026-01-31)
#### Overspent (negative) — 1 category, 1,200 over in total
...
#### Income above plan (positive)
None.
```

Zero-limit lines: `- Taxi (Optional): spent 300 with no budget — over by 300`, `- Bonus: received 500 with nothing planned — extra 500`. No earlier periods: heading `## Beyond limits — previous periods` and the line `None — no earlier periods.` The heading count is `previous N periods` with N the number shown (`previous period` for 1).

- [ ] **Step 1: Write the failing tests**
  - `beyond limits lists overspent and extra income for the current period`: the sample's figures → each sample line present; section sits after the Categories table and before `## Planned Expenses`.
  - `beyond limits prints None. for an empty list`: no breaches → `### Overspent (negative)\nNone.` and `### Income above plan (positive)\nNone.`
  - `zero limit reads as no budget`: the two zero-limit lines above, and no `%` on them.
  - `income rows say extra in the Over? column`: Salary over plan → row ends `| extra |`.
  - `previous periods render the same block, newest first`: two `PastPeriodStats` (Jan, Dec) → `## Beyond limits — previous 2 periods`, `### January 2026 (2026-01-01 → 2026-01-31)` before `### December 2025 (...)`, `#### Overspent (negative) — 1 category, 1,200 over in total`.
  - `no previous periods says so`: default → `None — no earlier periods.`
- [ ] **Step 2: Run** `flutter test test/period_stats_markdown_test.dart` — expect the new tests to FAIL.
- [ ] **Step 3: Implement** with one private helper that writes a period's two lists at a given heading level, used for both the current and the previous periods.
- [ ] **Step 4: Run** — expect PASS (old tests included).
- [ ] **Step 5: Commit** `feat: list the categories beyond their limits in the AI stats file`.

### Task 4: wire the provider, changelog

**Files:**
- Modify: `lib/src/providers/current_period_stats_sync_provider.dart`
- Modify: `CHANGELOG.md`
- Test: `test/current_period_stats_sync_provider_test.dart`

- [ ] **Step 1: Write the failing test** `the stats file lists the previous period's categories over their limit`: save a period starting 40 days ago with Groceries limit 100 spent 250, plus the active period → file contains `## Beyond limits — previous period` and `- Groceries (Mandatory): spent 250 of 100 — over by 150 (+150%)`.
- [ ] **Step 2: Run** — expect FAIL.
- [ ] **Step 3: Implement**: pass `precedingPeriodStats(period: period, allPeriods: allPeriods, now: now)` with the same `now` as the renderer.
- [ ] **Step 4: Run** the file, then `flutter analyze` and the full `flutter test` — expect clean / all green.
- [ ] **Step 5: Changelog + commit** `feat: show the previous periods' limit breaches in the AI stats file`.
