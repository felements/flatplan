import 'package:intl/intl.dart';

import '../models/models.dart';
import 'limit_breaches.dart';
import 'period_extensions.dart';
import 'period_stats.dart';

/// How far ahead (in days) an unpaid planned expense counts as "upcoming".
const int upcomingWindowDays = 14;

/// Renders a human/LLM-readable Markdown snapshot of the current period.
///
/// Pure function: all inputs, including [now], are passed in so the output
/// is fully deterministic and testable. Contains only facts and figures —
/// AI prompt instructions live in the downstream consumer, not here.
String formatCurrentPeriodStatsMarkdown({
  required Period period,
  required PeriodStats stats,
  required DateTime endDate,
  required DateTime now,
  String? sourceFileName,

  /// The periods before [period], newest first, for the "beyond limits"
  /// history: how the overshoots moved over recent periods.
  List<PastPeriodStats> previousPeriods = const [],
}) {
  final money = NumberFormat('#,##0.##');
  final dateFmt = DateFormat('yyyy-MM-dd');
  final dateTimeFmt = DateFormat('yyyy-MM-dd HH:mm');

  final totalDays = endDate.difference(period.startDate).inDays + 1;
  var dayNumber = now.difference(period.startDate).inDays + 1;
  if (dayNumber < 1) dayNumber = 1;
  if (dayNumber > totalDays) dayNumber = totalDays;
  final daysRemaining = totalDays - dayNumber;

  final timePct = (dayNumber / totalDays * 100).round();
  final spentPct = stats.totalBudget > 0
      ? (stats.totalSpent / stats.totalBudget * 100).round()
      : 0;
  final avgDaily = stats.totalSpent / dayNumber;
  final projected = avgDaily * totalDays;

  final buffer = StringBuffer()
    ..writeln('# Budget Stats — ${period.name}')
    ..writeln()
    ..writeln('## Meta')
    ..writeln(
      '- Period: ${period.name} '
      '(${dateFmt.format(period.startDate)} → ${dateFmt.format(endDate)})',
    );
  if (sourceFileName != null) {
    buffer.writeln('- Source: $sourceFileName');
  }
  buffer
    ..writeln(
      '- Today: ${dateFmt.format(now)} '
      '(day $dayNumber of $totalDays, $daysRemaining days remaining)',
    )
    ..writeln('- Generated: ${dateTimeFmt.format(now)}')
    ..writeln('- Currency: ${period.baseCurrency}')
    ..writeln()
    ..writeln('## Pacing')
    ..writeln('- Time elapsed: $timePct% ($dayNumber / $totalDays days)')
    ..writeln(
      '- Budget spent: $spentPct% (${money.format(stats.totalSpent)} '
      '/ ${money.format(stats.totalBudget)} total budget)',
    )
    ..writeln('- Average daily spend so far: ${money.format(avgDaily)} / day')
    ..writeln(
      '- Projected total at this rate: ${money.format(projected)} '
      '(vs. budget ${money.format(stats.totalBudget)})',
    )
    ..writeln(
      '- Free money remaining: ${money.format(stats.remainingFreeBalance)}',
    )
    ..writeln(
      '- Income: ${money.format(stats.totalIncome)} planned '
      '/ ${money.format(stats.totalFactIncome)} actual',
    )
    ..writeln()
    ..writeln('## Categories (sorted by budget heat, highest first)')
    ..writeln(
      '| Category | Type | Daily Allow. | Budget | Spent '
      '| Remaining | Heat | Over? |',
    )
    ..writeln('|---|---|---|---|---|---|---|---|');

  for (final c in stats.categoryStats) {
    final dailyAllow = !c.isDailyAllowance
        ? 'no'
        : c.dailyAllowanceAmount != null
        ? 'yes (${money.format(c.dailyAllowanceAmount)}/day left)'
        : 'yes';
    buffer.writeln(
      '| ${c.name} | ${_typeLabel(c.type)} | $dailyAllow '
      '| ${money.format(c.limit)} | ${money.format(c.totalSpent)} '
      '| ${money.format(c.remaining)} | ${(c.heatPercentage * 100).round()}% '
      '| ${_overLabel(c)} |',
    );
  }

  buffer
    ..writeln()
    ..writeln('## Beyond limits');
  _writeBreaches(buffer, limitBreachesOf(stats), level: '###', money: money);

  buffer.writeln();
  if (previousPeriods.isEmpty) {
    buffer
      ..writeln('## Beyond limits — previous periods')
      ..writeln('None — no earlier periods.');
  } else {
    buffer.writeln(
      previousPeriods.length == 1
          ? '## Beyond limits — previous period'
          : '## Beyond limits — previous ${previousPeriods.length} periods',
    );
    for (final past in previousPeriods) {
      buffer.writeln(
        '### ${past.period.name} '
        '(${dateFmt.format(past.period.startDate)} '
        '→ ${dateFmt.format(past.endDate)})',
      );
      // A period nobody tracked would otherwise print "None." twice and
      // read as a month within its limits, faking an improving trend.
      if (past.stats.totalSpent == 0 && past.stats.totalFactIncome == 0) {
        buffer.writeln('Nothing recorded in this period.');
        continue;
      }
      _writeBreaches(
        buffer,
        limitBreachesOf(past.stats),
        level: '####',
        money: money,
      );
    }
  }

  final withInsights = stats.categoryStats
      .where((c) => c.trend != null || c.basket != null || c.typical != null)
      .toList();

  if (withInsights.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln('## Daily allowance insights');

    for (final c in withInsights) {
      buffer
        ..writeln()
        ..writeln('### ${c.name}');

      final basket = c.basket;
      if (basket != null) {
        final spacing = basket.stats.tripSpacingDays;
        final cadence = spacing == 1
            ? 'one every day'
            : 'one every ${money.format(spacing)} days';
        buffer
          ..writeln(
            // One decimal rather than a rounded count, so safe-per-shop
            // reconciles against the budget left: the figure is that
            // budget divided by the unrounded trips left.
            '- Safe per shop: ${money.format(basket.safeBasket)} '
            '(${basket.tripsLeft.toStringAsFixed(1)} shops left, $cadence)',
          )
          ..writeln(
            '- Reserved for small purchases: '
            '${money.format(basket.snackReserve)} '
            '(${(basket.stats.snackShare * 100).round()}% of the budget '
            'historically goes on them)',
          )
          ..writeln(
            '- Left for shops: ${money.format(basket.basketBudget)}; '
            'usual shop is ${money.format(basket.stats.usualBasket)} '
            '(from ${basket.stats.periodsUsed} previous periods)',
          );
      }

      final typical = c.typical;
      if (typical != null) {
        buffer.writeln(
          '- Typical purchase: ${money.format(typical.amount)}; '
          'the budget left affords one every '
          '${typical.everyDays == 1 ? 'day' : '${typical.everyDays} days'} '
          '(from ${typical.purchasesUsed} past purchases)',
        );
      }

      final trend = c.trend;
      if (trend != null) {
        buffer.writeln(
          '- Recent rate: ${money.format(trend.recentDailyRate)} / day '
          'last period, projected ${money.format(trend.projectedTotal)} '
          'this period'
          '${trend.isOverProjected ? ' — over budget by ${money.format(trend.overshoot)}' : ' — within budget'}',
        );
      }
    }
  }

  buffer
    ..writeln()
    ..writeln(
      '## Planned Expenses — Overdue & Upcoming '
      '(next $upcomingWindowDays days)',
    );

  final rows = <({DateTime due, String line})>[];
  for (final category in period.categories) {
    for (final exp in category.plannedExpenses) {
      if (exp.isCompleted) continue;
      final due = resolveDueDate(
        exp.dueDate,
        now: now,
        periodStart: period.startDate,
      );
      // Same overdue rule as periodStats: a full day of grace after the due
      // date before it flags as overdue.
      final isOverdue = now.isAfter(due.add(const Duration(days: 1)));
      final isUpcoming =
          !isOverdue &&
          !due.isAfter(now.add(const Duration(days: upcomingWindowDays)));
      if (!isOverdue && !isUpcoming) continue;
      rows.add((
        due: due,
        line:
            '| ${category.name} | ${exp.description} '
            '| ${money.format(exp.amount)} | ${dateFmt.format(due)} '
            '| ${isOverdue ? 'overdue' : 'pending'} |',
      ));
    }
  }
  rows.sort((a, b) => a.due.compareTo(b.due));

  if (rows.isEmpty) {
    buffer.writeln('None.');
  } else {
    buffer
      ..writeln('| Category | Description | Amount | Due | Status |')
      ..writeln('|---|---|---|---|---|');
    for (final row in rows) {
      buffer.writeln(row.line);
    }
  }

  final expenseCategories = stats.categoryStats
      .where((c) => c.type != CategoryType.income)
      .toList();
  final overCount = expenseCategories.where((c) => c.isOverBudget).length;

  buffer
    ..writeln()
    ..writeln('## Summary Totals')
    ..writeln(
      '- Mandatory: ${money.format(stats.totalMandatoryBudget)} budget '
      '/ ${money.format(stats.totalMandatorySpent)} spent',
    )
    ..writeln(
      '- Optional: ${money.format(stats.totalOptionalBudget)} budget '
      '/ ${money.format(stats.totalOptionalSpent)} spent',
    )
    ..writeln(
      '- Categories over budget: $overCount of ${expenseCategories.length}',
    )
    ..writeln('- Over budget by: ${money.format(stats.totalOverspent)}');

  return buffer.toString();
}

