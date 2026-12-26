import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/l10n.dart';
import '../components/amount_field.dart';
import '../components/category_budget_scale.dart';
import '../components/category_dialog.dart';
import '../components/error_texts.dart';
import '../components/planned_expense_dialog.dart';
import '../components/planned_payment_dialog.dart';
import '../components/tag_chip.dart';
import '../logic/period_extensions.dart';
import '../logic/period_stats.dart';
import '../models/models.dart';
import '../providers/all_periods_provider.dart';
import '../providers/period_notifier_provider.dart';

/// Below this width (the screen's own, the sidebar excluded) the category
/// screen stacks planned payments above actual ones; at it and above, the
/// two sit side by side.
const double categoryStackBreakpoint = 760;

/// Detailed view for managing a single category's expenses.
///
/// Requires a [periodId] so that mutations target the correct period
/// rather than always operating on the latest one.
class CategoryDetailView extends HookConsumerWidget {
  final String categoryId;
  final String periodId;

  const CategoryDetailView({
    super.key,
    required this.categoryId,
    required this.periodId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Use the period-specific notifier instead of currentPeriodProvider.
    final periodAsync = ref.watch(periodProvider(periodId));
    // Needed to date this period and to read spending history from the
    // periods around it.
    final allPeriods = ref.watch(allPeriodsProvider).value ?? const <Period>[];

    final amountController = useTextEditingController();
    final commentController = useTextEditingController();
    final amountFocusNode = useFocusNode();
    final factScrollController = useScrollController();
    // Moves the quick-add row, focus and all, when a resize switches between
    // the stacked and the two-column layout.
    final quickAddKey = useMemoized(GlobalKey.new);

    // Auto-focus the amount field when the page loads.
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        amountFocusNode.requestFocus();
      });
      return null;
    }, const []);

    return KeyboardListener(
      focusNode: useFocusNode(),
      autofocus: false,
      onKeyEvent: (event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          context.go('/period/$periodId');
        }
      },
      child: Scaffold(
        body: periodAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(
            child: Text(
              context.l10n.commonLoadError(
                detail: errorText(context.l10n, err),
              ),
            ),
          ),
          data: (period) {
            if (period == null) {
              return Center(child: Text(context.l10n.commonPeriodNotFound));
            }

            final category = period.categories
                .where((c) => c.id == categoryId)
                .firstOrNull;
            if (category == null) {
              return Center(
                child: Text(context.l10n.categoryDetailCategoryNotFound),
              );
            }

            // Stats for this specific period, not whichever one is current.
            final catStats = categoryStatsFor(
              category: category,
              period: period,
              endDate: effectiveEndDate(period, allPeriods),
              allPeriods: allPeriods,
              now: DateTime.now(),
            );

            final format = context.formats.currency(period.baseCurrency);

            return LayoutBuilder(
              builder: (context, constraints) {
                // One switch for the whole screen: the lists stack and the
                // budget scale's figures move above its card together.
                final stacked = constraints.maxWidth < categoryStackBreakpoint;
                return Column(
                  children: [
                    // ─── Header ─────────────────────────────────────
                    _buildHeader(
                      context,
                      ref,
                      theme,
                      colorScheme,
                      period,
                      category,
                      catStats,
                      format,
                      stacked: stacked,
                    ),

                    // ─── Content ────────────────────────────────────
                    Expanded(
                      child: stacked
                          ? _buildStackedBody(
                              context,
                              ref,
                              theme,
                              colorScheme,
                              category,
                              catStats.plannedExpenseStatuses,
                              format,
                              amountController,
                              commentController,
                              amountFocusNode,
                              factScrollController,
                              quickAddKey,
                              lead: _showsBudgetScale(catStats)
                                  ? _buildScaleBand(
                                      colorScheme,
                                      period,
                                      catStats,
                                    )
                                  : null,
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Left: Planned Expenses
                                _buildPlannedExpensesPanel(
                                  context,
                                  ref,
                                  theme,
                                  colorScheme,
                                  category,
                                  catStats.plannedExpenseStatuses,
                                  format,
                                ),

                                // Right: Fact Expenses & Input
                                _buildFactExpensesPanel(
                                  context,
                                  ref,
                                  theme,
                                  colorScheme,
                                  category,
                                  format,
                                  amountController,
                                  commentController,
                                  amountFocusNode,
                                  factScrollController,
                                  quickAddKey,
                                ),
                              ],
                            ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    ColorScheme colorScheme,
    Period period,
    Category category,
    CategoryStats catStats,
    NumberFormat format, {
    required bool stacked,
  }) {
    final showsScale = _showsBudgetScale(catStats);
    // Stacked, the scale is the first thing in the scroll below (see
    // [_buildScaleBand]), and the header runs on into it without a border.
    final continuesBelow = stacked && showsScale;
    return Container(
      padding: EdgeInsets.fromLTRB(24, 20, 24, continuesBelow ? 16 : 20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        border: continuesBelow
            ? null
            : Border(
                bottom: BorderSide(
                  color: colorScheme.outlineVariant,
                  width: 0.5,
                ),
              ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final headerWidth = constraints.maxWidth;
          final l10n = context.l10n;
          final titleRow = Row(
            children: [
              // Back button
              Material(
                color: colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: () => context.go('/period/$periodId'),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: 20,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Title & subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            category.type == CategoryType.income
                                ? l10n.categoryDetailSummaryIncome(
                                    received: format.format(
                                      catStats.totalSpent,
                                    ),
                                    expected: format.format(catStats.limit),
                                  )
                                : l10n.categoryDetailSummaryExpense(
                                    spent: format.format(catStats.totalSpent),
                                    limit: format.format(catStats.limit),
                                  ),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (catStats.plannedExceedsLimit) ...[
                          const SizedBox(width: 6),
                          Tooltip(
                            message: category.type == CategoryType.income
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
                  ],
                ),
              ),

              // Actions & Remaining badge. Capped at half the header, so a
              // long badge on a narrow window leaves the title its share.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: headerWidth / 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Edit button
                        Material(
                          color: colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            onTap: () => showCategoryDialog(
                              context,
                              ref,
                              category,
                              periodId: periodId,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                Icons.edit_rounded,
                                size: 20,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: _buildRemainingBadge(
                            l10n,
                            theme,
                            colorScheme,
                            category,
                            catStats,
                            format,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
          if (!showsScale || stacked) return titleRow;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              titleRow,
              const SizedBox(height: 16),
              CategoryBudgetScale(
                stats: catStats,
                currency: period.baseCurrency,
                stacked: false,
              ),
            ],
          );
        },
      ),
    );
  }

  /// Whether the category gets the budget scale: a daily allowance with a
  /// per-day figure to show, running or finished.
  bool _showsBudgetScale(CategoryStats catStats) =>
      catStats.isDailyAllowance &&
      (catStats.dailyAllowanceAmount != null ||
          catStats.averageDailySpent != null);

  /// The budget scale on a stacked screen: the header's continuation, at the
  /// top of the scroll, so on a short window or with large text it scrolls
  /// away instead of leaving the lists and the quick-add row no room.
  Widget _buildScaleBand(
    ColorScheme colorScheme,
    Period period,
    CategoryStats catStats,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(color: colorScheme.outlineVariant, width: 0.5),
        ),
      ),
      child: CategoryBudgetScale(
        stats: catStats,
        currency: period.baseCurrency,
        stacked: true,
      ),
    );
  }

  Widget _buildRemainingBadge(
    AppLocalizations l10n,
    ThemeData theme,
    ColorScheme colorScheme,
    Category category,
    CategoryStats catStats,
    NumberFormat format,
  ) {
    final isIncome = category.type == CategoryType.income;
    final isSuccess = isIncome && catStats.isOverBudget;
    final isCriticalExpense = !isIncome && catStats.heatPercentage >= 1.05;

    final badgeBgColor = isSuccess
        ? const Color(0xFF6ABF69).withValues(alpha: 0.15)
        : (isCriticalExpense
              ? colorScheme.errorContainer
              : colorScheme.primary.withValues(alpha: 0.15));

    final badgeTextColor = isSuccess
        ? const Color(0xFF6ABF69)
        : (isCriticalExpense
              ? colorScheme.onErrorContainer
              : colorScheme.primary);

    final text = isSuccess
        ? l10n.categoryDetailExtra(
            amount: format.format(catStats.remaining.abs()),
          )
        : l10n.categoryDetailRemaining(
            amount: format.format(catStats.remaining),
          );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: badgeBgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(
          color: badgeTextColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPlannedExpensesPanel(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    ColorScheme colorScheme,
    Category category,
    List<PlannedExpenseStatus> statuses,
    NumberFormat format,
  ) {
    final l10n = context.l10n;
    return Expanded(
      flex: 1,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(color: colorScheme.outlineVariant, width: 0.5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 20),
              child: Row(
                children: [
                  Icon(
                    Icons.checklist_rounded,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _plannedTitle(l10n, category),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  _buildAddPlannedButton(context, ref, colorScheme, category),
                ],
              ),
            ),
            Expanded(
              child: category.plannedExpenses.isEmpty
                  ? Center(
                      child: Text(
                        _noPlannedText(l10n, category),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      itemCount: category.plannedExpenses.length,
                      itemBuilder: (context, index) => _buildPlannedItem(
                        context,
                        ref,
                        theme,
                        colorScheme,
                        category,
                        statuses,
                        index,
                        format,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlannedExpenseRow(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    ColorScheme colorScheme,
    Category category,
    PlannedExpense planned,
    String periodicityLabel,
    bool isOverdue,
    NumberFormat format,
  ) {
    final l10n = context.l10n;
    final dueColor = isOverdue
        ? colorScheme.error
        : colorScheme.onSurfaceVariant.withValues(alpha: 0.7);
    final isIncome = category.type == CategoryType.income;
    // What was actually paid, shown beside the plan only when it differs.
    final paidAmount = planned.isCompleted
        ? category.factExpenses
              .where((f) => f.linkedPlannedExpenseId == planned.id)
              .firstOrNull
              ?.amount
        : null;
    final showPaid = paidAmount != null && paidAmount != planned.amount;

    Future<void> toggle() async {
      final notifier = ref.read(periodProvider(periodId).notifier);
      if (planned.isCompleted) {
        notifier.reopenPlannedExpense(categoryId, planned.id);
        return;
      }
      final amount = await showPlannedPaymentDialog(
        context,
        planned: planned,
        isIncome: isIncome,
        format: format,
      );
      if (amount == null) return;
      notifier.completePlannedExpense(categoryId, planned.id, amount: amount);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: planned.isCompleted
            ? colorScheme.primary.withValues(alpha: 0.06)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: toggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: planned.isCompleted,
                    onChanged: (_) => toggle(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        planned.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                          decoration: planned.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      // A Wrap, not a Row: the planned list gets a third of
                      // the screen, and on a narrow window the due date has
                      // to drop to its own line rather than run off the edge.
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Text(
                            format.format(planned.amount),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (showPaid)
                            Text(
                              isIncome
                                  ? l10n.categoryDetailReceivedAmount(
                                      amount: format.format(paidAmount),
                                    )
                                  : l10n.categoryDetailPaidAmount(
                                      amount: format.format(paidAmount),
                                    ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 12,
                                color: dueColor,
                              ),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  periodicityLabel,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: dueColor,
                                    fontWeight: isOverdue
                                        ? FontWeight.w600
                                        : null,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Edit button
                IconButton(
                  icon: Icon(
                    Icons.edit_rounded,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  tooltip: l10n.categoryDetailEdit,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: () => showPlannedExpenseDialog(
                    context,
                    ref,
                    categoryId,
                    planned,
                    periodId: periodId,
                    isIncome: isIncome,
                  ),
                ),
                // Remove button
                IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: colorScheme.error.withValues(alpha: 0.7),
                  ),
                  tooltip: l10n.categoryDetailRemove,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(
                          isIncome
                              ? l10n.categoryDetailRemovePlannedIncomeTitle
                              : l10n.categoryDetailRemovePlannedTitle,
                        ),
                        content: Text(
                          l10n.categoryDetailRemovePlannedBody(
                            description: planned.description,
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text(l10n.commonCancel),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: Text(l10n.categoryDetailRemove),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      ref
                          .read(periodProvider(periodId).notifier)
                          .removePlannedExpense(categoryId, planned.id);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The + that opens the new planned payment dialog.
  Widget _buildAddPlannedButton(
    BuildContext context,
    WidgetRef ref,
    ColorScheme colorScheme,
    Category category,
  ) {
    return Material(
      color: colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () => showPlannedExpenseDialog(
          context,
          ref,
          categoryId,
          null,
          periodId: periodId,
          isIncome: category.type == CategoryType.income,
        ),
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(Icons.add_rounded, size: 18, color: colorScheme.primary),
        ),
      ),
    );
  }

  /// The planned row at [index], with its due label and overdue flag.
  Widget _buildPlannedItem(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    ColorScheme colorScheme,
    Category category,
    List<PlannedExpenseStatus> statuses,
    int index,
    NumberFormat format,
  ) {
    final planned = category.plannedExpenses[index];
    // Same rule as the dashboard tile's red dot: only an unpaid payment in
    // the current period counts.
    final isOverdue =
        index < statuses.length &&
        statuses[index] == PlannedExpenseStatus.overdue;
    return _buildPlannedExpenseRow(
      context,
      ref,
      theme,
      colorScheme,
      category,
      planned,
      formatDueDate(planned.dueDate, context.l10n, context.formats),
      isOverdue,
      format,
    );
  }

  /// Planned payments above actual ones in one scroll, for a screen too
  /// narrow for the two columns. Each section's band sticks to the top while
  /// the section is on screen, so the list in view is always named; the
  /// quick-add row stays below the scroll.
  Widget _buildStackedBody(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    ColorScheme colorScheme,
    Category category,
    List<PlannedExpenseStatus> statuses,
    NumberFormat format,
    TextEditingController amountController,
    TextEditingController commentController,
    FocusNode amountFocusNode,
    ScrollController factScrollController,
    GlobalKey quickAddKey, {
    Widget? lead,
  }) {
    final l10n = context.l10n;
    Widget emptyText(String text) => SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          text,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            controller: factScrollController,
            slivers: [
              if (lead != null) SliverToBoxAdapter(child: lead),
              SliverMainAxisGroup(
                slivers: [
                  PinnedHeaderSliver(
                    child: _buildSectionBand(
                      theme: theme,
                      colorScheme: colorScheme,
                      icon: Icons.checklist_rounded,
                      accent: colorScheme.primary,
                      title: _plannedTitle(l10n, category),
                      trailing: _buildAddPlannedButton(
                        context,
                        ref,
                        colorScheme,
                        category,
                      ),
                    ),
                  ),
                  if (category.plannedExpenses.isEmpty)
                    emptyText(_noPlannedText(l10n, category))
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
                      sliver: SliverList.builder(
                        itemCount: category.plannedExpenses.length,
                        itemBuilder: (context, index) => _buildPlannedItem(
                          context,
                          ref,
                          theme,
                          colorScheme,
                          category,
                          statuses,
                          index,
                          format,
                        ),
                      ),
                    ),
                ],
              ),
              SliverMainAxisGroup(
                slivers: [
                  PinnedHeaderSliver(
                    child: _buildSectionBand(
                      theme: theme,
                      colorScheme: colorScheme,
                      icon: Icons.receipt_long_rounded,
                      accent: colorScheme.secondary,
                      title: _actualTitle(l10n, category),
                    ),
                  ),
                  if (category.factExpenses.isEmpty)
                    emptyText(_noActualText(l10n, category))
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      sliver: SliverList.builder(
                        itemCount: category.factExpenses.length,
                        itemBuilder: (context, index) => _buildFactRow(
                          context,
                          ref,
                          theme,
                          colorScheme,
                          category,
                          category.factExpenses[index],
                          format,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        _buildQuickAddRow(
          context,
          ref,
          colorScheme,
          category,
          amountController,
          commentController,
          amountFocusNode,
          factScrollController,
          quickAddKey,
        ),
      ],
    );
  }

  /// A stacked section's heading: a full-width band tinted with its accent,
  /// with a bar of it on the left edge — gold for planned, teal for actual,
  /// the colours of their icons — so the two lists can't be mistaken for
  /// each other.
  Widget _buildSectionBand({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required IconData icon,
    required Color accent,
    required String title,
    Widget? trailing,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          accent.withValues(alpha: 0.10),
          colorScheme.surfaceContainerLow,
        ),
        border: Border(
          left: BorderSide(color: accent, width: 4),
          bottom: BorderSide(color: colorScheme.outlineVariant, width: 0.5),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      // At least the + button's height, so both bands match with or without
      // it; taller when a larger text size needs it.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 30),
        child: Row(
          children: [
            Icon(icon, size: 18, color: accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildFactExpensesPanel(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    ColorScheme colorScheme,
    Category category,
    NumberFormat format,
    TextEditingController amountController,
    TextEditingController commentController,
    FocusNode amountFocusNode,
    ScrollController factScrollController,
    GlobalKey quickAddKey,
  ) {
    final l10n = context.l10n;
    return Expanded(
      flex: 2,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Icon(
                    Icons.receipt_long_rounded,
                    size: 18,
                    color: colorScheme.secondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _actualTitle(l10n, category),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: category.factExpenses.isEmpty
                ? Center(
                    child: Text(
                      _noActualText(l10n, category),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: factScrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: category.factExpenses.length,
                    itemBuilder: (context, index) => _buildFactRow(
                      context,
                      ref,
                      theme,
                      colorScheme,
                      category,
                      category.factExpenses[index],
                      format,
                    ),
                  ),
          ),

          _buildQuickAddRow(
            context,
            ref,
            colorScheme,
            category,
            amountController,
            commentController,
            amountFocusNode,
            factScrollController,
            quickAddKey,
          ),
        ],
      ),
    );
  }

  /// One recorded payment: amount, comment with its tag chips, remove button.
  Widget _buildFactRow(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    ColorScheme colorScheme,
    Category category,
    FactExpense fact,
    NumberFormat format,
  ) {
    return ListTile(
      title: Text(
        format.format(fact.amount),
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: TaggedComment(
        fact.description,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: IconButton(
        icon: Icon(
          Icons.close_rounded,
          size: 18,
          color: colorScheme.error.withValues(alpha: 0.7),
        ),
        tooltip: category.type == CategoryType.income
            ? context.l10n.categoryDetailRemoveIncome
            : context.l10n.categoryDetailRemoveExpense,
        onPressed: () {
          ref
              .read(periodProvider(periodId).notifier)
              .removeFactExpense(categoryId, fact.id);
        },
      ),
    );
  }

  /// The amount, comment and + row that records a payment.
  Widget _buildQuickAddRow(
    BuildContext context,
    WidgetRef ref,
    ColorScheme colorScheme,
    Category category,
    TextEditingController amountController,
    TextEditingController commentController,
    FocusNode amountFocusNode,
    ScrollController factScrollController,
    Key key,
  ) {
    final l10n = context.l10n;
    final commentLabel = category.type == CategoryType.income
        ? l10n.categoryDetailIncomeCommentLabel
        : l10n.categoryDetailCommentLabel;
    return Container(
      key: key,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: colorScheme.outlineVariant, width: 0.5),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: AmountField(
              controller: amountController,
              focusNode: amountFocusNode,
              decoration: InputDecoration(
                labelText: l10n.categoryDetailAmountLabel,
              ),
              onSubmitted: (_) {
                _submitExpense(
                  context,
                  ref,
                  amountController,
                  commentController,
                  scrollController: factScrollController,
                );
                amountFocusNode.requestFocus();
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            // The button is centred on the comment field, which never shows an
            // error: a refused amount grows its own field only.
            child: Row(
              children: [
                Expanded(
                  // A floating label is drawn on one line: where a language's
                  // label is wider than the field, the tooltip shows it whole.
                  child: Tooltip(
                    message: commentLabel,
                    child: TextField(
                      controller: commentController,
                      decoration: InputDecoration(labelText: commentLabel),
                      onSubmitted: (_) {
                        _submitExpense(
                          context,
                          ref,
                          amountController,
                          commentController,
                          scrollController: factScrollController,
                        );
                        amountFocusNode.requestFocus();
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FloatingActionButton.small(
                  onPressed: () => _submitExpense(
                    context,
                    ref,
                    amountController,
                    commentController,
                    scrollController: factScrollController,
                  ),
                  child: const Icon(Icons.add_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _submitExpense(
    BuildContext context,
    WidgetRef ref,
    TextEditingController amountCtrl,
    TextEditingController commentCtrl, {
    ScrollController? scrollController,
  }) {
    if (AmountField.refuses(context, amountCtrl)) return;
    final amount = AmountField.amountIn(context, amountCtrl);
    if (amount == null || amount <= 0) return;

    final comment = commentCtrl.text.trim();

    final expense = FactExpense(
      id: const Uuid().v4(),
      amount: amount,
      description: comment.isEmpty ? null : comment,
      timestamp: DateTime.now(),
    );

    ref
        .read(periodProvider(periodId).notifier)
        .addFactExpense(categoryId, expense);

    amountCtrl.clear();
    commentCtrl.clear();

    // Scroll to the new payment once the list has rebuilt.
    if (scrollController != null && scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToEnd(scrollController),
      );
    }
  }

  /// Scrolls [controller] to the end of its list, and again if the end
  /// moved meanwhile. A lazily built list learns that a row was appended
  /// below the screen only once it lays out that far, so the end it reports
  /// at first is a row short and the new payment stayed just out of view.
  Future<void> _scrollToEnd(ScrollController controller) async {
    for (var hop = 0; hop < 3 && controller.hasClients; hop++) {
      final position = controller.position;
      final target = position.maxScrollExtent;
      if (position.pixels >= target) return;
      await position.animateTo(
        target,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
      // A resize that switched layouts swapped the list: go on in the new one.
      if (!controller.hasClients || controller.position != position) continue;
      // A drag or the wheel cut the hop short: the list stays where the user
      // put it.
      if ((position.pixels - target).abs() > 0.5) return;
    }
  }
}

String _plannedTitle(AppLocalizations l10n, Category c) =>
    c.type == CategoryType.income
    ? l10n.categoryDetailPlannedIncomesTitle
    : l10n.categoryDetailPlannedExpensesTitle;

String _actualTitle(AppLocalizations l10n, Category c) =>
    c.type == CategoryType.income
    ? l10n.categoryDetailActualIncomeTitle
    : l10n.categoryDetailActualSpendingTitle;

String _noPlannedText(AppLocalizations l10n, Category c) =>
    c.type == CategoryType.income
    ? l10n.categoryDetailNoPlannedIncomes
    : l10n.categoryDetailNoPlannedExpenses;

String _noActualText(AppLocalizations l10n, Category c) =>
    c.type == CategoryType.income
    ? l10n.categoryDetailNoActualIncome
    : l10n.categoryDetailNoActualSpending;
