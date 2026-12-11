import 'package:flatplan/src/logic/basket_insight.dart';
import 'package:flatplan/src/logic/period_stats.dart';
import 'package:flatplan/src/logic/period_stats_markdown.dart';
import 'package:flatplan/src/logic/spending_trend.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

Period _period({List<Category> categories = const []}) => Period(
  id: 'feb26',
  name: 'February 2026',
  startDate: DateTime(2026, 2, 1),
  baseCurrency: 'EUR',
  lastModified: DateTime(2026, 2, 25),
  categories: categories,
);

CategoryStats _catStats({
  required String id,
  required String name,
  CategoryType type = CategoryType.optionalExpense,
  double limit = 100,
  double spent = 0,
  bool isDailyAllowance = false,
  double? dailyAllowanceAmount,
  SpendingTrend? trend,
  BasketAdvice? basket,
}) => CategoryStats(
  categoryId: id,
  name: name,
  type: type,
  limit: limit,
  totalSpent: spent,
  totalPlanned: 0,
  remaining: limit - spent,
  heatPercentage: limit > 0 ? spent / limit : 0,
  isOverBudget: spent > limit,
  isDailyAllowance: isDailyAllowance,
  dailyAllowanceAmount: dailyAllowanceAmount,
  trend: trend,
  basket: basket,
);

PeriodStats _stats(List<CategoryStats> categoryStats) => PeriodStats(
  totalMandatoryBudget: 1200,
  totalMandatorySpent: 500,
  totalOptionalBudget: 700,
  totalOptionalSpent: 650,
  totalBudget: 1900,
  totalSpent: 1150,
  overallRemaining: 750,
  remainingFreeBalance: -50,
  totalIncome: 3500,
  totalFactIncome: 2000,
  totalOverspent: 0,
  overBudgetCount: 0,
  categoryStats: categoryStats,
);

