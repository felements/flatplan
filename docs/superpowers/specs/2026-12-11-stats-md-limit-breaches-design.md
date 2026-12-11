# Categories beyond their limits in `current_stats.md` — design

## Intent

`current_stats.md` is read by a person and pasted into an AI prompt. Today it
flags an over-limit category only as `yes` in the table's "Over?" column and
counts them in Summary Totals; nobody reading it gets the list by name, and an
income category that brought in more than planned shows the same `yes`, which
reads as a problem rather than good news.

The user asked for the list of categories that ended beyond their limits,
split into negative (expense overspend) and positive (income above plan), and
the same block for the three previous periods, so the reader can see whether
overspending is getting better or worse.

## Goals

- Name every expense category over its limit, with how far over.
- Name every income category that received more than planned, with how much
  more.
- Repeat that block for each of the three periods before the current one.
- The income rows of the category table say `extra` rather than `yes`.

## Non-goals

- Income below plan and expense underspend: not asked for.
- Matching categories across periods into a matrix: the user asked for the
  same block per period.

## Approaches

1. **Same block per period, figures from `periodStatsFor`** (picked). The
   previous periods' figures come from the same function the dashboard and the
   current period use, so "over" means the same thing everywhere.
2. Sum each previous period's fact expenses against `effectiveLimit` directly.
   Cheaper (no trend / basket work), but it is a second copy of the
   over-budget maths, which `AGENTS.md` rules out after three divergent copies
   already caused a bug.
3. One category × period table of overshoots. Easier to scan for a trend, but
   not what the user asked for, and categories are renamed and re-created
   across periods, so rows would not line up reliably.

## Design

- `lib/src/logic/limit_breaches.dart`: `LimitBreach` (name, type, limit,
  actual, `excess`, `excessShare` — null when the limit is 0) and
  `LimitBreaches` (`overspent`, `extraIncome`), produced by
  `limitBreachesOf(PeriodStats)`. Over = `CategoryStats.isOverBudget`
  (spent > effective limit), the same test the dashboard uses. Each list is
  sorted by excess, largest first, ties by name.
- `periodsBefore(period, allPeriods, count)` in `period_extensions.dart`: the
  periods starting before `period`, newest first.
- `precedingPeriodStats(...)` in `period_stats.dart`: each of those periods
  with its end date and `periodStatsFor` stats.
- `formatCurrentPeriodStatsMarkdown` gains `previousPeriods` (default empty)
  and renders, right after the Categories table:

```markdown
## Beyond limits
### Overspent (negative) — 2 categories, 31,168 over in total
- Home Essentials (Optional): spent 24,868 of 500 — over by 24,368 (+4,874%)
- Family (Optional): spent 11,800 of 5,000 — over by 6,800 (+136%)
### Income above plan (positive) — 1 category, 500 extra in total
- Salary: received 4,000 of 3,500 planned — extra 500 (+14%)

## Beyond limits — previous 3 periods
### January 2026 (2026-01-01 → 2026-01-31)
#### Overspent (negative) — 1 category, 1,200 over in total
- Family (Optional): spent 6,200 of 5,000 — over by 1,200 (+24%)
#### Income above plan (positive)
None.
```

- An empty list prints `None.`; a zero limit prints "with no budget" /
  "with nothing planned" and no percentage.
- With no earlier periods the previous-periods section says so rather than
  disappearing, so a reader does not mistake missing history for a clean one.
  For the same reason a previous period with nothing spent or received
  prints `Nothing recorded in this period.` instead of two `None.` lists.
- `currentPeriodStatsSyncProvider` passes the three preceding periods.

## Calls made without the user

- Totals in each subsection heading, so the dynamics read at a glance.
- Fewer than three earlier periods: show the ones that exist.
- The `extra` label in the table's "Over?" column for income rows.
