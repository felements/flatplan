import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../l10n/l10n.dart';
import '../components/error_texts.dart';
import '../components/period_load_warning.dart';
import '../components/stats_line_chart.dart';
import '../components/summary_card.dart';
import '../components/tag_chip.dart';
import '../logic/stats_series.dart';
import '../models/models.dart';
import '../providers/all_periods_provider.dart';
import '../storage/period_repository.dart';

/// The Stats page: pick what to graph in a list and read its per-period
/// totals on a line chart, over all periods or a span of months.
///
/// Clicking a dot lists the payments behind it under the graph.
///
/// Every figure comes from `logic/stats_series.dart`; the view only keeps the
/// selection, the month range, the picked dot and the search text.
class StatsView extends HookConsumerWidget {
  const StatsView({super.key});

  /// The body width from which the list and the graph sit side by side.
  static const _wideFrom = 640.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final monthFormat = context.formats.monthYear();
    final periodsAsync = ref.watch(allPeriodsProvider);
    // Files that could not be read are missing from the chart: say so, as the
    // dashboard does.
    final loadFailures =
        ref.watch(periodLoadFailuresProvider).value ??
        const <PeriodLoadFailure>[];

    final selected = useState<List<StatsSubject>>(const [StatsSubject.all]);
    final range = useState<MonthRange?>(null);
    final query = useState('');
    // The dot whose payments are listed under the graph.
    final point = useState<StatsPoint?>(null);
    // Owned here, not by the list card, so the text survives the card moving
    // when the window crosses [_wideFrom].
    final search = useTextEditingController();

    final today = DateTime.now();
    final months = availableMonths(
      periodsAsync.value ?? const [],
      today: today,
    );
    final rangeLabel = switch (range.value) {
      MonthRange(:final from, :final to) => l10n.statsRangeSpan(
        start: monthFormat.format(from),
        end: monthFormat.format(to),
      ),
      null => l10n.statsAllPeriods,
    };

    Future<void> chooseRange() async {
      final choice = await showDialog<({MonthRange? range})>(
        context: context,
        builder: (_) => _RangeDialog(months: months, range: range.value),
      );
      if (choice == null || !context.mounted) return;
      range.value = choice.range;
      // A period the range leaves out takes its list with it, for good.
      final periods = chartPeriods(
        periodsAsync.value ?? const [],
        today: today,
        range: choice.range,
      );
      if (point.value case final picked?
          when !periods.any((p) => p.id == picked.periodId)) {
        point.value = null;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.show_chart_rounded,
                size: 18,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.statsTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              OutlinedButton(
                key: const ValueKey('stats-range'),
                // Nothing to pick a range from until a period has started.
                onPressed: months.isEmpty ? null : chooseRange,
                child: Text(rangeLabel),
              ),
            ],
          ),
          PeriodLoadBanner(
            failures: loadFailures,
            onViewDetails: () => context.go('/settings'),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: periodsAsync.when(
              // A sync pull re-reads the periods while the page is open: keep
              // showing it, with its scroll position and search focus.
              skipLoadingOnReload: true,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Text(l10n.commonLoadError(detail: errorText(l10n, err))),
              ),
              data: (periods) {
                final chart = buildStatsChart(
                  allPeriods: periods,
                  subjects: selected.value,
                  today: today,
                  range: range.value,
                );
                if (range.value == null && chart.periods.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.statsNoPeriods,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }

                final colors = statsLineColors(chart, colorScheme);
                // The list is built from every period, so a range never
                // shortens it.
                final list = _SubjectList(
                  key: const ValueKey('stats-list-card'),
                  catalog: subjectCatalog(periods),
                  chart: chart,
                  colors: colors,
                  selected: selected.value,
                  query: query.value,
                  search: search,
                  onQueryChanged: (text) => query.value = text,
                  onToggle: (subject) {
                    final next = toggleSubject(selected.value, subject);
                    selected.value = next;
                    // An unticked subject takes its list with it, for good.
                    if (point.value case final picked?
                        when !next.contains(picked.subject)) {
                      point.value = null;
                    }
                  },
                );
                // Null too while a reload has taken the dot's period away.
                final located = switch (point.value) {
                  final picked? => locatePoint(chart, picked),
                  null => null,
                };
                final graph = _GraphCard(
                  key: const ValueKey('stats-graph-card'),
                  chart: chart,
                  colors: colors,
                  selected: located,
                  onPointTap: (line, period) {
                    final picked = pointAt(chart, line, period);
                    point.value = picked == point.value ? null : picked;
                  },
                );
                final payments = located == null
                    ? null
                    : _PaymentsCard(
                        key: const ValueKey('stats-payments-card'),
                        line: chart.lines[located.line],
                        period: chart.periods[located.period],
                        color: colors[located.line],
                        onClose: () => point.value = null,
                      );
                final underList = [
                  graph,
                  if (payments != null) ...[
                    const SizedBox(height: 16),
                    payments,
                  ],
                ];

                return LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= _wideFrom) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(width: 220, child: list),
                          const SizedBox(width: 16),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: underList,
                              ),
                            ),
                          ),
                        ],
                      );
                    }
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: 240, child: list),
                          const SizedBox(height: 16),
                          ...underList,
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A small filled circle, in a line's colour.
class _Dot extends StatelessWidget {
  const _Dot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// The searchable list of subjects to graph, grouped, with a checkbox each.
class _SubjectList extends StatelessWidget {
  const _SubjectList({
    super.key,
    required this.catalog,
    required this.chart,
    required this.colors,
    required this.selected,
    required this.query,
    required this.search,
    required this.onQueryChanged,
    required this.onToggle,
  });