void main() {
  // Day 25 of a 28-day period (endDate 2026-02-28).
  final now = DateTime(2026, 2, 25, 14, 32);
  final endDate = DateTime(2026, 2, 28);

  test('renders meta and pacing sections', () {
    final md = formatCurrentPeriodStatsMarkdown(
      period: _period(),
      stats: _stats([]),
      endDate: endDate,
      now: now,
    );

    expect(md, contains('# Budget Stats — February 2026'));
    expect(md, contains('- Period: February 2026 (2026-02-01 → 2026-02-28)'));
    expect(md, contains('- Today: 2026-02-25 (day 25 of 28, 3 days remaining)'));
    expect(md, contains('- Generated: 2026-02-25 14:32'));
    expect(md, contains('- Currency: EUR'));
    expect(md, contains('- Time elapsed: 89% (25 / 28 days)'));
    // 1150 / 1900 = 60.5% → rounds to 61%
    expect(md, contains('- Budget spent: 61% (1,150 / 1,900 total budget)'));
    expect(md, contains('- Average daily spend so far: 46 / day')); // 1150/25
    expect(md, contains('- Projected total at this rate: 1,288 (vs. budget 1,900)'));
    expect(md, contains('- Free money remaining: -50'));
    expect(md, contains('- Income: 3,500 planned / 2,000 actual'));
  });

  test('includes Source line in Meta when sourceFileName is given', () {
    final md = formatCurrentPeriodStatsMarkdown(
      period: _period(),
      stats: _stats([]),
      endDate: endDate,
      now: now,
      sourceFileName: '2026-02-february_2026.yaml',
    );

    expect(md, contains('- Source: 2026-02-february_2026.yaml'));
    // Placed right after the Period line, before Today.
    expect(md.indexOf('- Period:'), lessThan(md.indexOf('- Source:')));
    expect(md.indexOf('- Source:'), lessThan(md.indexOf('- Today:')));
  });

  test('omits Source line when sourceFileName is null', () {
    final md = formatCurrentPeriodStatsMarkdown(
      period: _period(),
      stats: _stats([]),
      endDate: endDate,
      now: now,
    );

    expect(md, isNot(contains('- Source:')));
  });

  test('renders category rows in given order with type and heat', () {
    final md = formatCurrentPeriodStatsMarkdown(
      period: _period(),
      stats: _stats([
        _catStats(
          id: 'home',
          name: 'Home',
          limit: 500,
          spent: 750,
          type: CategoryType.mandatoryExpense,
        ),
        _catStats(
          id: 'fun',
          name: 'Fun',
          limit: 200,
          spent: 50,
          isDailyAllowance: true,
          dailyAllowanceAmount: 50,
        ),
        _catStats(
          id: 'groceries',
          name: 'Groceries',
          limit: 5000,
          spent: 3200,
          isDailyAllowance: true,
          dailyAllowanceAmount: 600,
        ),
      ]),
      endDate: endDate,
      now: now,
    );

    expect(md, contains('| Home | Mandatory | no | 500 | 750 | -250 | 150% | yes |'));
    expect(md, contains('| Fun | Optional | yes (50/day left) | 200 | 50 | 150 | 25% | no |'));
    expect(
      md,
      contains(
        '| Groceries | Optional | yes (600/day left) '
        '| 5,000 | 3,200 | 1,800 | 64% | no |',
      ),
    );
    // Order preserved (already heat-sorted upstream).
    expect(md.indexOf('| Home |'), lessThan(md.indexOf('| Fun |')));
  });

  test('planned expenses table: overdue, upcoming, and filtering', () {
    final period = _period(categories: [
      Category(
        id: 'loans',
        name: 'Loans',
        type: CategoryType.mandatoryExpense,
        plannedExpenses: [
          // Overdue: due 2026-02-20, now is the 25th.
          PlannedExpense(
            id: 'p1',
            description: 'Mortgage',
            amount: 40158,
            dueDate: DueDate.exact(date: DateTime(2026, 2, 20)),
          ),
          // Upcoming within 14 days.
          const PlannedExpense(
            id: 'p2',
            description: 'Phone bill',
            amount: 650,
            dueDate: DueDate.dayOfMonth(day: 27),
          ),
          // Completed — excluded.
          PlannedExpense(
            id: 'p3',
            description: 'Paid already',
            amount: 10,
            isCompleted: true,
            dueDate: DueDate.exact(date: DateTime(2026, 2, 26)),
          ),
          // Beyond the 14-day window — excluded.
          PlannedExpense(
            id: 'p4',
            description: 'Far future',
            amount: 99,
            dueDate: DueDate.exact(date: DateTime(2026, 3, 20)),
          ),
        ],
      ),
    ]);

    final md = formatCurrentPeriodStatsMarkdown(
      period: period,
      stats: _stats([]),
      endDate: endDate,
      now: now,
    );

    expect(md, contains('| Loans | Mortgage | 40,158 | 2026-02-20 | overdue |'));
    expect(md, contains('| Loans | Phone bill | 650 | 2026-02-27 | pending |'));
    expect(md, isNot(contains('Paid already')));
    expect(md, isNot(contains('Far future')));
    // Sorted by due date: overdue Mortgage before pending Phone bill.
    expect(md.indexOf('Mortgage'), lessThan(md.indexOf('Phone bill')));
  });

  test('planned expenses section prints None. when nothing qualifies', () {
    final md = formatCurrentPeriodStatsMarkdown(
      period: _period(),
      stats: _stats([]),
      endDate: endDate,
      now: now,
    );
    expect(md, contains('## Planned Expenses — Overdue & Upcoming (next 14 days)\nNone.'));
  });

  test('summary totals count only expense categories', () {
    final md = formatCurrentPeriodStatsMarkdown(
      period: _period(),
      stats: _stats([
        _catStats(id: 'a', name: 'A', limit: 100, spent: 150),
        _catStats(id: 'b', name: 'B', limit: 100, spent: 10),
        _catStats(
          id: 'sal',
          name: 'Salary',
          type: CategoryType.income,
          limit: 3500,
          spent: 4000, // "over" for income means extra — must not count
        ),
      ]),
      endDate: endDate,
      now: now,
    );

    expect(md, contains('- Mandatory: 1,200 budget / 500 spent'));
    expect(md, contains('- Optional: 700 budget / 650 spent'));
    expect(md, contains('- Categories over budget: 1 of 2'));
  });

  test('summary totals state how far the period is over budget', () {
    final md = formatCurrentPeriodStatsMarkdown(
      period: _period(),
      stats: _stats([
        _catStats(id: 'a', name: 'A', limit: 100, spent: 150),
      ]).copyWith(totalOverspent: 50, overBudgetCount: 1),
      endDate: endDate,
      now: now,
    );

    expect(md, contains('- Over budget by: 50'));
  });

  test('clamps day number when now is outside the period range', () {
    final md = formatCurrentPeriodStatsMarkdown(
      period: _period(),
      stats: _stats([]),
      endDate: endDate,
      now: DateTime(2026, 3, 10), // after the period ended
    );
    expect(md, contains('(day 28 of 28, 0 days remaining)'));
  });

  test('clamps day number when now is before the period range', () {
    final md = formatCurrentPeriodStatsMarkdown(
      period: _period(),
      stats: _stats([]),
      endDate: endDate,
      now: DateTime(2026, 1, 20), // before the period started
    );
    expect(md, contains('(day 1 of 28, 27 days remaining)'));
  });

  test('renders the trend and basket insights for a daily allowance', () {
    final markdown = formatCurrentPeriodStatsMarkdown(
      period: _period(),
      stats: _stats([
        _catStats(
          id: 'groceries',
          name: 'Groceries',
          isDailyAllowance: true,
          dailyAllowanceAmount: 400,
          trend: const SpendingTrend(
            recentDailyRate: 520,
            projectedTotal: 12400,
            overshoot: 2400,
          ),
          basket: const BasketAdvice(
            snackReserve: 2500,
            basketBudget: 5500,
            tripsLeft: 10,
            safeBasket: 550,
            stats: BasketStats(
              snackShare: 0.3,
              tripSpacingDays: 2,
              usualBasket: 600,
              periodsUsed: 3,
            ),
          ),
        ),
      ]),
      endDate: DateTime(2026, 2, 28),
      now: DateTime(2026, 2, 8),
    );

    expect(markdown, contains('### Groceries'));
    expect(markdown, contains('Safe per shop: 550'));
    // The breakdown has to reconcile by hand: 5,500 over 10.0 shops is
    // the 550 above, which a rounded trip count would not give.
    expect(markdown, contains('(10.0 shops left, one every 2 days)'));
    expect(markdown, contains('Reserved for small purchases: 2,500'));
    expect(markdown, contains('Recent rate: 520 / day'));
    expect(markdown, contains('projected 12,400'));
    expect(markdown, contains('over budget by 2,400'));
  });

  group('beyond limits', () {
    PeriodStats sampleStats() => _stats([
      _catStats(id: 'home', name: 'Home Essentials', limit: 500, spent: 24868),
      _catStats(id: 'family', name: 'Family', limit: 5000, spent: 11800),
      _catStats(id: 'food', name: 'Food', limit: 900, spent: 300),
      _catStats(
        id: 'salary',
        name: 'Salary',
        type: CategoryType.income,
        limit: 3500,
        spent: 4000,
      ),
    ]);

    test('lists overspent and extra income for the current period', () {
      final md = formatCurrentPeriodStatsMarkdown(
        period: _period(),
        stats: sampleStats(),
        endDate: endDate,
        now: now,
      );

      expect(
        md,
        contains(
          '## Beyond limits\n'
          '### Overspent (negative) — 2 categories, 31,168 over in total\n'
          '- Home Essentials (Optional): spent 24,868 of 500 '
          '— over by 24,368 (+4,874%)\n'
          '- Family (Optional): spent 11,800 of 5,000 '
          '— over by 6,800 (+136%)\n'
          '### Income above plan (positive) — 1 category, 500 extra in total\n'
          '- Salary: received 4,000 of 3,500 planned — extra 500 (+14%)\n',
        ),
      );
      expect(md, isNot(contains('- Food')));
      // After the Categories table, before the planned expenses.
      expect(
        md.indexOf('## Categories'),
        lessThan(md.indexOf('## Beyond limits')),
      );
      expect(
        md.indexOf('## Beyond limits'),
        lessThan(md.indexOf('## Planned Expenses')),
      );
    });

    test('prints None. for an empty list', () {
      final md = formatCurrentPeriodStatsMarkdown(
        period: _period(),
        stats: _stats([_catStats(id: 'a', name: 'A', limit: 100, spent: 10)]),
        endDate: endDate,
        now: now,
      );

      expect(md, contains('### Overspent (negative)\nNone.\n'));
      expect(md, contains('### Income above plan (positive)\nNone.\n'));
    });

    test('a zero limit reads as no budget, without a percentage', () {
      final md = formatCurrentPeriodStatsMarkdown(
        period: _period(),
        stats: _stats([
          _catStats(id: 'taxi', name: 'Taxi', limit: 0, spent: 300),
          _catStats(
            id: 'bonus',
            name: 'Bonus',
            type: CategoryType.income,
            limit: 0,
            spent: 500,
          ),
        ]),
        endDate: endDate,
        now: now,
      );

      expect(
        md,
        contains('- Taxi (Optional): spent 300 with no budget — over by 300\n'),
      );
      expect(
        md,
        contains('- Bonus: received 500 with nothing planned — extra 500\n'),
      );
    });

    test('income rows say extra in the Over? column', () {
      final md = formatCurrentPeriodStatsMarkdown(
        period: _period(),
        stats: sampleStats(),
        endDate: endDate,
        now: now,
      );

      expect(
        md,
        contains('| Salary | Income | no | 3,500 | 4,000 | -500 | 114% | extra |'),
      );
      expect(md, contains('| Family | Optional | no | 5,000 | 11,800 | -6,800 | 236% | yes |'));
    });

    test('previous periods render the same block, newest first', () {
      PastPeriodStats past(String name, DateTime start, DateTime end,
              List<CategoryStats> categories) =>
          (
            period: Period(
              id: name,
              name: name,
              startDate: start,
              baseCurrency: 'EUR',
              lastModified: start,
            ),
            endDate: end,
            stats: _stats(categories),
          );

      final md = formatCurrentPeriodStatsMarkdown(
        period: _period(),
        stats: sampleStats(),
        endDate: endDate,
        now: now,
        previousPeriods: [
          past('January 2026', DateTime(2026, 1, 1), DateTime(2026, 1, 31), [
            _catStats(id: 'family', name: 'Family', limit: 5000, spent: 6200),
          ]),
          past('December 2025', DateTime(2025, 12, 1), DateTime(2025, 12, 31),
              [
            _catStats(
              id: 'salary',
              name: 'Salary',
              type: CategoryType.income,
              limit: 3500,
              spent: 3600,
            ),
          ]),
        ],
      );

      expect(
        md,
        contains(
          '## Beyond limits — previous 2 periods\n'
          '### January 2026 (2026-01-01 → 2026-01-31)\n'
          '#### Overspent (negative) — 1 category, 1,200 over in total\n'
          '- Family (Optional): spent 6,200 of 5,000 — over by 1,200 (+24%)\n'
          '#### Income above plan (positive)\n'
          'None.\n'
          '### December 2025 (2025-12-01 → 2025-12-31)\n'
          '#### Overspent (negative)\n'
          'None.\n'
          '#### Income above plan (positive) — 1 category, 100 extra in total\n'
          '- Salary: received 3,600 of 3,500 planned — extra 100 (+3%)\n',
        ),
      );
      expect(
        md.indexOf('## Beyond limits\n'),
        lessThan(md.indexOf('## Beyond limits — previous')),
      );
      expect(
        md.indexOf('## Beyond limits — previous'),
        lessThan(md.indexOf('## Planned Expenses')),
      );
    });

    test('a previous period with nothing recorded does not read as clean',
        () {
      // Budgeted but never tracked: "None." under both headings would tell
      // the reader that month stayed within its limits.
      final untracked = _stats([
        _catStats(id: 'fun', name: 'Fun', limit: 200, spent: 0),
      ]).copyWith(totalSpent: 0, totalFactIncome: 0);

      final md = formatCurrentPeriodStatsMarkdown(
        period: _period(),
        stats: sampleStats(),
        endDate: endDate,
        now: now,
        previousPeriods: [
          (
            period: Period(
              id: 'nov',
              name: 'November 2025',
              startDate: DateTime(2025, 11, 1),
              baseCurrency: 'EUR',
              lastModified: DateTime(2025, 11, 1),
            ),
            endDate: DateTime(2025, 11, 30),
            stats: untracked,
          ),
        ],
      );

      expect(
        md,
        contains(
          '### November 2025 (2025-11-01 → 2025-11-30)\n'
          'Nothing recorded in this period.\n',
        ),
      );
    });

    test('one previous period is named in the singular', () {
      final md = formatCurrentPeriodStatsMarkdown(
        period: _period(),
        stats: sampleStats(),
        endDate: endDate,
        now: now,
        previousPeriods: [
          (
            period: Period(
              id: 'jan',
              name: 'January 2026',
              startDate: DateTime(2026, 1, 1),
              baseCurrency: 'EUR',
              lastModified: DateTime(2026, 1, 1),
            ),
            endDate: DateTime(2026, 1, 31),
            stats: _stats([]),
          ),
        ],
      );

      expect(md, contains('## Beyond limits — previous period\n'));
    });

    test('no previous periods says so', () {
      final md = formatCurrentPeriodStatsMarkdown(
        period: _period(),
        stats: sampleStats(),
        endDate: endDate,
        now: now,
      );

      expect(
        md,
        contains(
          '## Beyond limits — previous periods\nNone — no earlier periods.\n',
        ),
      );
    });
  });
}
