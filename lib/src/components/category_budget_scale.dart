import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../logic/budget_scale.dart';
import '../logic/period_stats.dart';
import '../logic/spending_trend.dart';
import 'styled_message.dart';

/// A daily-allowance category's figures as one infographic: the headline
/// figures, and a card whose Budget bar splits the limit into what is spent,
/// held back and left, with a Forecast bar for where the period lands at last
/// period's pace.
///
/// Every part shows only when its data exists. The figures come from
/// [budgetScaleFor] and [stats]; this widget only formats and lays them out.
class CategoryBudgetScale extends StatelessWidget {
  const CategoryBudgetScale({
    super.key,
    required this.stats,
    required this.currency,
    required this.stacked,
  });

  final CategoryStats stats;

  /// The period's base currency.
  final String currency;

  /// Figures above the card instead of beside it, for a narrow screen.
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final scale = budgetScaleFor(stats);
    final money = _Money(context.formats, currency);
    final figures = _figures(context, scale, money);

    final Widget figuresBlock = stacked
        ? Wrap(
            spacing: 28,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: figures,
          )
        : ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 168),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < figures.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  figures[i],
                ],
              ],
            ),
          );

    if (scale == null) return figuresBlock;

    final card = _ScaleCard(
      scale: scale,
      stats: stats,
      money: money,
      stacked: stacked,
    );
    if (stacked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(alignment: Alignment.centerLeft, child: figuresBlock),
          const SizedBox(height: 12),
          card,
        ],
      );
    }
    return Row(
      children: [
        figuresBlock,
        const SizedBox(width: 28),
        Expanded(child: card),
      ],
    );
  }

  /// The headline figures, most useful first: the spec's table, tried from
  /// a finished period down to the per-day figure alone.
  List<Widget> _figures(
    BuildContext context,
    BudgetScale? scale,
    _Money money,
  ) {
    final error = Theme.of(context).colorScheme.error;
    final l10n = context.l10n;
    final daily = stats.dailyAllowanceAmount;
    final perDayLeft = daily == null
        ? null
        : _Figure(value: money(daily), label: l10n.budgetScalePerDayLeft);

    final average = stats.averageDailySpent;
    if (average != null) {
      final planned = stats.plannedDailyPace;
      return [
        _Figure(
          value: money(average),
          label: l10n.budgetScaleAveragedPerDay,
          sub: planned == null
              ? null
              : l10n.budgetScalePlannedPerDay(amount: money(planned)),
          tone: stats.isOverPace ? error : null,
        ),
      ];
    }

    if (stats.isOverBudget) {
      final over = scale?.overLimit;
      return [
        _Figure(
          value: money(daily ?? 0),
          label: l10n.budgetScalePerDayLeft,
          sub: over == null
              ? null
              : l10n.budgetScaleOverLimit(amount: money.exact(over)),
          tone: error,
        ),
      ];
    }

    final basket = stats.basket;
    if (basket != null) {
      return [
        Tooltip(
          message: l10n.budgetScaleBasedOnPeriods(
            count: basket.stats.periodsUsed,
          ),
          child: _Figure(
            value: money(basket.safeBasket),
            label: l10n.budgetScaleSafePerShop,
            sub: l10n.budgetScaleUsualShop(
              amount: money(basket.stats.usualBasket),
            ),
          ),
        ),
        ?perDayLeft?.asSecond(),
      ];
    }

    final typical = stats.typical;
    if (typical != null) {
      return [
        ?perDayLeft,
        _Figure(
          value: money(typical.amount),
          label: l10n.budgetScaleTypicalPurchase,
          sub: _cadenceSentence(l10n, typical.everyDays.toDouble()),
          second: perDayLeft != null,
        ),
      ];
    }

    return [?perDayLeft];
  }
}