/// The "Over?" column. An income category past its plan brought in more
/// than expected, which is good news, not a "yes" to worry about.
String _overLabel(CategoryStats c) => !c.isOverBudget
    ? 'no'
    : c.type == CategoryType.income
    ? 'extra'
    : 'yes';

/// One period's overspent and extra-income lists, under headings of
/// [level] (`###` for the current period, `####` inside a past one).
void _writeBreaches(
  StringBuffer buffer,
  LimitBreaches breaches, {
  required String level,
  required NumberFormat money,
}) {
  final percent = NumberFormat('#,##0');

  String share(LimitBreach b) {
    final excessShare = b.excessShare;
    return excessShare == null
        ? ''
        : ' (+${percent.format(excessShare * 100)}%)';
  }

  String heading(
    String title,
    List<LimitBreach> list,
    double total,
    String word,
  ) {
    if (list.isEmpty) return '$level $title';
    final count = list.length == 1 ? '1 category' : '${list.length} categories';
    return '$level $title — $count, ${money.format(total)} $word in total';
  }

  buffer.writeln(
    heading(
      'Overspent (negative)',
      breaches.overspent,
      breaches.overspentTotal,
      'over',
    ),
  );
  if (breaches.overspent.isEmpty) buffer.writeln('None.');
  for (final b in breaches.overspent) {
    final against = b.limit > 0
        ? 'of ${money.format(b.limit)}'
        : 'with no budget';
    buffer.writeln(
      '- ${b.name} (${_typeLabel(b.type)}): spent ${money.format(b.actual)} '
      '$against — over by ${money.format(b.excess)}${share(b)}',
    );
  }

  buffer.writeln(
    heading(
      'Income above plan (positive)',
      breaches.extraIncome,
      breaches.extraIncomeTotal,
      'extra',
    ),
  );
  if (breaches.extraIncome.isEmpty) buffer.writeln('None.');
  for (final b in breaches.extraIncome) {
    final against = b.limit > 0
        ? 'of ${money.format(b.limit)} planned'
        : 'with nothing planned';
    buffer.writeln(
      '- ${b.name}: received ${money.format(b.actual)} '
      '$against — extra ${money.format(b.excess)}${share(b)}',
    );
  }
}

String _typeLabel(CategoryType type) => switch (type) {
  CategoryType.mandatoryExpense => 'Mandatory',
  CategoryType.optionalExpense => 'Optional',
  CategoryType.income => 'Income',
};
