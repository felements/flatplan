import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../logic/payment_tags.dart';
import 'summary_card.dart';
import 'tag_chip.dart';

/// Dashboard card listing the most-spent `#tags` of a period, each with its
/// spending in the period and across every period.
///
/// Sized to sit in the summary-card row: at the 260 px card width and the
/// summary cards' height there is room for [maxTags] rows. Fewer tags leave
/// empty slots so the card keeps the row's height. A title too long for one
/// line beside the column headers goes above them, on lines of its own, and
/// an amount column widens to its header when the header is the wider.
class TopTagsCard extends StatelessWidget {
  const TopTagsCard({super.key, required this.tags});

  /// How many tag rows fit at summary-card height.
  static const maxTags = 3;

  /// Ranked tag totals; only the first [maxTags] are shown.
  final List<TagTotal> tags;

  /// The narrowest an amount column gets; a longer header widens it.
  static const _amountWidth = 56.0;
  static const _columnGap = 8.0;
  static const _rowHeight = 24.0;
  static const _rowGap = 4.0;
  static const _padding = 20.0;

  /// The width inside the padding of a card in the summary row (260 px).
  static const _contentWidth = 260.0 - 2 * _padding;
  static const _iconSize = 16.0;
  static const _iconGap = 6.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final format = context.formats.wholeNumber();
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final shown = tags.take(maxTags).toList();

    final titleStyle = theme.textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.3,
    );
    double lineWidth(String text, TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final width = painter.width.ceilToDouble();
      painter.dispose();
      return width;
    }

    final periodWidth = math.max(
      _amountWidth,
      lineWidth(l10n.topTagsPeriodColumn, labelStyle),
    );
    final totalWidth = math.max(
      _amountWidth,
      lineWidth(l10n.topTagsTotalColumn, labelStyle),
    );
    final titleBesideHeaders =
        lineWidth(l10n.topTagsTitle, titleStyle) + _iconGap + _iconSize <=
        _contentWidth - periodWidth - _columnGap - totalWidth;
    Widget amount(double value, double width, {required bool strong}) =>
        SizedBox(
          width: width,
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                format.format(value),
                maxLines: 1,
                style: strong
                    ? theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      )
                    : theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
              ),
            ),
          ),
        );

    Widget label(String text, double width) => SizedBox(
      width: width,
      child: Text(
        text,
        textAlign: TextAlign.right,
        maxLines: 1,
        style: labelStyle,
      ),
    );

    final title = Row(
      children: [
        Flexible(child: Text(l10n.topTagsTitle, style: titleStyle)),
        const SizedBox(width: _iconGap),
        Tooltip(
          message: l10n.topTagsTooltip,
          triggerMode: TooltipTriggerMode.tap,
          child: Icon(
            Icons.info_outline_rounded,
            size: _iconSize,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    final headers = [
      label(l10n.topTagsPeriodColumn, periodWidth),
      const SizedBox(width: _columnGap),
      label(l10n.topTagsTotalColumn, totalWidth),
    ];

    return Container(
      decoration: summaryCardDecoration(context),
      padding: const EdgeInsets.all(_padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (titleBesideHeaders)
            Row(
              children: [
                Expanded(child: title),
                ...headers,
              ],
            )
          else ...[
            title,
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: headers),
          ],
          const SizedBox(height: 10),
          for (var i = 0; i < maxTags; i++) ...[
            if (i > 0) const SizedBox(height: _rowGap),
            SizedBox(
              height: _rowHeight,
              child: i < shown.length
                  ? Row(
                      children: [
                        Flexible(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: TagChip(shown[i].tag),
                          ),
                        ),
                        const SizedBox(width: _columnGap),
                        amount(shown[i].periodTotal, periodWidth, strong: true),
                        const SizedBox(width: _columnGap),
                        amount(
                          shown[i].allPeriodsTotal,
                          totalWidth,
                          strong: false,
                        ),
                      ],
                    )
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}
