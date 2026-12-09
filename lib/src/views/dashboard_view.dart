import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../app_theme.dart';
import '../components/category_tile.dart';
import '../components/period_dialogs.dart';
import '../components/period_load_warning.dart';
import '../components/summary_card.dart';
import '../components/top_tags_card.dart';
import '../components/vault_banners.dart';
import '../logic/payment_tags.dart';
import '../logic/period_extensions.dart';
import '../logic/period_stats.dart';
import '../providers/all_periods_provider.dart';
import '../providers/current_period_provider.dart';
import '../providers/open_vault_provider.dart';
import '../providers/period_stats_provider.dart';
import '../providers/repository_provider.dart';
import '../providers/vaults_provider.dart';
import '../models/models.dart';
import '../storage/period_repository.dart';
import '../sync/sync_status.dart';

/// The main dashboard showing period summary and category breakdown.
class DashboardView extends ConsumerWidget {
  /// When non-null, displays a historical period rather than the current one.
  final String? periodId;

  const DashboardView({super.key, this.periodId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // When viewing a historical period, load it from allPeriodsProvider
    // instead of currentPeriodProvider.
    final AsyncValue<Period?> periodAsync;
    if (periodId != null) {
      periodAsync = ref
          .watch(allPeriodsProvider)
          .whenData(
            (periods) => periods.cast<Period?>().firstWhere(
              (p) => p!.id == periodId,
              orElse: () => null,
            ),
          );
    } else {
      periodAsync = ref.watch(currentPeriodProvider);
    }

    final statsAsync = ref.watch(periodStatsProvider);
    final allPeriodsAsync = ref.watch(allPeriodsProvider);

    // Period files that could not be parsed. Surfaced as a banner above every
    // branch below, including the empty state — otherwise a folder of broken
    // files looks identical to a folder with no periods at all.
    final loadFailures =
        ref.watch(periodLoadFailuresProvider).value ??
        const <PeriodLoadFailure>[];

    final openVault = ref.watch(openVaultProvider).value;
    final brokenRegistryFile = ref
        .watch(vaultsProvider)
        .value
        ?.brokenRegistryFile;
    final syncStatus = ref.watch(currentSyncStatusProvider);
    final attentionVaultId =
        syncStatus != null &&
            syncStatus.state == SyncState.error &&
            syncStatus.needsAttention
        ? openVault?.vault.id
        : null;

    final body = periodAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => err is VaultUnavailable
          ? _buildVaultUnavailable(context, err.message, openVault?.vault.id)
          : Center(child: Text('Error: $err')),
      data: (period) {
        if (period == null) {
          return _buildEmptyState(context, ref);
        }

        // Compute the effective end date from the full list of periods.
        final allPeriods = allPeriodsAsync.value ?? [];
        final endDate = effectiveEndDate(period, allPeriods);

        // For current period use the existing stats provider;
        // for historical periods compute stats inline.
        final PeriodStats? stats;
        if (periodId != null) {
          stats = periodStatsFor(
            period: period,
            allPeriods: allPeriods,
            now: DateTime.now(),
          );
        } else {
          stats = statsAsync.value;
        }
        if (stats == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final tagTotals = topTags(
          period: period,
          allPeriods: allPeriods,
          limit: TopTagsCard.maxTags,
        );

        final currencyFormatter = NumberFormat.simpleCurrency(
          name: period.baseCurrency,
          decimalDigits: 0,
        );

        Color budgetColor;
        Color budgetBgColor;
        if (stats.totalIncome > 0) {
          if (stats.totalBudget > stats.totalIncome) {
            budgetColor = colorScheme.error;
            budgetBgColor = AppTheme.cardCoral;
          } else if (stats.totalBudget >= stats.totalIncome * 0.8) {
            budgetColor = colorScheme.primary;
            budgetBgColor = AppTheme.cardGold;
          } else {
            budgetColor = const Color(0xFF6ABF69);
            budgetBgColor = AppTheme.cardGreen;
          }
        } else {
          budgetColor = colorScheme.primary;
          budgetBgColor = AppTheme.cardGold;
        }

        Color spentColor;
        Color spentBgColor;
        if (stats.totalFactIncome > 0) {
          if (stats.totalSpent > stats.totalFactIncome) {
            spentColor = colorScheme.error;
            spentBgColor = AppTheme.cardCoral;
          } else if (stats.totalSpent >= stats.totalFactIncome * 0.8) {
            spentColor = colorScheme.primary;
            spentBgColor = AppTheme.cardGold;
          } else {
            spentColor = const Color(0xFF6ABF69);
            spentBgColor = AppTheme.cardGreen;
          }
        } else {
          spentColor = colorScheme.secondary;
          spentBgColor = AppTheme.cardTeal;
        }

        Color remainingColor;
        Color remainingBgColor;
        if (stats.totalFactIncome > 0 &&
            stats.remainingFreeBalance >= stats.totalFactIncome * 0.2) {
          remainingColor = const Color(0xFF6ABF69);
          remainingBgColor = AppTheme.cardGreen;
        } else if (stats.remainingFreeBalance >= 0) {
          remainingColor = colorScheme.primary;
          remainingBgColor = AppTheme.cardGold;
        } else {
          remainingColor = colorScheme.error;
          remainingBgColor = AppTheme.cardCoral;
        }

        // Any overshoot is worth a look; past a tenth of the plan it is
        // the headline of the period.
        Color overspentColor;
        Color overspentBgColor;
        if (stats.totalOverspent <= 0) {
          overspentColor = const Color(0xFF6ABF69);
          overspentBgColor = AppTheme.cardGreen;
        } else if (stats.totalOverspent <= stats.totalBudget * 0.1) {
          overspentColor = colorScheme.primary;
          overspentBgColor = AppTheme.cardGold;
        } else {
          overspentColor = colorScheme.error;
          overspentBgColor = AppTheme.cardCoral;
        }
        final expenseCategoryCount = stats.categoryStats
            .where((c) => c.type != CategoryType.income)
            .length;
        final overspentSubtitle = stats.overBudgetCount == 0
            ? 'all categories within limit'
            : '${stats.overBudgetCount} of $expenseCategoryCount categories over limit';

        final mandatoryCategories = stats.categoryStats
            .where((c) => c.type == CategoryType.mandatoryExpense)
            .toList();
        final optionalCategories = stats.categoryStats
            .where((c) => c.type == CategoryType.optionalExpense)
            .toList();
        final incomeCategories = stats.categoryStats
            .where((c) => c.type == CategoryType.income)
            .toList();

        final now = DateTime.now();
        String greeting;
        if (now.hour < 12) {
          greeting = 'Good Morning';
        } else if (now.hour < 17) {
          greeting = 'Good Afternoon';
        } else {
          greeting = 'Good Evening';
        }
        final dateStr = DateFormat(
          'MMMM d, h:mm a',
        ).format(period.lastModified);
        final headerPrefix = '$greeting • Last revised on $dateStr';

        final isActivePeriod =
            now.isAfter(period.startDate.subtract(const Duration(days: 1))) &&
            now.isBefore(endDate.add(const Duration(days: 1)));
        final periodLengthDays =
            endDate.difference(period.startDate).inDays + 1;
        final daysRemainingLabel = isActivePeriod
            ? '${endDate.difference(now).inDays + 1} days remaining'
            : '$periodLengthDays days';

        // The effective period ID for building routes.
        final effectivePeriodId = period.id;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
          child: ListView(
            children: [
              // ─── Header ───────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          headerPrefix,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          period.name,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${DateFormat('MMM d').format(period.startDate)} – ${DateFormat('MMM d').format(endDate)} • $daysRemainingLabel',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    // Three-dots dropdown menu replacing the old
                    // "Next Period" button.
                    PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      tooltip: 'Period actions',
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onSelected: (value) {
                        if (value == 'edit_period') {
                          showEditPeriodDialog(
                            context,
                            ref,
                            period: period,
                            allPeriods: allPeriods,
                          );
                        } else if (value == 'manage_categories') {
                          context.go('/period/$effectivePeriodId/categories');
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'edit_period',
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_calendar_rounded,
                                size: 18,
                                color: colorScheme.onSurface,
                              ),
                              const SizedBox(width: 10),
                              const Text('Edit Period'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'manage_categories',
                          child: Row(
                            children: [
                              Icon(
                                Icons.category_rounded,
                                size: 18,
                                color: colorScheme.onSurface,
                              ),
                              const SizedBox(width: 10),
                              const Text('Manage Categories'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ─── Summary Cards ────────────────────────────────
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: 260,
                    child: SummaryCard(
                      title: 'Total Budget (plan)',
                      amount: currencyFormatter.format(stats.totalBudget),
                      subtitle:
                          'of ${currencyFormatter.format(stats.totalIncome)}',
                      tooltip:
                          'Your total planned expenses compared to your planned income. Colors indicate your planned budget safety margin.',
                      icon: Icons.account_balance_wallet_rounded,
                      color: budgetColor,
                      backgroundColor: budgetBgColor,
                    ),
                  ),
                  SizedBox(
                    width: 260,
                    child: SummaryCard(
                      title: 'Total Spent (fact)',
                      amount: currencyFormatter.format(stats.totalSpent),
                      subtitle:
                          'vs ${currencyFormatter.format(stats.totalFactIncome)} income',
                      tooltip:
                          'Your actual total spending so far compared to your actual income received. Colors indicate your current spending safety margin.',
                      icon: Icons.shopping_cart_rounded,
                      color: spentColor,
                      backgroundColor: spentBgColor,
                    ),
                  ),
                  SizedBox(
                    width: 260,
                    child: SummaryCard(
                      title: 'Over Budget',
                      amount: currencyFormatter.format(stats.totalOverspent),
                      subtitle: overspentSubtitle,
                      tooltip:
                          'How far you are over plan: the sum of what each category has spent beyond its own limit. Categories still under their limit do not offset it, so this is the money you had to find beyond the plan.',
                      icon: Icons.local_fire_department_rounded,
                      color: overspentColor,
                      backgroundColor: overspentBgColor,
                    ),
                  ),
                  SizedBox(
                    width: 260,
                    child: SummaryCard(
                      title: 'Free Money',
                      amount: currencyFormatter.format(
                        stats.remainingFreeBalance,
                      ),
                      subtitle: 'fact income – plan expenses',
                      tooltip:
                          'The absolute free balance strictly available to you right now. Calculated as actual income received minus total planned expenses required for the period.',
                      icon: Icons.savings_rounded,
                      color: remainingColor,
                      backgroundColor: remainingBgColor,
                    ),
                  ),
                  if (tagTotals.isNotEmpty)
                    SizedBox(width: 260, child: TopTagsCard(tags: tagTotals)),
                ],
              ),

              const SizedBox(height: 36),

              // ─── Categories ───────────────────────────────────
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 800;

                  final mandatorySection = _buildCategorySection(
                    context,
                    'Mandatory Expenses',
                    Icons.lock_rounded,
                    mandatoryCategories,
                    currencyFormatter,
                    effectivePeriodId,
                  );
                  final optionalSection = _buildCategorySection(
                    context,
                    'Optional Living Pool',
                    Icons.spa_rounded,
                    optionalCategories,
                    currencyFormatter,
                    effectivePeriodId,
                  );

                  final incomeSection = _buildCategorySection(
                    context,
                    'Incomes',
                    Icons.arrow_downward_rounded,
                    incomeCategories,
                    currencyFormatter,
                    effectivePeriodId,
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              mandatorySection,
                              if (incomeCategories.isNotEmpty)
                                const SizedBox(height: 24),
                              incomeSection,
                            ],
                          ),
                        ),
                        const SizedBox(width: 32),
                        Expanded(child: optionalSection),
                      ],
                    );
                  } else {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        mandatorySection,
                        const SizedBox(height: 24),
                        optionalSection,
                        if (incomeCategories.isNotEmpty)
                          const SizedBox(height: 24),
                        incomeSection,
                      ],
                    );
                  }
                },
              ),

              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );

    return Scaffold(
      body: Column(
        children: [
          if (brokenRegistryFile != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: BrokenRegistryBanner(
                brokenFile: brokenRegistryFile,
                onDismiss: () => ref
                    .read(vaultsProvider.notifier)
                    .dismissBrokenRegistryNotice(),
              ),
            ),
          if (attentionVaultId != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: SyncAttentionBanner(
                message: syncStatus!.lastError ?? 'Sync needs your attention.',
                pendingChanges: syncStatus.dirtyCount,
                onOpenSettings: () =>
                    context.go('/settings/vaults/$attentionVaultId/edit'),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: PeriodLoadBanner(
              failures: loadFailures,
              onViewDetails: () => context.go('/settings'),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  /// Empty-state when no period exists.
  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              size: 40,
              color: colorScheme.primary.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Welcome to FlatPlan',
            style: theme.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No active tracking period found.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => showNewPeriodDialog(context, ref),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create first period'),
          ),
        ],
      ),
    );
  }

  /// The selected vault cannot be opened. Explains why and points at the
  /// vault's settings; other vaults stay reachable from the sidebar.
  Widget _buildVaultUnavailable(
    BuildContext context,
    String message,
    String? vaultId,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: colorScheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.folder_off_outlined,
                size: 40,
                color: colorScheme.error.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Vault unavailable',
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            VaultAccessBanner(message: message),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => GoRouter.of(context).go(
                vaultId == null
                    ? '/settings/vaults'
                    : '/settings/vaults/$vaultId/edit',
              ),
              icon: const Icon(Icons.settings_rounded),
              label: const Text('Open vault settings'),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a titled section of category tiles with a left accent icon.
  ///
  /// The [effectivePeriodId] is used to build period-scoped navigation
  /// routes so that clicking a tile navigates to the correct period's
  /// category detail view.
  Widget _buildCategorySection(
    BuildContext context,
    String title,
    IconData sectionIcon,
    List<CategoryStats> cats,
    NumberFormat formatter,
    String effectivePeriodId,
  ) {
    if (cats.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final totalFact = cats.fold<double>(0, (sum, cat) => sum + cat.totalSpent);
    final totalPlanned = cats.fold<double>(0, (sum, cat) => sum + cat.limit);

    final money = NumberFormat.simpleCurrency(
      name: formatter.currencyName,
      decimalDigits: 0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16, left: 4, right: 8),
          child: Row(
            children: [
              Icon(sectionIcon, size: 18, color: colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                '${formatter.format(totalFact)} / ${formatter.format(totalPlanned)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        ...cats.map(
          (c) => CategoryTile(
            title: c.name,
            spentAmount: formatter.format(c.totalSpent),
            limitAmount: formatter.format(c.limit),
            heatPercentage: c.heatPercentage,
            isOverBudget: c.isOverBudget,
            isIncome: c.type == CategoryType.income,
            plannedExceedsLimit: c.plannedExceedsLimit,
            plannedExpenseStatuses: c.plannedExpenseStatuses,
            dailyAllowanceAmount:
                c.isDailyAllowance && c.dailyAllowanceAmount != null
                ? money.format(c.dailyAllowanceAmount)
                : null,
            safeBasketAmount: c.basket != null
                ? money.format(c.basket!.safeBasket)
                : null,
            typicalLine: c.typical != null
                ? 'usually ${money.format(c.typical!.amount)}, '
                      'about one every ${c.typical!.everyDays} '
                      '${c.typical!.everyDays == 1 ? 'day' : 'days'}'
                : null,
            trendLine: c.trend != null
                ? 'averaging ${money.format(c.trend!.recentDailyRate)}/day'
                      '${c.trend!.isOverProjected ? ' — heading ${money.format(c.trend!.overshoot)} over' : ' — within budget'}'
                : null,
            isOverProjected: c.trend?.isOverProjected ?? false,
            pastPaceLine: c.averageDailySpent != null
                ? 'averaged ${money.format(c.averageDailySpent)}/day'
                      '${c.plannedDailyPace != null ? ' of ${money.format(c.plannedDailyPace)}/day planned' : ''}'
                : null,
            isOverPace: c.isOverPace,
            onTap: () => context.go(
              '/period/$effectivePeriodId/category/${c.categoryId}',
            ),
          ),
        ),
      ],
    );
  }
}
