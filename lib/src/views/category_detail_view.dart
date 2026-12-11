import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../components/category_dialog.dart';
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
          error: (err, stack) => Center(child: Text('Error: $err')),
          data: (period) {
            if (period == null) {
              return const Center(child: Text('Period not found.'));
            }

            final category = period.categories
                .where((c) => c.id == categoryId)
                .firstOrNull;
            if (category == null) {
              return const Center(child: Text('Category not found.'));
            }

            // Stats for this specific period, not whichever one is current.
            final catStats = categoryStatsFor(
              category: category,
              period: period,
              endDate: effectiveEndDate(period, allPeriods),
              allPeriods: allPeriods,
              now: DateTime.now(),
            );

            final format = NumberFormat.simpleCurrency(
              name: period.baseCurrency,
            );

            return Column(
              children: [
                // ─── Header ─────────────────────────────────────────
                _buildHeader(
                  context,
                  ref,
                  theme,
                  colorScheme,
                  period,
                  category,
                  catStats,
                  format,
                ),

                // ─── Content ────────────────────────────────────────
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < categoryStackBreakpoint) {
                        return _buildStackedBody(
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
                        );
                      }
                      return Row(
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
                      );
                    },
                  ),
                ),
              ],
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
    NumberFormat format,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(color: colorScheme.outlineVariant, width: 0.5),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final headerWidth = constraints.maxWidth;
          return Row(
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
                                ? 'Received: ${format.format(catStats.totalSpent)} / Expected: ${format.format(catStats.limit)}'
                                : 'Spent: ${format.format(catStats.totalSpent)} / Limit: ${format.format(catStats.limit)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (catStats.plannedExceedsLimit) ...[
                          const SizedBox(width: 6),
                          const Tooltip(
                            message: 'Planned expenses exceed the limit',
                            child: Icon(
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

              // Actions & Remaining badge. Capped at half the header: the lines
              // under the badge can be long, and uncapped they took all the width
              // they wanted, leaving the title too little on a narrow window.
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
                            theme,
                            colorScheme,
                            category,
                            catStats,
                            format,
                          ),
                        ),
                      ],
                    ),
                    if (catStats.isDailyAllowance &&
                        (catStats.dailyAllowanceAmount != null ||
                            catStats.averageDailySpent != null)) ...[
                      const SizedBox(height: 8),
                      _buildDailyAllowanceRow(
                        theme,
                        colorScheme,
                        period,
                        catStats,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRemainingBadge(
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
        ? 'Extra: ${format.format(catStats.remaining.abs())}'
        : 'Remaining: ${format.format(catStats.remaining)}';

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

  Widget _buildDailyAllowanceRow(
    ThemeData theme,
    ColorScheme colorScheme,
    Period period,
    CategoryStats catStats,
  ) {
    final roundedFormat = NumberFormat.simpleCurrency(
      name: period.baseCurrency,
      decimalDigits: 0,
    );
    final basket = catStats.basket;
    final trend = catStats.trend;
    final typical = catStats.typical;
    final average = catStats.averageDailySpent;
    final planned = catStats.plannedDailyPace;
    final dailyColor = catStats.isOverPace
        ? colorScheme.error
        : colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.today_rounded, size: 14, color: dailyColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                average != null
                    ? 'Averaged ${roundedFormat.format(average)} / day'
                          '${planned != null ? ' of ${roundedFormat.format(planned)} / day planned' : ''}'
                    : basket != null
                    ? '${roundedFormat.format(basket.safeBasket)} safe per shop · ${roundedFormat.format(catStats.dailyAllowanceAmount)} / day left'
                    : '${roundedFormat.format(catStats.dailyAllowanceAmount)} / day left',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: dailyColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        if (basket != null) ...[
          const SizedBox(height: 6),
          Text(
            'Reserved for small purchases: '
            '${roundedFormat.format(basket.snackReserve)} '
            '(${(basket.stats.snackShare * 100).round()}% historically)',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            // One decimal, not a rounded count: this screen exists so the
            // safe-per-shop figure can be checked by hand, and the headline
            // divides by the unrounded trips left. Rounding here made the
            // two disagree by as much as 40%. A decimal count takes the
            // plural, so "1.0 shops" is correct; the stray singular only
            // ever came from the rounding.
            'Left for shops: ${roundedFormat.format(basket.basketBudget)} '
            'across ${basket.tripsLeft.toStringAsFixed(1)} shops, '
            '${_cadenceSentence(basket.stats.tripSpacingDays)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            'Usual shop ${roundedFormat.format(basket.stats.usualBasket)}, '
            'from the last ${basket.stats.periodsUsed} periods',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (basket == null && typical != null) ...[
          const SizedBox(height: 6),
          Text(
            'A typical purchase is ${roundedFormat.format(typical.amount)}; '
            'the budget left affords one every '
            '${typical.everyDays == 1 ? 'day' : '${typical.everyDays} days'} '
            '(from ${typical.purchasesUsed} past purchases)',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (trend != null) ...[
          const SizedBox(height: 6),
          Text(
            'Averaging ${roundedFormat.format(trend.recentDailyRate)} / day '
            'last period — projected ${roundedFormat.format(trend.projectedTotal)}'
            '${trend.isOverProjected ? ', ${roundedFormat.format(trend.overshoot)} over budget' : ', within budget'}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: trend.isOverProjected
                  ? colorScheme.error
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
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
                      _plannedTitle(category),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  _buildAddPlannedButton(context, ref, colorScheme),
                ],
              ),
            ),
            Expanded(
              child: category.plannedExpenses.isEmpty
                  ? Center(
                      child: Text(
                        _noPlannedText(category),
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
                              '${isIncome ? 'received' : 'paid'} '
                              '${format.format(paidAmount)}',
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
                  tooltip: 'Edit',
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
                  ),
                ),
                // Remove button
                IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: colorScheme.error.withValues(alpha: 0.7),
                  ),
                  tooltip: 'Remove',
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Remove Planned Expense?'),
                        content: Text(
                          'This will remove "${planned.description}" and any linked actual record.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Remove'),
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
      formatDueDate(planned.dueDate),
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
    GlobalKey quickAddKey,
  ) {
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
              SliverMainAxisGroup(
                slivers: [
                  PinnedHeaderSliver(
                    child: _buildSectionBand(
                      theme: theme,
                      colorScheme: colorScheme,
                      icon: Icons.checklist_rounded,
                      accent: colorScheme.primary,
                      title: _plannedTitle(category),
                      trailing: _buildAddPlannedButton(
                        context,
                        ref,
                        colorScheme,
                      ),
                    ),
                  ),
                  if (category.plannedExpenses.isEmpty)
                    emptyText(_noPlannedText(category))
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
                      title: _actualTitle(category),
                    ),
                  ),
                  if (category.factExpenses.isEmpty)
                    emptyText(_noActualText(category))
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      sliver: SliverList.builder(
                        itemCount: category.factExpenses.length,
                        itemBuilder: (context, index) => _buildFactRow(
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
          ref,
          colorScheme,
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
                    _actualTitle(category),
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
                      _noActualText(category),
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
            ref,
            colorScheme,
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
            ? 'Remove income'
            : 'Remove expense',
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
    WidgetRef ref,
    ColorScheme colorScheme,
    TextEditingController amountController,
    TextEditingController commentController,
    FocusNode amountFocusNode,
    ScrollController factScrollController,
    Key key,
  ) {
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
        children: [
          Expanded(
            flex: 1,
            child: TextField(
              controller: amountController,
              focusNode: amountFocusNode,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Amount'),
              onSubmitted: (_) {
                _submitExpense(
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
            child: TextField(
              controller: commentController,
              decoration: const InputDecoration(
                labelText: 'Comment / Merchant (Optional)',
              ),
              onSubmitted: (_) {
                _submitExpense(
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
          FloatingActionButton.small(
            onPressed: () => _submitExpense(
              ref,
              amountController,
              commentController,
              scrollController: factScrollController,
            ),
            child: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }

  void _submitExpense(
    WidgetRef ref,
    TextEditingController amountCtrl,
    TextEditingController commentCtrl, {
    ScrollController? scrollController,
  }) {
    final text = amountCtrl.text.replaceAll(',', '.');
    final amount = double.tryParse(text);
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

/// "one every day", "one every 2 days", "one every 2.5 days" — a decimal
/// only when the cadence is not a whole number of days, so a one-day
/// cadence does not read as "one every 1.0 days".
String _cadenceSentence(double days) {
  if (days == 1) return 'one every day';
  final text = days == days.roundToDouble()
      ? days.toStringAsFixed(0)
      : days.toStringAsFixed(1);
  return 'one every $text days';
}

String _plannedTitle(Category c) =>
    c.type == CategoryType.income ? 'Planned Incomes' : 'Planned Expenses';

String _actualTitle(Category c) =>
    c.type == CategoryType.income ? 'Actual Income' : 'Actual Spending';

String _noPlannedText(Category c) => c.type == CategoryType.income
    ? 'No planned incomes.'
    : 'No planned expenses.';

String _noActualText(Category c) => c.type == CategoryType.income
    ? 'No actual income yet.'
    : 'No actual spending yet.';