  final SubjectCatalog catalog;
  final StatsChart chart;

  /// The colour of each line of [chart].
  final List<Color> colors;
  final List<StatsSubject> selected;

  /// What the search box holds, to filter the rows by.
  final String query;
  final TextEditingController search;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<StatsSubject> onToggle;

  /// What the list calls [subject]: All is named here, the logic leaves it
  /// without a label.
  static String _label(AppLocalizations l10n, StatsSubject subject) =>
      subject == StatsSubject.all ? l10n.statsSubjectAll : subject.label;

  /// [text] as the filter compares it: in lower case, with the Turkish
  /// dotless `ı` as `i`, because `toLowerCase` turns `I` into `i` in every
  /// language and "ısı" would not find "Isınma".
  static String _searchKey(String text) =>
      text.toLowerCase().replaceAll('ı', 'i');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final needle = _searchKey(query.trim());

    final groups = [
      (l10n.statsGroupTotals, const [StatsSubject.all]),
      (l10n.statsGroupExpenses, catalog.expenses),
      (l10n.statsGroupIncome, catalog.income),
      (l10n.statsGroupTags, catalog.tags),
    ];

    Widget row(StatsSubject subject) {
      final dots = [
        for (var i = 0; i < chart.lines.length; i++)
          if (chart.lines[i].subject == subject) _Dot(colors[i]),
      ];
      return CheckboxListTile(
        key: ValueKey('stats-subject-${subject.kind.name}-${subject.key}'),
        dense: true,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        // The 220 px list leaves All's label (the longest) little room: the
        // default 16 px gap would cut it short.
        horizontalTitleGap: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        value: selected.contains(subject),
        onChanged: (_) => onToggle(subject),
        // The dots sit in the title rather than in the tile's trailing slot,
        // which reserves a minimum width of its own. Stacked, All's two dots
        // take no more width than one.
        title: Row(
          spacing: 4,
          children: [
            Expanded(child: Text(_label(l10n, subject))),
            if (dots.isNotEmpty)
              Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 3,
                children: dots,
              ),
          ],
        ),
      );
    }