/// Amounts in the period's currency: whole units, as across the screen,
/// except that an amount under one unit keeps its cents where a warning
/// names it, so a few cents over the limit do not read "Kč0 over the limit".
class _Money {
  _Money(AppFormats formats, String currency)
    : _whole = formats.currency(currency, decimalDigits: 0),
      _cents = formats.currency(currency, decimalDigits: 2);

  final NumberFormat _whole;
  final NumberFormat _cents;

  String call(double amount) => _whole.format(amount);

  /// [amount] with its cents when it is under one unit and not zero.
  String exact(double amount) => amount != 0 && amount.abs() < 1
      ? _cents.format(amount)
      : _whole.format(amount);
}

/// One headline figure: a big value, what it is, and an optional line under.
class _Figure extends StatelessWidget {
  const _Figure({
    required this.value,
    required this.label,
    this.sub,
    this.tone,
    this.second = false,
  });

  final String value;
  final String label;
  final String? sub;

  /// Colours the value and the line under it; null for the usual colours.
  final Color? tone;

  /// A second figure is set smaller than the first.
  final bool second;

  _Figure asSecond() =>
      _Figure(value: value, label: label, sub: sub, tone: tone, second: true);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          softWrap: false,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontSize: second ? 20 : 26,
            fontWeight: FontWeight.w700,
            height: 1.1,
            color: tone ?? colors.onSurface,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: colors.onSurface.withValues(alpha: 0.85),
          ),
        ),
        if (sub != null)
          Text(
            sub!,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: tone ?? colors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// The card holding the Budget bar, the Forecast bar and their legends.
class _ScaleCard extends StatelessWidget {
  const _ScaleCard({
    required this.scale,
    required this.stats,
    required this.money,
    required this.stacked,
  });

  final BudgetScale scale;
  final CategoryStats stats;
  final _Money money;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final gap = stacked ? 8.0 : 12.0;
    final paints = _SegmentPaints.of(colors);

    final small = theme.textTheme.bodySmall?.copyWith(
      fontSize: 12,
      color: colors.onSurfaceVariant,
    );
    final rowLabel = small?.copyWith(fontWeight: FontWeight.w500);
    // Both labels count even when only the Budget bar shows, so the bars start
    // at the same place in every category.
    final labelColumn = [
      MediaQuery.textScalerOf(context).scale(stacked ? 54.0 : 62.0),
      for (final label in [
        l10n.budgetScaleBudgetRow,
        l10n.budgetScaleForecastRow,
      ])
        _longestWordWidth(context, label, rowLabel),
    ].reduce(math.max);
    final limitStyle = small?.copyWith(
      fontWeight: FontWeight.w600,
      color: colors.onSurface,
    );

    Widget row(String? label, Widget child) => Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: labelColumn,
          child: label == null ? null : Text(label, style: rowLabel),
        ),
        SizedBox(width: gap),
        Expanded(child: child),
      ],
    );

    final trend = stats.trend;

    return Container(
      key: const Key('budget-scale-card'),
      padding: stacked
          ? const EdgeInsets.fromLTRB(14, 10, 14, 12)
          : const EdgeInsets.fromLTRB(18, 10, 18, 14),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        border: Border.all(color: colors.outlineVariant, width: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LimitLabel(
            text: l10n.budgetScaleLimit(amount: money(scale.limit)),
            style: limitStyle,
            barStart: labelColumn + gap,
            limitFraction: scale.limitFraction,
          ),
          const SizedBox(height: 5),
          row(
            l10n.budgetScaleBudgetRow,
            _Bar(
              segments: scale.budget,
              axisMax: scale.axisMax,
              limitFraction: scale.limitFraction,
              paints: paints,
            ),
          ),
          const SizedBox(height: 5),
          row(null, _Legend(items: _budgetLegend(context, paints, small))),
          if (trend != null) ...[
            const SizedBox(height: 12),
            row(
              l10n.budgetScaleForecastRow,
              _Bar(
                key: const Key('budget-scale-forecast'),
                segments: scale.forecast,
                axisMax: scale.axisMax,
                limitFraction: scale.limitFraction,
                paints: paints,
                track: colors.outlineVariant,
              ),
            ),
            const SizedBox(height: 5),
            row(
              null,
              Text.rich(
                TextSpan(children: _forecastSentence(l10n, colors, trend)),
                style: small,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The sentence under the Forecast bar: one message whose rate and verdict
  /// are set in a stronger style, wherever the language puts them.
  List<InlineSpan> _forecastSentence(
    AppLocalizations l10n,
    ColorScheme colors,
    SpendingTrend trend,
  ) {
    const rateMarker = '\u{E000}';
    const verdictMarker = '\u{E001}';
    final verdict = trend.isOverProjected
        ? TextSpan(
            text: l10n.budgetScaleOverBudget(
              amount: money.exact(trend.overshoot),
            ),
            style: _value(colors.error),
          )
        : TextSpan(
            text: l10n.budgetScaleUnderLimit(
              amount: money.exact(scale.forecastUnderLimit ?? 0),
            ),
            style: _value(colors.onSecondaryContainer),
          );
    return styledMessage(
      l10n.budgetScaleForecast(
        rate: rateMarker,
        projected: money(trend.projectedTotal),
        verdict: verdictMarker,
      ),
      {
        rateMarker: TextSpan(
          text: l10n.budgetScaleAmountPerDay(
            amount: money(trend.recentDailyRate),
          ),
          style: _value(colors.onSurface),
        ),
        verdictMarker: verdict,
      },
    );
  }

  /// The Budget bar's legend: what is spent, then one item per segment.
  List<Widget> _budgetLegend(
    BuildContext context,
    _SegmentPaints paints,
    TextStyle? style,
  ) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final valueStyle = _value(colors.onSurface);

    Widget item(Color? dot, List<InlineSpan> spans) => _LegendItem(
      dot: dot,
      text: Text.rich(TextSpan(children: spans), style: style),
    );

    // A legend item is one message around its amount, which is set in a
    // stronger style: the message gets a marker and the marker becomes the
    // styled amount, wherever the language puts it.
    const marker = '\u{E000}';
    Widget valueItem(
      Color? dot,
      String Function(String amount) message,
      String amount,
    ) => item(
      dot,
      styledMessage(message(marker), {
        marker: TextSpan(text: amount, style: valueStyle),
      }),
    );

    final basket = stats.basket;
    final typical = stats.typical;
    final items = <Widget>[
      valueItem(
        paints.spent,
        (amount) => l10n.budgetScaleSpent(amount: amount),
        money(stats.totalSpent),
      ),
    ];

    for (final segment in scale.budget) {
      switch (segment.kind) {
        case ScaleSegmentKind.overLimit:
          items.add(
            item(paints.overLimit, [
              TextSpan(
                text: l10n.budgetScaleOverLimit(
                  amount: money.exact(segment.amount),
                ),
                style: _value(colors.error),
              ),
            ]),
          );
        case ScaleSegmentKind.reserve when basket != null:
          final share = (basket.stats.snackShare * 100).round();
          items.add(
            Tooltip(
              message: l10n.budgetScaleReserveTooltip(
                share: share,
                count: basket.stats.periodsUsed,
              ),
              child: valueItem(
                paints.reserve,
                (amount) =>
                    l10n.budgetScaleReserve(amount: amount, share: share),
                money(segment.amount),
              ),
            ),
          );
        case ScaleSegmentKind.shops when basket != null:
          // One decimal, not a rounded count: the safe-per-shop figure
          // divides by the unrounded shops left, and this line is how it is
          // checked by hand.
          items.add(
            valueItem(
              paints.money,
              (amount) => l10n.budgetScaleShops(
                amount: amount,
                trips: context.formats.oneDecimal().format(basket.tripsLeft),
                basket: money(basket.safeBasket),
                cadence: _cadenceSentence(l10n, basket.stats.tripSpacingDays),
              ),
              money(segment.amount),
            ),
          );
        case ScaleSegmentKind.remaining:
          final left = scale.typicalPurchasesLeft;
          items.add(
            valueItem(
              paints.money,
              (amount) => left == null || typical == null
                  ? l10n.budgetScaleRemaining(amount: amount)
                  : left < 1
                  ? l10n.budgetScaleRemainingLessThanOne(
                      amount: amount,
                      typical: money(typical.amount),
                      purchases: typical.purchasesUsed,
                    )
                  : l10n.budgetScaleRemainingTypical(
                      amount: amount,
                      count: left.round(),
                      typical: money(typical.amount),
                      purchases: typical.purchasesUsed,
                    ),
              money(segment.amount),
            ),
          );
        default:
          break;
      }
    }

    if (scale.reserveUsedUp) {
      items.add(item(null, [TextSpan(text: l10n.budgetScaleReserveUsedUp)]));
    }
    return items;
  }

  static TextStyle _value(Color color) =>
      TextStyle(fontWeight: FontWeight.w600, color: color);
}

/// The colours a bar's segments are painted in, all from the [ColorScheme].
class _SegmentPaints {
  const _SegmentPaints({
    required this.spent,
    required this.overLimit,
    required this.reserve,
    required this.money,
    required this.projected,
    required this.overLight,
    required this.limitMark,
    required this.cardColor,
  });

  factory _SegmentPaints.of(ColorScheme colors) => _SegmentPaints(
    spent: colors.secondary,
    overLimit: colors.error,
    reserve: colors.onSurfaceVariant.withValues(alpha: 0.45),
    money: colors.primary,
    projected: colors.secondary.withValues(alpha: 0.38),
    overLight: colors.error.withValues(alpha: 0.5),
    limitMark: colors.onSurface,
    cardColor: colors.surfaceContainer,
  );

  final Color spent;
  final Color overLimit;
  final Color reserve;

  /// Shops, or what remains: the money still to spend.
  final Color money;
  final Color projected;

  /// The paler stripes of the hatch beyond the limit.
  final Color overLight;
  final Color limitMark;

  /// The gaps between slices are cut in the card's own colour.
  final Color cardColor;

  Color colorOf(ScaleSegmentKind kind) => switch (kind) {
    ScaleSegmentKind.spent => spent,
    ScaleSegmentKind.overLimit => overLimit,
    ScaleSegmentKind.reserve => reserve,
    ScaleSegmentKind.shops || ScaleSegmentKind.remaining => money,
    ScaleSegmentKind.projected => projected,
    ScaleSegmentKind.projectedOver => overLimit,
  };

  @override
  bool operator ==(Object other) =>
      other is _SegmentPaints &&
      other.spent == spent &&
      other.overLimit == overLimit &&
      other.reserve == reserve &&
      other.money == money &&
      other.projected == projected &&
      other.overLight == overLight &&
      other.limitMark == limitMark &&
      other.cardColor == cardColor;

  @override
  int get hashCode => Object.hash(
    spent,
    overLimit,
    reserve,
    money,
    projected,
    overLight,
    limitMark,
    cardColor,
  );
}

/// How wide [text]'s longest word is drawn in [style]: a column at least this
/// wide never breaks a word across lines.
double _longestWordWidth(BuildContext context, String text, TextStyle? style) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final width = painter.minIntrinsicWidth.ceilToDouble();
  painter.dispose();
  return width;
}

/// `Limit {amount}` above the Budget bar, beside the limit mark: to its right
/// while at least 120 px of the bar (and room for the label) remain there,
/// to its left otherwise, and never outside the card.
class _LimitLabel extends StatelessWidget {
  const _LimitLabel({
    required this.text,
    required this.style,
    required this.barStart,
    required this.limitFraction,
  });

  final String text;
  final TextStyle? style;

  /// Where the bars start within the card's content, past the row labels.
  final double barStart;
  final double limitFraction;

  static const _gap = 8.0;
  static const _minRoomRight = 120.0;

  @override
  Widget build(BuildContext context) {
    final resolved = DefaultTextStyle.of(context).style.merge(style);
    final painter = TextPainter(
      text: TextSpan(text: text, style: resolved),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final labelWidth = painter.width;
    painter.dispose();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final barWidth = math.max(0.0, width - barStart);
        final mark = barStart + barWidth * limitFraction.clamp(0.0, 1.0);
        final roomRight = width - mark;
        final left = roomRight >= math.max(_minRoomRight, labelWidth + _gap)
            ? mark + _gap
            : mark - _gap - labelWidth;
        return Padding(
          padding: EdgeInsets.only(
            left: left.clamp(0.0, math.max(0.0, width - labelWidth)),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              text,
              key: const Key('budget-scale-limit-label'),
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      },
    );
  }
}

/// A wrapping legend: items side by side, onto the next line as needed.
class _Legend extends StatelessWidget {
  const _Legend({required this.items});

  final List<Widget> items;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 18, runSpacing: 2, children: items);
}

/// A legend item: a colour dot, when the item has a segment, and its text.
class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.dot, required this.text});

  final Color? dot;
  final Widget text;

  @override
  Widget build(BuildContext context) {
    final dotColor = dot;
    if (dotColor == null) return text;
    // Level with the middle of the first line however the text is scaled.
    final lineHeight = MediaQuery.textScalerOf(context).scale(12) * 1.3;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: math.max(0, (lineHeight - 8) / 2)),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: dotColor,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Flexible(child: text),
      ],
    );
  }
}

