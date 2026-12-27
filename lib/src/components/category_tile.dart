import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../providers/period_stats_provider.dart';

/// A category list tile with a heat-indicator progress bar,
/// styled for the dark dashboard aesthetic.
class CategoryTile extends StatefulWidget {
  final String title;
  final String spentAmount;
  final String limitAmount;
  final double heatPercentage;
  final bool isOverBudget;

  /// Shown as overspent: a full bar in the error colour.
  final bool isCriticalExpense;
  final bool isIncome;
  final bool plannedExceedsLimit;
  final VoidCallback onTap;
  final String? dailyAllowanceAmount;
  final String? safeBasketAmount;
  final String? typicalLine;
  final String? trendLine;
  final bool isOverProjected;

  /// How a finished period was paced, shown in place of the daily figure.
  final String? pastPaceLine;
  final bool isOverPace;
  final List<PlannedExpenseStatus> plannedExpenseStatuses;

  const CategoryTile({
    super.key,
    required this.title,
    required this.spentAmount,
    required this.limitAmount,
    required this.heatPercentage,
    required this.isOverBudget,
    required this.isCriticalExpense,
    this.isIncome = false,
    this.plannedExceedsLimit = false,
    required this.onTap,
    this.dailyAllowanceAmount,
    this.safeBasketAmount,
    this.typicalLine,
    this.trendLine,
    this.isOverProjected = false,
    this.pastPaceLine,
    this.isOverPace = false,
    this.plannedExpenseStatuses = const [],
  });

  @override
  State<CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<CategoryTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;

    // The daily figure, led or followed by the insight the category has:
    // the safe size of a shop, or the typical purchase and its cadence.
    final dailyAllowance = widget.dailyAllowanceAmount;
    final String? dailyAllowanceLine = dailyAllowance == null
        ? null
        : widget.safeBasketAmount != null
        ? '${l10n.categoryTileSafePerShop(amount: widget.safeBasketAmount!)} · ${l10n.categoryTileDailyLeft(amount: dailyAllowance)}'
        : widget.typicalLine != null
        ? '${l10n.categoryTileDailyLeft(amount: dailyAllowance)} · ${widget.typicalLine}'
        : l10n.categoryTileDailyLeft(amount: dailyAllowance);

    final bool showCriticalExpense = widget.isCriticalExpense;
    final bool showSuccessIncome = widget.isIncome && widget.isOverBudget;

    // Heat-based color
    Color heatColor;
    if (widget.isIncome) {
      heatColor = showSuccessIncome
          ? const Color(0xFF6ABF69)
          : colorScheme.primary;
    } else {
      if (showCriticalExpense) {
        heatColor = colorScheme.error;
      } else if (widget.heatPercentage >= 0.80) {
        heatColor = const Color(0xFFE0A030);
      } else {
        heatColor = const Color(0xFF6ABF69);
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: _isHovered
                ? (isDark
                      ? colorScheme.surfaceContainerHigh
                      : colorScheme.surfaceContainerHighest)
                : (isDark
                      ? colorScheme.surfaceContainerLow
                      : colorScheme.surfaceContainerLowest),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isHovered
                  ? colorScheme.outline.withValues(alpha: 0.4)
                  : colorScheme.outlineVariant.withValues(alpha: 0.3),
              width: 0.5,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            widget.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${widget.spentAmount} / ${widget.limitAmount}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight:
                                (showCriticalExpense || showSuccessIncome)
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: showCriticalExpense
                                ? colorScheme.error
                                : (showSuccessIncome
                                      ? const Color(0xFF6ABF69)
                                      : colorScheme.onSurfaceVariant),
                          ),
                        ),
                        if (widget.plannedExceedsLimit) ...[
                          const SizedBox(width: 6),
                          Tooltip(
                            message: widget.isIncome
                                ? l10n.commonPlannedIncomeExceedsExpected
                                : l10n.commonPlannedExceedsLimit,
                            child: const Icon(
                              Icons.warning_amber_rounded,
                              size: 16,
                              color: Color(0xFFE0A030),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (dailyAllowanceLine != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.today_rounded,
                            size: 14,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              dailyAllowanceLine,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (widget.pastPaceLine != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.today_rounded,
                            size: 14,
                            color: widget.isOverPace
                                ? colorScheme.error
                                : colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              widget.pastPaceLine!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: widget.isOverPace
                                    ? colorScheme.error
                                    : colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (widget.trendLine != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            widget.isOverProjected
                                ? Icons.trending_up_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 14,
                            color: widget.isOverProjected
                                ? colorScheme.error
                                : colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              widget.trendLine!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: widget.isOverProjected
                                    ? colorScheme.error
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: showCriticalExpense
                            ? 1.0
                            : widget.heatPercentage.clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(heatColor),
                      ),
                    ),
                    if (widget.plannedExpenseStatuses.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: widget.plannedExpenseStatuses.map((status) {
                          final Color dotColor;
                          final String statusLabel;
                          switch (status) {
                            case PlannedExpenseStatus.completed:
                              dotColor = const Color(0xFF6ABF69);
                              statusLabel = widget.isIncome
                                  ? l10n.categoryTilePlannedIncomeReceived
                                  : l10n.categoryTilePlannedCompleted;
                            case PlannedExpenseStatus.pending:
                              dotColor = const Color(0xFFE0A030);
                              statusLabel = widget.isIncome
                                  ? l10n.categoryTilePlannedIncomePending
                                  : l10n.categoryTilePlannedPending;
                            case PlannedExpenseStatus.overdue:
                              dotColor = colorScheme.error;
                              statusLabel = widget.isIncome
                                  ? l10n.categoryTilePlannedIncomeOverdue
                                  : l10n.categoryTilePlannedOverdue;
                          }
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Tooltip(
                              message: statusLabel,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