    return Container(
      decoration: summaryCardDecoration(context),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: search,
            onChanged: onQueryChanged,
            decoration: InputDecoration(
              hintText: l10n.statsSearchHint,
              isDense: true,
              prefixIcon: const Icon(Icons.search_rounded, size: 18),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            // The rows paint their hover and ripple on the nearest Material,
            // which the card's own background would otherwise hide.
            child: Material(
              type: MaterialType.transparency,
              child: ListView(
                children: [
                  for (final (title, subjects) in groups)
                    if ([
                          for (final s in subjects)
                            if (_searchKey(_label(l10n, s)).contains(needle)) s,
                        ]
                        case final shown when shown.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
                        child: Text(
                          title,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      for (final subject in shown) row(subject),
                    ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The card holding the legend and the chart, or the reason there is none.
class _GraphCard extends StatelessWidget {
  const _GraphCard({
    super.key,
    required this.chart,
    required this.colors,
    required this.selected,
    required this.onPointTap,
  });

  final StatsChart chart;

  /// The colour of each line of [chart].
  final List<Color> colors;

  /// The picked dot, as [StatsLineChart.selected] takes it.
  final ({int line, int period})? selected;
  final void Function(int line, int period) onPointTap;

  static const _chartHeight = 320.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mutedStyle = theme.textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final l10n = context.l10n;
    final format = context.formats.wholeNumber();

    return Container(
      decoration: summaryCardDecoration(context),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Several palette colours are alike: the legend names every line.
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              for (var i = 0; i < chart.lines.length; i++)
                Row(
                  key: ValueKey('stats-legend-$i'),
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    _Dot(colors[i]),
                    Text(
                      statsLineLabel(l10n, chart.lines[i]),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    // Over the periods on the chart, as the tooltip's
                    // figures are formatted.
                    Text(
                      format.format(chart.lines[i].total),
                      style: mutedStyle,
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (chart.periods.isEmpty)
            Text(l10n.statsNoPeriodsInRange, style: mutedStyle)
          else ...[
            SizedBox(
              height: _chartHeight,
              child: StatsLineChart(
                chart: chart,
                colors: colors,
                selected: selected,
                onPointTap: onPointTap,
              ),
            ),
            if (chart.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(l10n.statsNothingRecorded, style: mutedStyle),
              ),
          ],
        ],
      ),
    );
  }
}

/// The payments behind a picked dot: [line]'s figure in [period].
class _PaymentsCard extends StatelessWidget {
  const _PaymentsCard({
    super.key,
    required this.line,
    required this.period,
    required this.color,
    required this.onClose,
  });

  final StatsLine line;
  final Period period;

  /// The colour of [line].
  final Color color;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final dayFormat = context.formats.dayMonth();
    final mutedStyle = theme.textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final money = context.formats.currency(period.baseCurrency);
    final payments = pointPayments(line, period);
    final total = payments.fold<double>(0, (sum, p) => sum + p.fact.amount);
    // A category's rows would all repeat its name.
    final showCategory = !line.subject.hasLimit;
    final count = l10n.statsPaymentCount(count: payments.length);

    return Container(
      decoration: summaryCardDecoration(context),
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 8,
            children: [
              _Dot(color),
              // The title gives way first in a narrow window; the close
              // button stays at the right edge.
              Expanded(
                child: Row(
                  spacing: 8,
                  children: [
                    Flexible(
                      child: Text(
                        '${statsLineLabel(l10n, line)} · ${period.name}',
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Text('$count · ${money.format(total)}', style: mutedStyle),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('stats-payments-close'),
                tooltip: l10n.statsPaymentsClose,
                icon: const Icon(Icons.close_rounded, size: 18),
                color: colorScheme.onSurfaceVariant,
                onPressed: onClose,
              ),
            ],
          ),
          if (payments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l10n.statsPaymentsEmpty, style: mutedStyle),
            ),
          for (final payment in payments) ...[
            Divider(
              height: 1,
              thickness: 0.5,
              color: colorScheme.outlineVariant,
            ),
            Padding(
              key: ValueKey('stats-payment-${payment.fact.id}'),
              padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
              child: Row(
                spacing: 12,
                children: [
                  SizedBox(
                    width: 52,
                    child: Text(
                      dayFormat.format(payment.fact.timestamp),
                      style: mutedStyle,
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: TaggedComment(
                      payment.fact.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  if (showCategory)
                    Expanded(
                      flex: 2,
                      child: Text(
                        payment.category.name.trim(),
                        overflow: TextOverflow.ellipsis,
                        style: mutedStyle,
                      ),
                    ),
                  // A fixed width keeps the columns before it aligned from
                  // row to row; a long amount shrinks rather than overflows.
                  SizedBox(
                    width: 120,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        money.format(payment.fact.amount),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Dialog choosing between every period and a span of months. Pops a record
/// holding the chosen range, `null` for every period.
class _RangeDialog extends HookWidget {
  const _RangeDialog({required this.months, required this.range});

  /// The months to pick from, oldest first.
  final List<DateTime> months;

  /// The range in force, to start from.
  final MonthRange? range;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final monthFormat = context.formats.monthYear();
    final current = range;
    final custom = useState(current != null);
    // A period edited since the range was set may have taken its month away.
    final from = useState(
      current != null && months.contains(current.from)
          ? current.from
          : months.first,
    );
    final to = useState(
      current != null && months.contains(current.to) ? current.to : months.last,
    );

    // The span never runs backwards: moving one end past the other drags the
    // other end along.
    void pickFrom(DateTime month) {
      from.value = month;
      if (month.isAfter(to.value)) to.value = month;
    }

    void pickTo(DateTime month) {
      to.value = month;
      if (month.isBefore(from.value)) from.value = month;
    }

    Widget dropdown(
      String key,
      DateTime value,
      ValueChanged<DateTime> onPicked,
    ) => DropdownButton<DateTime>(
      key: ValueKey(key),
      isExpanded: true,
      value: value,
      items: [
        for (final month in months)
          DropdownMenuItem(
            value: month,
            child: Text(monthFormat.format(month)),
          ),
      ],
      onChanged: custom.value ? (month) => onPicked(month!) : null,
    );

    return AlertDialog(
      title: Text(l10n.statsRangeTitle),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioGroup<bool>(
              groupValue: custom.value,
              onChanged: (value) => custom.value = value ?? false,
              child: Column(
                children: [
                  RadioListTile<bool>(
                    value: false,
                    title: Text(l10n.statsAllPeriods),
                  ),
                  RadioListTile<bool>(
                    value: true,
                    title: Text(l10n.statsRangeFromTo),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              spacing: 16,
              children: [
                Expanded(
                  child: dropdown('stats-range-from', from.value, pickFrom),
                ),
                Expanded(child: dropdown('stats-range-to', to.value, pickTo)),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, (
            range: custom.value ? MonthRange(from.value, to.value) : null,
          )),
          child: Text(l10n.statsRangeApply),
        ),
      ],
    );
  }
}