/// One bar of the scale. The legend says everything the bar shows, so the
/// bar itself is hidden from screen readers.
class _Bar extends StatelessWidget {
  const _Bar({
    super.key,
    required this.segments,
    required this.axisMax,
    required this.limitFraction,
    required this.paints,
    this.track,
  });

  final List<ScaleSegment> segments;
  final double axisMax;
  final double limitFraction;
  final _SegmentPaints paints;

  /// Painted behind the segments across the whole axis; null for none.
  final Color? track;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: _barHeight,
      width: double.infinity,
      child: CustomPaint(
        painter: _BarPainter(
          segments: segments,
          axisMax: axisMax,
          limitFraction: limitFraction,
          paints: paints,
          track: track,
        ),
      ),
    ),
  );
}

const double _barHeight = 14;
const double _barRadius = 6;
const double _sliceGap = 2;
const double _markWidth = 2;
const double _markReach = 5;

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.segments,
    required this.axisMax,
    required this.limitFraction,
    required this.paints,
    required this.track,
  });

  final List<ScaleSegment> segments;
  final double axisMax;
  final double limitFraction;
  final _SegmentPaints paints;
  final Color? track;

  @override
  void paint(Canvas canvas, Size size) {
    final height = size.height;
    const radius = Radius.circular(_barRadius);
    final trackColor = track;
    if (trackColor != null) {
      canvas.drawRRect(
        RRect.fromLTRBR(0, 0, size.width, height, radius),
        Paint()..color = trackColor,
      );
    }

    final widths = scaleSegmentWidths(
      amounts: [for (final s in segments) s.amount],
      axisMax: axisMax,
      width: size.width,
    );
    final end = math.min(
      size.width,
      widths.fold<double>(0, (sum, w) => sum + w),
    );
    if (end > 0) {
      canvas.save();
      canvas.clipRRect(RRect.fromLTRBR(0, 0, end, height, radius));
      var x = 0.0;
      for (var i = 0; i < segments.length; i++) {
        final segment = segments[i];
        final rect = Rect.fromLTWH(x, 0, widths[i], height);
        if (segment.kind == ScaleSegmentKind.projectedOver) {
          _paintHatch(canvas, rect);
        } else {
          canvas.drawRect(rect, Paint()..color = paints.colorOf(segment.kind));
        }
        final slices = segment.slices;
        if (slices != null && drawsSlices(slices: slices, width: rect.width)) {
          _paintSliceGaps(canvas, rect, slices);
        }
        x += widths[i];
      }
      canvas.restore();
    }

    final mark = (size.width * limitFraction).clamp(
      _markWidth / 2,
      math.max(_markWidth / 2, size.width - _markWidth / 2),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        mark - _markWidth / 2,
        -_markReach,
        mark + _markWidth / 2,
        height + _markReach,
        const Radius.circular(1),
      ),
      Paint()..color = paints.limitMark,
    );
  }

  /// Stripes at 135°: 5 px of the full colour, 4 px of the paler one.
  void _paintHatch(Canvas canvas, Rect rect) {
    canvas.drawRect(rect, Paint()..color = paints.overLight);
    canvas.save();
    canvas.clipRect(rect);
    final period = 9 * math.sqrt2;
    final stripe = 5 * math.sqrt2;
    final h = rect.height;
    final path = Path();
    for (var x = rect.left - h; x < rect.right; x += period) {
      path
        ..moveTo(x, rect.bottom)
        ..lineTo(x + stripe, rect.bottom)
        ..lineTo(x + stripe + h, rect.top)
        ..lineTo(x + h, rect.top)
        ..close();
    }
    canvas.drawPath(path, Paint()..color = paints.overLimit);
    canvas.restore();
  }

  /// A gap at the end of every whole slice, cut in the card's colour.
  void _paintSliceGaps(Canvas canvas, Rect rect, double slices) {
    final step = rect.width / slices;
    final paint = Paint()..color = paints.cardColor;
    for (var k = 1; k * step <= rect.width - 0.5; k++) {
      final x = rect.left + k * step;
      canvas.drawRect(
        Rect.fromLTRB(x - _sliceGap, rect.top, x, rect.bottom),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      !listEquals(old.segments, segments) ||
      old.axisMax != axisMax ||
      old.limitFraction != limitFraction ||
      old.paints != paints ||
      old.track != track;
}

/// Whether a segment [width] px wide is cut into [slices]: only when
/// 1 < slices <= 30 and each slice is at least 6 px.
bool drawsSlices({required double slices, required double width}) =>
    slices > 1 && slices <= 30 && width / slices >= 6;

/// Pixel widths for [amounts] on an axis of [axisMax] drawn [width] px wide.
/// A non-zero amount gets at least 3 px; the surplus comes off the widest.
List<double> scaleSegmentWidths({
  required List<double> amounts,
  required double axisMax,
  required double width,
}) {
  const minWidth = 3.0;
  if (axisMax <= 0 || amounts.isEmpty) {
    return [for (final _ in amounts) 0.0];
  }
  final widths = [for (final a in amounts) a > 0 ? a / axisMax * width : 0.0];
  var surplus = 0.0;
  for (var i = 0; i < widths.length; i++) {
    if (widths[i] > 0 && widths[i] < minWidth) {
      surplus += minWidth - widths[i];
      widths[i] = minWidth;
    }
  }
  if (surplus > 0) {
    var widest = 0;
    for (var i = 1; i < widths.length; i++) {
      if (widths[i] > widths[widest]) widest = i;
    }
    widths[widest] = math.max(minWidth, widths[widest] - surplus);
  }
  return widths;
}

/// "one every day", "one every 2 days", "one every 2.5 days" — a decimal
/// only when the cadence is not a whole number of days, so a one-day
/// cadence does not read as "one every 1.0 days".
///
/// The days are rounded to one decimal here, and passed as a whole number
/// when they are one, so the plural message picks "one every day" for a day
/// and says "2", not "2.0", for two.
String _cadenceSentence(AppLocalizations l10n, double days) {
  final rounded = (days * 10).round() / 10;
  final num count = rounded == rounded.roundToDouble()
      ? rounded.round()
      : rounded;
  return l10n.budgetScaleCadence(days: count);
}
