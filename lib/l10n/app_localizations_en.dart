// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageName => 'English';

  @override
  String get shellNavToday => 'Today';

  @override
  String get shellNavStats => 'Stats';

  @override
  String get shellNextPeriod => 'Next period';

  @override
  String get shellNavSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsVaultTitle => 'Vault';

  @override
  String settingsVaultOpenError({required String detail}) {
    return 'Error opening vault: $detail';
  }

  @override
  String settingsRemoteVaultLocation({required String kind}) {
    return '$kind vault';
  }

  @override
  String get settingsVaultHint =>
      'A vault is a folder of period files. Switch or manage vaults from the bottom of the sidebar.';

  @override
  String get settingsManageVaults => 'Manage vaults';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String settingsLanguageSystem({required String language}) {
    return 'System ($language)';
  }

  @override
  String get settingsLanguageHint =>
      'FlatPlan follows your system language unless you pick one here.';

  @override
  String get settingsAiTitle => 'AI Insights Data';

  @override
  String get settingsAiStatsToggle => 'Generate current period stats';

  @override
  String get settingsAiStatsHint =>
      'Writes a current_stats.md snapshot next to your period files on every change, ready to feed AI spending insights. Disabling removes the file.';

  @override
  String get settingsTrackingTitle => 'Active Tracking Instance';

  @override
  String settingsCurrentPeriod({required String name}) {
    return 'Current Period: $name';
  }

  @override
  String settingsBaseCurrency({required String value}) {
    return 'Base Currency: $value';
  }

  @override
  String settingsTotalCategories({required String value}) {
    return 'Total Categories: $value';
  }

  @override
  String get settingsNoPeriodTitle => 'No active period found.';

  @override
  String get settingsNoPeriodHint =>
      'You need to generate or load a period template to begin tracking.';

  @override
  String get settingsAboutTitle => 'About';

  @override
  String get settingsAboutDescription =>
      'FlatPlan is a local-first budgeting application.';

  @override
  String settingsVersion({required String version}) {
    return 'Version: $version';
  }

  @override
  String get settingsLicenses => 'Open-source licenses';

  @override
  String get dashboardGreetingMorning => 'Good Morning';

  @override
  String get dashboardGreetingAfternoon => 'Good Afternoon';

  @override
  String get dashboardGreetingEvening => 'Good Evening';

  @override
  String dashboardGreetingSubtitle({
    required String greeting,
    required String date,
  }) {
    return '$greeting • Last revised on $date';
  }

  @override
  String dashboardPeriodDates({required String start, required String end}) {
    return '$start – $end';
  }

  @override
  String dashboardDaysRemaining({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days remaining',
      one: '$count day remaining',
    );
    return '$_temp0';
  }

  @override
  String dashboardPeriodLength({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get dashboardPeriodActions => 'Period actions';

  @override
  String get dashboardEditPeriod => 'Edit Period';

  @override
  String get dashboardManageCategories => 'Manage Categories';

  @override
  String get dashboardBudgetTitle => 'Total Budget (plan)';

  @override
  String dashboardBudgetOf({required String amount}) {
    return 'of $amount';
  }

  @override
  String get dashboardBudgetTooltip =>
      'Your total planned expenses compared to your planned income. Colors indicate your planned budget safety margin.';

  @override
  String get dashboardSpentTitle => 'Total Spent (fact)';

  @override
  String dashboardSpentVsIncome({required String amount}) {
    return 'vs $amount income';
  }

  @override
  String get dashboardSpentTooltip =>
      'Your actual total spending so far compared to your actual income received. Colors indicate your current spending safety margin.';

  @override
  String get dashboardOverBudgetTitle => 'Over Budget';

  @override
  String get dashboardOverBudgetNone => 'all categories within limit';

  @override
  String dashboardOverBudgetCount({required int over, required int total}) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$over of $total categories over limit',
      one: '$over of $total category over limit',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOverBudgetTooltip =>
      'How far you are over plan: the sum of what each category has spent beyond its own limit. Categories still under their limit do not offset it, so this is the money you had to find beyond the plan.';

  @override
  String get dashboardFreeMoneyTitle => 'Free Money';

  @override
  String get dashboardFreeMoneySubtitle => 'fact income – plan expenses';

  @override
  String get dashboardFreeMoneyTooltip =>
      'The absolute free balance strictly available to you right now. Calculated as actual income received minus total planned expenses required for the period.';

  @override
  String get dashboardSectionMandatory => 'Mandatory Expenses';

  @override
  String get dashboardSectionOptional => 'Optional Living Pool';

  @override
  String get dashboardSectionIncomes => 'Incomes';

  @override
  String dashboardTypicalLine({required String amount, required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'about one every $days days',
      one: 'about one every day',
    );
    return 'usually $amount, $_temp0';
  }

  @override
  String dashboardTrendOver({required String rate, required String overshoot}) {
    return 'averaging $rate/day — heading $overshoot over';
  }

  @override
  String dashboardTrendWithin({required String rate}) {
    return 'averaging $rate/day — within budget';
  }

  @override
  String dashboardPastPace({required String average, required String planned}) {
    return 'averaged $average/day of $planned/day planned';
  }

  @override
  String dashboardPastPaceUnplanned({required String average}) {
    return 'averaged $average/day';
  }

  @override
  String get dashboardSyncAttention => 'Sync needs your attention.';

  @override
  String get dashboardWelcomeTitle => 'Welcome to FlatPlan';

  @override
  String get dashboardNoPeriod => 'No active tracking period found.';

  @override
  String get dashboardCreateFirstPeriod => 'Create first period';

  @override
  String get dashboardVaultUnavailable => 'Vault unavailable';

  @override
  String get dashboardOpenVaultSettings => 'Open vault settings';

  @override
  String get dashboardCheckAgain => 'Check again';

  @override
  String get dashboardEmptyFolderHint =>
      'If you emptied the folder on purpose, FlatPlan can start again in it.';

  @override
  String get dashboardUseEmptyFolder => 'Use this folder as it is';

  @override
  String get commonPlannedExceedsLimit => 'Planned expenses exceed the limit';

  @override
  String get commonPlannedIncomeExceedsExpected =>
      'Planned incomes exceed the expected amount';

  @override
  String categoryTileDailyLeft({required String amount}) {
    return '$amount / day left';
  }

  @override
  String categoryTileSafePerShop({required String amount}) {
    return '$amount safe per shop';
  }

  @override
  String get categoryTilePlannedCompleted => 'Planned Expense: completed';

  @override
  String get categoryTilePlannedPending => 'Planned Expense: pending';

  @override
  String get categoryTilePlannedOverdue => 'Planned Expense: overdue';

  @override
  String get categoryTilePlannedIncomeReceived => 'Planned Income: received';

  @override
  String get categoryTilePlannedIncomePending => 'Planned Income: pending';

  @override
  String get categoryTilePlannedIncomeOverdue => 'Planned Income: overdue';

  @override
  String periodLoadBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count period files could not be read',
      one: '$count period file could not be read',
    );
    return '$_temp0';
  }

  @override
  String get periodLoadViewDetails => 'View details';

  @override
  String get periodLoadListHint =>
      'These files are in the periods folder but could not be read. They are left untouched — fix or remove them and restart the app.';

  @override
  String periodCopiesBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copies of period files are in the vault',
      one: '$count copy of a period file is in the vault',
    );
    return '$_temp0';
  }

  @override
  String get periodCopiesViewDetails => 'View copies';

  @override
  String get periodCopyListHintLocal =>
      'Each of these files holds a second version of a period: a sync client made it, or FlatPlan did when the period was changed in two places at once. FlatPlan shows the period from its main file and never deletes a copy. Compare each copy with the period, enter anything missing in FlatPlan, then delete the copy from the vault folder.';

  @override
  String get periodCopyListHintRemote =>
      'Each of these files holds a second version of a period: FlatPlan made it when the period was changed in two places at once. FlatPlan shows the period from its main file and never deletes a copy. Compare each copy with the period, enter anything missing in FlatPlan, then delete the copy from the vault\'s folder on the server: FlatPlan removes it from this device at the next sync.';

  @override
  String periodCopyOf({
    required String period,
    required String copyChanged,
    required String mainFile,
    required String mainChanged,
  }) {
    return 'Copy of \"$period\", changed $copyChanged · FlatPlan shows $mainFile, changed $mainChanged';
  }

  @override
  String get periodCopySameAsMain =>
      'Holds the same data as the period: you can delete it.';

  @override
  String periodSaveUnsaved({required String period, required String reason}) {
    return 'Changes to \"$period\" are not saved yet: $reason. FlatPlan keeps these changes and saves them when it can.';
  }

  @override
  String periodSaveReasonFolderMissing({required String path}) {
    return 'the vault folder \"$path\" cannot be found';
  }

  @override
  String periodSaveReasonVaultEmptied({required String path}) {
    return 'the vault folder \"$path\" has no period files any more';
  }

  @override
  String get periodSaveReasonVaultUnavailable => 'the vault cannot be opened';

  @override
  String periodSaveKeptMine({required String period, required String file}) {
    return '\"$period\" was also changed elsewhere. Your version is saved; the other one is kept in $file.';
  }

  @override
  String periodSaveKeptTheirs({required String period, required String file}) {
    return '\"$period\" was changed elsewhere more recently, and that version is shown. Your change is kept in $file.';
  }

  @override
  String periodSaveSavedAside({
    required String mainFile,
    required String period,
    required String file,
  }) {
    return '$mainFile could not be read or kept changing, so your change to \"$period\" was saved to $file instead.';
  }

  @override
  String periodSaveFailed({required String period, required String reason}) {
    return 'Changes to \"$period\" could not be saved yet: $reason. FlatPlan keeps these changes and tries again.';
  }

  @override
  String get periodSaveNotResponding =>
      'The vault folder is not responding. FlatPlan keeps your changes and saves them when it answers.';

  @override
  String periodLoadYamlInvalid({
    required int line,
    required int column,
    required String detail,
  }) {
    return 'line $line, column $column: $detail';
  }

  @override
  String get periodLoadNotAMapping => 'top level is not a mapping';

  @override
  String periodLoadFieldMissing({required int line, required String field}) {
    return 'line $line: missing field \"$field\"';
  }

  @override
  String periodLoadFieldInvalid({
    required int line,
    required String field,
    required String detail,
  }) {
    return 'line $line: invalid field \"$field\": $detail';
  }

  @override
  String get tagChipNoComment => 'No comment';

  @override
  String get topTagsTitle => 'Top tags';

  @override
  String get topTagsTooltip =>
      'Spending per #tag in payment comments: in this period, and in total across every period. A payment with several tags counts in full under each of them.';

  @override
  String get topTagsPeriodColumn => 'period';

  @override
  String get topTagsTotalColumn => 'total';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonAdd => 'Add';

  @override
  String commonAmountInvalid({required String example}) {
    return 'Enter a number, e.g. $example';
  }

  @override
  String commonLoadError({required String detail}) {
    return 'Error: $detail';
  }

  @override
  String get commonPeriodNotFound => 'Period not found.';

  @override
  String get categoryDetailCategoryNotFound => 'Category not found.';

  @override
  String categoryDetailSummaryExpense({
    required String spent,
    required String limit,
  }) {
    return 'Spent: $spent / Limit: $limit';
  }

  @override
  String categoryDetailSummaryIncome({
    required String received,
    required String expected,
  }) {
    return 'Received: $received / Expected: $expected';
  }

  @override
  String categoryDetailExtra({required String amount}) {
    return 'Extra: $amount';
  }

  @override
  String categoryDetailRemaining({required String amount}) {
    return 'Remaining: $amount';
  }

  @override
  String categoryDetailPaidAmount({required String amount}) {
    return 'paid $amount';
  }

  @override
  String categoryDetailReceivedAmount({required String amount}) {
    return 'received $amount';
  }

  @override
  String get categoryDetailEdit => 'Edit';

  @override
  String get categoryDetailRemove => 'Remove';

  @override
  String get categoryDetailRemovePlannedTitle => 'Remove Planned Expense?';

  @override
  String get categoryDetailRemovePlannedIncomeTitle => 'Remove Planned Income?';

  @override
  String categoryDetailRemovePlannedBody({required String description}) {
    return 'This will remove \"$description\" and any linked actual record.';
  }

  @override
  String get categoryDetailRemoveIncome => 'Remove income';

  @override
  String get categoryDetailRemoveExpense => 'Remove expense';

  @override
  String get categoryDetailAmountLabel => 'Amount';

  @override
  String get categoryDetailCommentLabel => 'Comment / Merchant (Optional)';

  @override
  String get categoryDetailIncomeCommentLabel => 'Comment / Source (Optional)';

  @override
  String get categoryDetailPlannedIncomesTitle => 'Planned Incomes';

  @override
  String get categoryDetailPlannedExpensesTitle => 'Planned Expenses';

  @override
  String get categoryDetailActualIncomeTitle => 'Actual Income';

  @override
  String get categoryDetailActualSpendingTitle => 'Actual Spending';

  @override
  String get categoryDetailNoPlannedIncomes => 'No planned incomes.';

  @override
  String get categoryDetailNoPlannedExpenses => 'No planned expenses.';

  @override
  String get categoryDetailNoActualIncome => 'No actual income yet.';

  @override
  String get categoryDetailNoActualSpending => 'No actual spending yet.';

  @override
  String get budgetScalePerDayLeft => 'per day left';

  @override
  String get budgetScaleAveragedPerDay => 'averaged per day';

  @override
  String budgetScalePlannedPerDay({required String amount}) {
    return '$amount / day planned';
  }

  @override
  String budgetScaleAmountPerDay({required String amount}) {
    return '$amount / day';
  }

  @override
  String budgetScaleOverLimit({required String amount}) {
    return '$amount over the limit';
  }

  @override
  String budgetScaleBasedOnPeriods({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Based on your last $count periods.',
      one: 'Based on your last $count period.',
    );
    return '$_temp0';
  }

  @override
  String get budgetScaleSafePerShop => 'safe per shop';

  @override
  String budgetScaleUsualShop({required String amount}) {
    return 'usual shop $amount';
  }

  @override
  String get budgetScaleTypicalPurchase => 'typical purchase';

  @override
  String budgetScaleLimit({required String amount}) {
    return 'Limit $amount';
  }

  @override
  String get budgetScaleBudgetRow => 'Budget';

  @override
  String get budgetScaleForecastRow => 'Forecast';

  @override
  String budgetScaleForecast({
    required String rate,
    required String projected,
    required String verdict,
  }) {
    return 'At last period\'s pace, $rate → $projected · $verdict';
  }

  @override
  String budgetScaleOverBudget({required String amount}) {
    return '$amount over budget';
  }

  @override
  String budgetScaleUnderLimit({required String amount}) {
    return '$amount under the limit';
  }

  @override
  String budgetScaleSpent({required String amount}) {
    return 'Spent $amount';
  }

  @override
  String budgetScaleReserveTooltip({required int share, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Small purchases took up to $share% of the budget in your last $count periods.',
      one:
          'Small purchases took up to $share% of the budget in your last $count period.',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleReserve({required String amount, required int share}) {
    return 'Small purchases $amount · $share% of limit';
  }

  @override
  String get budgetScaleReserveUsedUp => 'Small purchases reserve used up';

  @override
  String budgetScaleShops({
    required String amount,
    required String trips,
    required String basket,
    required String cadence,
  }) {
    return 'Shops $amount = $trips × $basket · $cadence';
  }

  @override
  String budgetScaleCadence({required num days}) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'one every $daysString days',
      one: 'one every day',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleRemaining({required String amount}) {
    return 'Remaining $amount';
  }

  @override
  String budgetScaleRemainingTypical({
    required String amount,
    required int count,
    required String typical,
    required int purchases,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      purchases,
      locale: localeName,
      other: '$purchases past purchases',
      one: '$purchases past purchase',
    );
    return 'Remaining $amount ≈ $count × $typical · from $_temp0';
  }

  @override
  String budgetScaleRemainingLessThanOne({
    required String amount,
    required String typical,
    required int purchases,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      purchases,
      locale: localeName,
      other: '$purchases past purchases',
      one: '$purchases past purchase',
    );
    return 'Remaining $amount < 1 × $typical · from $_temp0';
  }

  @override
  String get plannedPaymentTitlePaid => 'Mark as paid';

  @override
  String get plannedPaymentTitleReceived => 'Mark as received';

  @override
  String plannedPaymentPlanned({required String amount}) {
    return 'Planned $amount';
  }

  @override
  String get plannedPaymentAmountPaid => 'Amount paid';

  @override
  String get plannedPaymentAmountReceived => 'Amount received';

  @override
  String get plannedPaymentConfirmPaid => 'Mark paid';

  @override
  String get plannedPaymentConfirmReceived => 'Mark received';

  @override
  String get categoryEditorBackTooltip => 'Back to Period';

  @override
  String get categoryEditorTitle => 'Manage Categories';

  @override
  String get categoryEditorAddCategory => 'Add Category';

  @override
  String categoryEditorCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories configured',
      one: '$count category configured',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorEmptyTitle => 'No categories yet';

  @override
  String get categoryEditorEmptyHint => 'Tap \"Add Category\" to get started.';

  @override
  String get categoryEditorDeleteTitle => 'Delete Category';

  @override
  String categoryEditorDeleteBodyExpense({required String name}) {
    return 'Are you sure you want to delete \"$name\"? All planned and recorded expenses in this category will be lost.';
  }

  @override
  String categoryEditorDeleteBodyIncome({required String name}) {
    return 'Are you sure you want to delete \"$name\"? All planned and recorded incomes in this category will be lost.';
  }

  @override
  String get categoryEditorDeleteConfirm => 'Delete';

  @override
  String categoryEditorDeleted({required String name}) {
    return 'Category \"$name\" deleted';
  }

  @override
  String get categoryEditorBadgeMandatory => 'Mandatory';

  @override
  String get categoryEditorBadgeOptional => 'Optional';

  @override
  String get categoryEditorBadgeIncome => 'Income';

  @override
  String categoryEditorLimitBadge({required String amount}) {
    return '$amount limit';
  }

  @override
  String categoryEditorExpectedBadge({required String amount}) {
    return '$amount expected';
  }

  @override
  String get categoryEditorDailyAllowanceTooltip => 'Daily allowance enabled';

  @override
  String categoryEditorPlannedExpensesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planned expenses',
      one: '$count planned expense',
    );
    return '$_temp0';
  }

  @override
  String categoryEditorPlannedIncomesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planned incomes',
      one: '$count planned income',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorDeleteTooltip => 'Delete category';

  @override
  String get categoryDialogTitleEdit => 'Edit Category';

  @override
  String get categoryDialogTitleNew => 'New Category';

  @override
  String get categoryDialogNameLabel => 'Category Name';

  @override
  String get categoryDialogNameHint => 'e.g. Groceries, Rent';

  @override
  String get categoryDialogDescriptionLabel => 'Description (optional)';

  @override
  String get categoryDialogLimitLabel => 'Spending Limit (optional)';

  @override
  String get categoryDialogExpectedLabel => 'Expected Amount (optional)';

  @override
  String get categoryDialogLimitHint => 'e.g. 500.00';

  @override
  String get categoryDialogTypeLabel => 'Category Type';

  @override
  String get categoryDialogTypeMandatory => 'Mandatory Expense';

  @override
  String get categoryDialogTypeOptional => 'Optional Expense';

  @override
  String get categoryDialogTypeIncome => 'Income';

  @override
  String get categoryDialogDailyAllowance => 'Daily Allowance';

  @override
  String get categoryDialogDailyAllowanceHint =>
      'Show per-day remaining budget for this category.';

  @override
  String get categoryDialogThresholdLabel => 'Big-purchase threshold';

  @override
  String get categoryDialogThresholdHelper =>
      'Amounts at or above this count as a shop; below it as small incidental spending. Leave empty to skip the per-shop advice.';

  @override
  String categoryDialogThresholdHelperSuggested({required String amount}) {
    return 'Suggested from your history: $amount — amounts at or above this count as a shop; below it as small incidental spending. Leave empty to skip the per-shop advice.';
  }

  @override
  String categoryDialogUpdated({required String name}) {
    return 'Category \"$name\" updated';
  }

  @override
  String get categoryDialogRemovedElsewhere =>
      'This category was removed elsewhere, so the change was not applied';

  @override
  String categoryDialogAdded({required String name}) {
    return 'Category \"$name\" added';
  }

  @override
  String periodDialogCreated({required String name}) {
    return 'Period \"$name\" created!';
  }

  @override
  String periodDialogNotCreated({
    required String name,
    required String reason,
  }) {
    return 'Period \"$name\" was not created: $reason';
  }

  @override
  String periodDialogRolledOver({required String name}) {
    return 'Successfully rolled over to $name!';
  }

  @override
  String periodDialogUpdated({required String name}) {
    return 'Period \"$name\" updated.';
  }

  @override
  String get periodDialogStartDate => 'Start Date:';

  @override
  String get periodDialogEditTitle => 'Edit Period';

  @override
  String get periodDialogNameLabel => 'Period Name';

  @override
  String get periodDialogEditPreviousEnds =>
      'The previous period will end the day before this start date.';

  @override
  String periodDialogEditMovesPast({required String names}) {
    return 'This moves the period past $names. Periods run in start-date order, so the sidebar order and the current period may change.';
  }

  @override
  String periodDialogQuotedName({required String name}) {
    return '\"$name\"';
  }

  @override
  String periodDialogNamesAnd({required String rest, required String last}) {
    return '$rest and $last';
  }

  @override
  String get periodDialogCreateFirstTitle => 'Create First Period';

  @override
  String get periodDialogCreateFirstNameLabel =>
      'Period Name (e.g. February 2026)';

  @override
  String get periodDialogCurrencyLabel => 'Base Currency (e.g. EUR, USD)';

  @override
  String get periodDialogCreateFirstEndDate =>
      'End date is computed automatically: 30 days from start, or until the next period begins.';

  @override
  String get periodDialogCreateConfirm => 'Create';

  @override
  String get periodDialogGenerateTitle => 'Generate Next Period';

  @override
  String get periodDialogGenerateNameLabel =>
      'New Period Name (e.g. March 2026)';

  @override
  String periodDialogGenerateCarriedOver({required String template}) {
    return 'Categories and recurring planned payments are carried over from \"$template\". One-off payments and spending are not.';
  }

  @override
  String get periodDialogGeneratePreviousEnds =>
      'The previous period will automatically end the day before this start date.';

  @override
  String get periodDialogGenerateConfirm => 'Generate';

  @override
  String plannedExpenseDueDayOfMonth({
    required int day,
    required String ordinal,
  }) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'one': '${day}st of month',
      'two': '${day}nd of month',
      'few': '${day}rd of month',
      'other': '${day}th of month',
    });
    return '$_temp0';
  }

  @override
  String get plannedExpenseTitleEdit => 'Edit Planned Expense';

  @override
  String get plannedIncomeTitleEdit => 'Edit Planned Income';

  @override
  String get plannedExpenseTitleNew => 'New Planned Expense';

  @override
  String get plannedIncomeTitleNew => 'New Planned Income';

  @override
  String get plannedExpenseDescriptionLabel => 'Description';

  @override
  String get plannedExpenseDescriptionHint => 'e.g. Rent, Insurance';

  @override
  String get plannedIncomeDescriptionHint => 'e.g. Salary, Bonus';

  @override
  String get plannedExpenseAmountLabel => 'Amount';

  @override
  String get plannedExpenseAmountHint => 'e.g. 150.00';

  @override
  String get plannedExpenseDueDateTitle => 'Due Date';

  @override
  String get plannedIncomeDueDateTitle => 'Expected Date';

  @override
  String get plannedExpenseDueTypeDayOfMonth => 'Day of Month';

  @override
  String get plannedExpenseDueTypeExact => 'Exact Date';

  @override
  String get plannedExpenseDayLabel => 'Day (1-31)';

  @override
  String get plannedExpenseDateLabel => 'Date';

  @override
  String get plannedExpenseDatePlaceholder => 'Select a date';

  @override
  String plannedExpenseUpdated({required String description}) {
    return 'Planned expense \"$description\" updated';
  }

  @override
  String plannedIncomeUpdated({required String description}) {
    return 'Planned income \"$description\" updated';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'This planned expense was removed elsewhere, so the change was not applied';

  @override
  String get plannedIncomeRemovedElsewhere =>
      'This planned income was removed elsewhere, so the change was not applied';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Planned expense \"$description\" added';
  }

  @override
  String plannedIncomeAdded({required String description}) {
    return 'Planned income \"$description\" added';
  }

  @override
  String get statsTitle => 'Stats';

  @override
  String get statsNoPeriods => 'No periods to chart yet.';

  @override
  String get statsAllPeriods => 'All periods';

  @override
  String statsRangeSpan({required String start, required String end}) {
    return '$start – $end';
  }

  @override
  String get statsRangeTitle => 'Period range';

  @override
  String get statsRangeFromTo => 'From – to';

  @override
  String get statsRangeApply => 'Apply';

  @override
  String get statsSubjectAll => 'All (spent & earned)';

  @override
  String get statsGroupTotals => 'TOTALS';

  @override
  String get statsGroupExpenses => 'EXPENSES';

  @override
  String get statsGroupIncome => 'INCOME';

  @override
  String get statsGroupTags => 'TAGS';

  @override
  String get statsSearchHint => 'Search…';

  @override
  String get statsLineSpent => 'Spent';

  @override
  String get statsLineEarned => 'Earned';

  @override
  String get statsNoPeriodsInRange => 'No periods in this range.';

  @override
  String get statsNothingRecorded =>
      'Nothing recorded for these subjects in this range.';

  @override
  String statsPaymentCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '$count payment',
    );
    return '$_temp0';
  }

  @override
  String get statsPaymentsEmpty => 'Nothing recorded in this period.';

  @override
  String get statsPaymentsClose => 'Close';

  @override
  String statsChartTooltipLimit({required String amount}) {
    return 'limit  $amount';
  }

  @override
  String statsChartTooltipExpected({required String amount}) {
    return 'expected  $amount';
  }

  @override
  String syncProblemTls({required String host, required String detail}) {
    return 'Secure connection to $host failed: $detail';
  }

  @override
  String syncProblemTimeout({required String host, required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$host did not answer within $seconds s.',
      one: '$host did not answer within $seconds s.',
    );
    return '$_temp0';
  }

  @override
  String syncProblemNetwork({required String host, required String detail}) {
    return 'Could not reach $host: $detail';
  }

  @override
  String syncProblemBusy({required String host, required int status}) {
    return '$host answered $status; will retry later.';
  }

  @override
  String get syncProblemRateLimited =>
      'GitHub asked FlatPlan to slow down; will retry later.';

  @override
  String syncProblemAuthRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'GitLab rejected the token. Replace it in the vault settings.',
      'github': 'GitHub rejected the token. Replace it in the vault settings.',
      'other':
          'The server rejected the token. Replace it in the vault settings.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemAuthRejectedReason({
    required String provider,
    required String reason,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab rejected the token: $reason. Replace it in the vault settings.',
      'github':
          'GitHub rejected the token: $reason. Replace it in the vault settings.',
      'other':
          'The server rejected the token: $reason. Replace it in the vault settings.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemCertificate({required String host}) {
    return 'The certificate of $host is not trusted or has changed. Trust it in the vault settings.';
  }

  @override
  String syncProblemRequestStatus({required int status}) {
    return 'HTTP $status';
  }

  @override
  String syncProblemUnexpectedAnswer({
    required String provider,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'Unexpected answer from GitLab: $detail',
      'github': 'Unexpected answer from GitHub: $detail',
      'other': 'Unexpected answer from the server: $detail',
    });
    return '$_temp0';
  }

  @override
  String syncProblemBlobIdMissing({required String path}) {
    return 'GitLab did not return a blob id for $path';
  }

  @override
  String syncProblemRedirected({
    required String provider,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub redirects to $location.',
      'other': 'The server redirects to $location.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRedirectedNoLocation({
    required String provider,
    required int status,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub answered HTTP $status without saying where to.',
      'other': 'The server answered HTTP $status without saying where to.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRenamed({
    required String repository,
    required String newName,
  }) {
    return '$repository was renamed to $newName. Create a new vault for it.';
  }

  @override
  String syncProblemMoved({required String repository}) {
    return '$repository has moved. Create a new vault for it.';
  }

  @override
  String syncProblemRepositoryMissing({
    required String provider,
    required String repository,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Repository $repository was not found, or the token cannot see it. It may have been renamed or deleted.',
      'other':
          'Repository $repository was not found. It may have been renamed or deleted.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRepositoryReplaced({required String repository}) {
    return '$repository is no longer the repository this vault was created with. Create a new vault.';
  }

  @override
  String syncProblemRepositoryArchived({required String repository}) {
    return '$repository is archived on GitHub, so nothing can be pushed to it.';
  }

  @override
  String syncProblemBranchMissing({
    required String branch,
    required String repository,
  }) {
    return 'Branch \'$branch\' was not found in $repository.';
  }

  @override
  String syncProblemNotAFolder({required String path}) {
    return '\'$path\' is a file, not a folder.';
  }

  @override
  String syncProblemPartialListing({required String folder}) {
    return 'GitHub listed \'$folder\' only in part, so FlatPlan will not sync it.';
  }

  @override
  String syncProblemPushRefused({
    required String provider,
    required String branch,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab refused the push to \'$branch\': $detail. Use another branch or a token with the Maintainer role.',
      'github':
          'GitHub refused the push to \'$branch\': $detail. Check that the token has Contents: Read and write and the branch is not protected.',
      'other':
          'The server refused the push to \'$branch\': $detail. Check that the token has write:repository and the branch is not protected.',
    });
    return '$_temp0';
  }

  @override
  String get syncProblemKeptChanging =>
      'The remote kept changing during sync; will retry later.';

  @override
  String get syncProblemUnknown => 'Something went wrong.';

  @override
  String get syncStatusSyncing => 'Syncing…';

  @override
  String get syncStatusOffline => 'Offline';

  @override
  String syncStatusPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes pending',
      one: '$count change pending',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusFailed => 'Sync failed';

  @override
  String syncStatusFailedWith({required String problem}) {
    return 'Sync failed: $problem';
  }

  @override
  String get syncStatusNever => 'Not synced yet';

  @override
  String get syncStatusSyncedNow => 'Synced just now';

  @override
  String syncStatusSyncedMinutes({required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Synced $minutes min ago',
      one: 'Synced $minutes min ago',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedHours({required int hours}) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Synced $hours h ago',
      one: 'Synced $hours h ago',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Synced $days d ago',
      one: 'Synced $days d ago',
    );
    return '$_temp0';
  }

  @override
  String get vaultSwitcherNeedsAttention => 'Needs attention';

  @override
  String get vaultSwitcherTooltip => 'Switch vault';

  @override
  String get vaultSwitcherManage => 'Manage vaults…';

  @override
  String get vaultsDefaultName => 'My budget';

  @override
  String get vaultsLastNotRemovable => 'The last vault cannot be removed.';

  @override
  String get vaultAccessKindUnsupported =>
      'This vault type is not supported in this version.';

  @override
  String get vaultAccessSecretMissing =>
      'Sign in to this vault again in its settings.';

  @override
  String vaultAccessFolderMissing({required String path}) {
    return 'The folder \"$path\" could not be found. Choose it again in the vault settings.';
  }

  @override
  String vaultFolderEmptied({required String path}) {
    return 'The vault folder \"$path\" has no period files any more. If it is on a disk or a network share, connect it again.';
  }

  @override
  String vaultAccessFolderDenied({required String path}) {
    return 'FlatPlan could not open \"$path\": access was denied. Choose the folder again in the vault settings.';
  }

  @override
  String vaultAccessFolderDeniedDetail({
    required String path,
    required String detail,
  }) {
    return 'FlatPlan could not open \"$path\" ($detail). Choose the folder again in the vault settings.';
  }

  @override
  String get vaultAccessOpenFailed => 'This vault could not be opened.';

  @override
  String vaultAccessOpenFailedDetail({required String detail}) {
    return 'This vault could not be opened: $detail';
  }

  @override
  String vaultBannerBrokenRegistry({required String file}) {
    return 'Your vault list could not be read. It was moved to $file and a fresh list was created. Your period files are untouched.';
  }

  @override
  String get vaultBannerDismiss => 'Dismiss';

  @override
  String vaultBannerPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes are waiting to sync.',
      one: '$count change is waiting to sync.',
    );
    return '$_temp0';
  }

  @override
  String get vaultBannerOpenSettings => 'Open vault settings';

  @override
  String vaultRemoveTitle({required String name}) {
    return 'Remove \"$name\"?';
  }

  @override
  String get vaultRemoveBody =>
      'FlatPlan will forget this vault. Your files are not deleted.';

  @override
  String get vaultRemoveConfirm => 'Remove';

  @override
  String vaultRemoveFailed({required String name, required String detail}) {
    return 'Could not remove \"$name\": $detail';
  }

  @override
  String get vaultRemoveAction => 'Remove';

  @override
  String get vaultListTitle => 'Vaults';

  @override
  String get vaultListNewVault => 'New vault';

  @override
  String get vaultListCurrent => 'Current';

  @override
  String get vaultListNeedsAttention => 'Needs attention';

  @override
  String get vaultListSyncNow => 'Sync now';

  @override
  String get vaultListEdit => 'Edit';

  @override
  String get vaultKindLocal => 'Local folder';

  @override
  String vaultKindUnsupported({required String kind}) {
    return 'Unsupported ($kind)';
  }

  @override
  String vaultKindTokenExpired({required String date}) {
    return 'Token expired on $date';
  }

  @override
  String get vaultKindTokenExpiresToday => 'Token expires today';

  @override
  String get vaultKindTokenExpiresTomorrow => 'Token expires tomorrow';

  @override
  String vaultKindTokenExpiresInDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Token expires in $days days',
      one: 'Token expires in $days day',
    );
    return '$_temp0';
  }

  @override
  String vaultKindTokenExpiresOn({required String date}) {
    return 'Token expires on $date';
  }

  @override
  String get vaultFormTitleNew => 'New vault';

  @override
  String get vaultFormTitleEdit => 'Edit vault';

  @override
  String get vaultFormMissing => 'This vault no longer exists.';

  @override
  String get vaultFormUnsupported =>
      'This vault type is not supported in this version. Update FlatPlan to open it.';

  @override
  String get vaultFormSelectFolder => 'Select vault folder';

  @override
  String get vaultFormFolderDefault =>
      'Stored inside the app until you choose a folder.';

  @override
  String get vaultFormChooseFolder => 'Choose folder…';

  @override
  String get vaultFormStoredOnDevice =>
      'This vault is stored inside the app on this device.';

  @override
  String get connectAddressMissing => 'Enter the server address first.';

  @override
  String get connectTokenMissing => 'Enter an access token first.';

  @override
  String connectTokenRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'GitLab rejected this token. Check it and try again.',
      'github': 'GitHub rejected this token. Check it and try again.',
      'other': 'The server rejected this token. Check it and try again.',
    });
    return '$_temp0';
  }

  @override
  String get connectCannotPush =>
      'You can read this repository but not push to it.';

  @override
  String get connectRepositoryArchived =>
      'This repository is archived, so nothing can be pushed to it.';

  @override
  String connectTokenReadOnly({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'This token can read but not write. Create a token with Contents: Read and write.',
      'other':
          'This token can read but not write. Create a token with Repository: Read and Write.',
    });
    return '$_temp0';
  }

  @override
  String get connectClassicTokenWithoutRepo =>
      'This classic token cannot reach private repositories. Create a fine-grained token with the button below.';

  @override
  String get connectLegacyTokenWithoutApi =>
      'This legacy token needs the \"api\" scope. Create a new token with that scope, or a fine-grained token with the permissions listed below.';

  @override
  String connectNoGiteaApi({required String address}) {
    return 'No Gitea or Forgejo API found at $address. Check the address.';
  }

  @override
  String connectServerRedirects({required String server}) {
    return 'The server redirects to $server. Use that address instead.';
  }

  @override
  String connectServerTooOld({
    required String version,
    required int minimumMinor,
  }) {
    return 'This server runs version $version; FlatPlan needs Gitea or Forgejo 1.$minimumMinor or newer.';
  }

  @override
  String connectRemoteBusy({required String host, required int status}) {
    return '$host answered $status. Try again in a moment.';
  }

  @override
  String get connectRemoteRateLimited =>
      'GitHub asked FlatPlan to slow down. Try again in a moment.';

  @override
  String connectUnexpected({required String detail}) {
    return 'Unexpected error: $detail';
  }

  @override
  String get connectFolderChecking => 'Checking folder…';

  @override
  String connectFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count period files found',
      one: '$count period file found',
    );
    return '$_temp0';
  }

  @override
  String get connectFolderEmpty =>
      'No period files here yet, they will be created on first sync';

  @override
  String get connectFolderMissing =>
      'Folder not found, it will be created on first sync';

  @override
  String get connectFolderNewRepository =>
      'New repository, the branch will be created on first sync';

  @override
  String get connectFolderUnreadable => 'Could not read the folder';

  @override
  String get connectListHintPublicRepository =>
      'Public repository? Paste owner/repo.';

  @override
  String get connectListHintNoPrivateRepositories =>
      'This token has no private repositories. Pick one under Repository access when creating the token, or paste owner/repo.';

  @override
  String get remoteFormConnect => 'Connect';

  @override
  String get remoteFormTokenStored => 'Token stored';

  @override
  String get remoteFormReplaceToken => 'Replace token';

  @override
  String get remoteFormConnected => 'Connected';

  @override
  String get remoteFormTokenVerified => 'Token verified';

  @override
  String get remoteFormHttpAllowed =>
      'http:// is allowed for internal servers.';

  @override
  String get remoteFormTokenHelpTitle => 'How to create a token';

  @override
  String get remoteFormStepToken => 'Token';

  @override
  String get remoteFormStepRepository => 'Repository';

  @override
  String get remoteFormStepLocation => 'Location';

  @override
  String get remoteFormLocation => 'Location';

  @override
  String get remoteFormChangeLocationHint =>
      'To use a different repository or folder, create a new vault.';

  @override
  String get remoteFormTrustedCertificate => 'Trusted certificate';

  @override
  String get remoteFormTrustAgain => 'Trust again';

  @override
  String get remoteFormBranch => 'Branch';

  @override
  String get remoteFormBranchWillBeCreated => 'Will be created on first sync';

  @override
  String get remoteFormRepository => 'Repository';

  @override
  String get remoteFormFolder => 'Folder';

  @override
  String get remoteFormFolderHelper => 'Empty means the repository root.';

  @override
  String get vaultFormName => 'Name';

  @override
  String get vaultFormNameRequired => 'Give the vault a name.';

  @override
  String get vaultFormCreateVault => 'Create vault';

  @override
  String get remoteFormBack => 'Back';

  @override
  String vaultFormSaveFailed({required String detail}) {
    return 'Could not save the vault: $detail';
  }

  @override
  String remoteFormStoredTokenUnreadable({required String detail}) {
    return 'Could not read the stored token: $detail';
  }

  @override
  String get remoteFormTrustTitle => 'Trust this certificate?';

  @override
  String remoteFormTrustIntro({required String host}) {
    return '$host presented a certificate your system does not trust.';
  }

  @override
  String remoteFormTrustSubject({required String subject}) {
    return 'Subject: $subject';
  }

  @override
  String remoteFormTrustFingerprint({required String fingerprint}) {
    return 'SHA-256: $fingerprint';
  }

  @override
  String get remoteFormTrustWarning =>
      'Only this exact certificate will be accepted. Compare the fingerprint with your server before trusting it.';

  @override
  String get remoteFormTrustConfirm => 'Trust';

  @override
  String get gitlabFormSelfHosted => 'Self-hosted instance';

  @override
  String get gitlabFormInstanceUrl => 'Instance URL';

  @override
  String get gitlabFormProject => 'Project';

  @override
  String get gitlabFormProjectHint => 'Type to search, or paste group/repo';

  @override
  String get gitlabFormAvatarsForbidden =>
      'Project logos need the Avatar: Read permission on the token; initials are shown instead.';

  @override
  String get gitlabFormFineGrainedTitle => 'Fine-grained token (recommended)';

  @override
  String get gitlabFormFineGrainedHelp =>
      'User settings → Access → Personal access tokens → Generate token → Fine-grained. Under \"Group and project access\" pick the vault repository, then grant Project: Read, Branch: Read, Repository: Read and Commit: Create; add Avatar: Read to see project logos. Under the User tab grant Project: Read. Available on every tier from GitLab 19.2.';

  @override
  String get gitlabFormLegacyTitle => 'Legacy token';

  @override
  String get gitlabFormLegacyHelp =>
      'Scope \"api\". Needed on instances older than GitLab 18.10. Admins can block legacy tokens after a date they set; GitLab then answers with the fine-grained permissions to use instead.';

  @override
  String get giteaFormServerUrl => 'Server URL';

  @override
  String get giteaFormToken => 'Access token';

  @override
  String giteaFormConnectedTo({required String server}) {
    return 'Connected to $server';
  }

  @override
  String get giteaFormRepositoryHint => 'Type to search, or paste owner/repo';

  @override
  String get giteaFormPublicRepositoryHint =>
      'Public repository? Type its name or paste owner/repo.';

  @override
  String get giteaFormTokenHelp =>
      'In User settings → Applications, generate a new token. Give it a name, set \"Repository and organization access\" to \"All\" (or, where the server offers it, the repositories the vault needs), and set the \"repository\" permission to read and write. Nothing else is needed. The token is shown once; copy it before leaving the page.';

  @override
  String get githubFormCreateToken => 'Create a token on GitHub';

  @override
  String get githubFormConnected => 'Connected to GitHub';

  @override
  String get githubFormRepositoryHint => 'Filter, or paste owner/repo';

  @override
  String get githubFormTokenHelpTitle => 'What the token needs';

  @override
  String get githubFormTokenHelp =>
      'Under \"Repository access\", choose \"Only select repositories\" and pick the repository for your budget. \"Contents: Read and write\" is already set. You may change the expiry, up to \"No expiration\". Press \"Generate token\" and paste the token here: GitHub shows it only once.';

  @override
  String syncProblemS3KeyUnknown({required String accessKeyId}) {
    return 'The S3 server does not know the access key $accessKeyId. Replace it in the vault settings.';
  }

  @override
  String syncProblemS3SignatureMismatch({required String accessKeyId}) {
    return 'The S3 server did not accept the signature of the access key $accessKeyId: the secret key is wrong, or a proxy changes the requests. Check the key in the vault settings.';
  }

  @override
  String syncProblemS3AccessDenied({
    required String operation,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'The access key may not list $location. Give it that permission, or check the key in the vault settings.',
      'read':
          'The access key may not read $location. Give it that permission, or check the key in the vault settings.',
      'write':
          'The access key may not write $location. Give it that permission, or check the key in the vault settings.',
      'other':
          'The access key may not delete $location. Give it that permission, or check the key in the vault settings.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3AccessDeniedDetail({
    required String operation,
    required String location,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'The access key may not list $location ($detail). Give it that permission, or check the key in the vault settings.',
      'read':
          'The access key may not read $location ($detail). Give it that permission, or check the key in the vault settings.',
      'write':
          'The access key may not write $location ($detail). Give it that permission, or check the key in the vault settings.',
      'other':
          'The access key may not delete $location ($detail). Give it that permission, or check the key in the vault settings.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3BucketMissing({required String bucket}) {
    return 'Bucket $bucket was not found. It may have been deleted, or the access key cannot see it.';
  }

  @override
  String syncProblemS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Bucket $bucket is in region $region. Create a new vault with that region and its endpoint.';
  }

  @override
  String syncProblemS3WrongRegionUnnamed({required String bucket}) {
    return 'The server sends bucket $bucket to another address. Check the endpoint and region, and create a new vault with the right ones.';
  }

  @override
  String syncProblemS3ClockSkewed({required String host}) {
    return '$host refused the request because this device\'s clock is wrong. Correct the date and time, then sync again.';
  }

  @override
  String syncProblemS3PartialListing({required String location}) {
    return 'The server listed $location only in part, so FlatPlan will not sync it. Check the server, or use a folder with fewer files.';
  }

  @override
  String syncProblemS3FolderMarkerMissing({required String location}) {
    return 'The marker file .flatplan-vault is gone from $location: the folder was emptied or replaced, a lifecycle rule expired its files, or the key now sees another bucket. FlatPlan will not sync it, so nothing is removed from this device. Turn off any lifecycle rule that expires the folder\'s files, then create a new vault for the folder.';
  }

  @override
  String syncProblemS3FolderMarkerReplaced({required String location}) {
    return '$location now belongs to another vault: its marker file .flatplan-vault changed. FlatPlan will not sync it. Create a new vault for the folder.';
  }

  @override
  String syncProblemS3ObjectTooLarge({
    required String location,
    required int megabytes,
  }) {
    return '$location is $megabytes MB, larger than any file FlatPlan writes. Move it out of the vault\'s folder.';
  }

  @override
  String syncProblemS3ObjectNotText({required String location}) {
    return '$location is not a text file, so it cannot be a budget file. Move it out of the vault\'s folder.';
  }

  @override
  String syncProblemS3UnexpectedAnswer({
    required String fault,
    required String value,
  }) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'notAListing':
          'The server answered with $value instead of the folder\'s listing. Check the endpoint and addressing.',
      'otherBucket':
          'The server listed bucket $value instead of this vault\'s. Check the endpoint and addressing.',
      'otherPrefix':
          'The server listed another folder ($value) than the one asked for.',
      'noTruncationFlag':
          'The server\'s listing does not say whether more of it follows.',
      'entryIncomplete':
          'The server\'s listing has a file without a name, version or size.',
      'subfolderIncomplete':
          'The server\'s listing has a subfolder without a name.',
      'keyOutsideFolder':
          'The server\'s listing holds $value, which is outside the folder.',
      'probeObjectExists':
          'The server says a test file with a new random name already exists, so it cannot be trusted to refuse a write over a file.',
      'other': 'The server\'s answer cannot be read.',
    });
    return '$_temp0 FlatPlan does not sync with an answer it cannot trust.';
  }

  @override
  String connectS3FieldMissing({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint': 'Enter the endpoint first.',
      'region': 'Enter the region first.',
      'bucket': 'Enter the bucket name first.',
      'accessKeyId': 'Enter the access key ID first.',
      'secretAccessKey': 'Enter the secret access key first.',
      'other': 'Fill in every field first.',
    });
    return '$_temp0';
  }

  @override
  String connectS3FieldInvalid({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint':
          'Enter the endpoint as https://host or https://host:port, with nothing after it.',
      'region':
          'A region has only letters, digits, dots, dashes and underscores, like eu-west-3.',
      'bucket':
          'A bucket name has only letters, digits, dots, dashes and underscores, and is not . or .. alone.',
      'folder': 'A folder name cannot be . or .. anywhere in its path.',
      'accessKeyId': 'An access key ID has no spaces or slashes.',
      'other': 'Check this field.',
    });
    return '$_temp0';
  }

  @override
  String connectS3VirtualHostUnsuitable({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ipOrLocalhost':
          'Virtual-hosted style puts the bucket name in front of the server\'s host name, which an IP address or localhost cannot have. Choose path style.',
      'capitals':
          'Virtual-hosted style puts the bucket name into a host name, which cannot hold capital letters or underscores. Choose path style.',
      'other':
          'With dots in the bucket name, virtual-hosted style does not match the server\'s https certificate. Choose path style.',
    });
    return '$_temp0';
  }

  @override
  String connectS3KeyRejected({
    required String reason,
    required String accessKeyId,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'unknownKey':
          'The server does not know the access key ID $accessKeyId. Check it and try again.',
      'other':
          'The server did not accept the signature: the secret access key does not belong to $accessKeyId, or a proxy changes the requests. Check it and try again.',
    });
    return '$_temp0';
  }

  @override
  String connectS3TlsTryHttp({required String host, required String detail}) {
    return 'A secure connection to $host failed ($detail). If the server does not use https, type the endpoint with http:// in front.';
  }

  @override
  String get connectS3KeyReadOnly =>
      'This key can read the folder but not write to it. Give it permission to write and delete objects in the folder, or use another key.';

  @override
  String connectS3KeyReadOnlyDetail({required String detail}) {
    return 'This key can read the folder but not write to it ($detail). Give it permission to write and delete objects in the folder, or use another key.';
  }

  @override
  String get connectS3KeyCannotDelete =>
      'This key can write to the folder but not delete from it, and FlatPlan needs both. The test left a file whose name starts with .flatplan-probe in the folder; FlatPlan ignores it, and you can delete it.';

  @override
  String connectS3KeyCannotDeleteDetail({required String detail}) {
    return 'This key can write to the folder but not delete from it ($detail), and FlatPlan needs both. The test left a file whose name starts with .flatplan-probe in the folder; FlatPlan ignores it, and you can delete it.';
  }

  @override
  String connectS3MarkerUnreadable({required String detail}) {
    return 'This folder holds a .flatplan-vault file that FlatPlan did not write (it begins with “$detail”). Use another folder.';
  }

  @override
  String get connectS3OtherVault =>
      'This key reaches a different folder than the vault\'s: its .flatplan-vault file is missing or belongs to another vault. Use a key for this vault\'s bucket.';

  @override
  String connectS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Bucket $bucket is in region $region. Enter that region, and that region\'s endpoint if the provider has one per region.';
  }

  @override
  String connectS3WrongRegionUnnamed({required String bucket}) {
    return 'The server sends bucket $bucket to another address. Check the endpoint and the region.';
  }

  @override
  String get vaultKindS3 => 'S3-compatible storage';

  @override
  String get s3FormEndpoint => 'Endpoint';

  @override
  String get s3FormRegion => 'Region';

  @override
  String get s3FormAddressing => 'Addressing';

  @override
  String get s3FormAddressingPath => 'Path style (endpoint/bucket)';

  @override
  String get s3FormAddressingVirtualHost =>
      'Virtual-hosted style (bucket.endpoint)';

  @override
  String get s3FormBucket => 'Bucket';

  @override
  String get s3FormFolderHelper => 'Empty means the whole bucket.';

  @override
  String get s3FormAccessKeyId => 'Access key ID';

  @override
  String get s3FormSecretAccessKey => 'Secret access key';

  @override
  String get s3FormHelpTitle => 'Where to find these';

  @override
  String get s3FormHelpAws =>
      'Amazon S3: the endpoint of the bucket\'s region, such as https://s3.eu-central-1.amazonaws.com. Use an IAM user\'s access key whose policy allows s3:ListBucket on the bucket for the prefix of the folder, and s3:GetObject, s3:PutObject and s3:DeleteObject on the folder\'s objects. Nothing else is needed.';

  @override
  String get s3FormHelpR2 =>
      'Cloudflare R2: the endpoint is https://<account ID>.r2.cloudflarestorage.com and the region is auto. Create an R2 API token with Object Read & Write, limited to the bucket.';

  @override
  String get s3FormHelpB2 =>
      'Backblaze B2: the endpoint is https://s3.<region>.backblazeb2.com, as the bucket\'s page shows it. Create an application key limited to the bucket. B2 keeps every overwritten version of a file until a lifecycle rule removes them.';

  @override
  String get s3FormHelpSelfHosted =>
      'Garage, SeaweedFS, MinIO and other servers of your own: usually path style, and the region the server is set up with.';

  @override
  String get s3FormHelpLifecycle =>
      'Never let a lifecycle rule expire the folder\'s files: it would delete budget files on every device, and FlatPlan notices only once the marker file .flatplan-vault is gone.';

  @override
  String s3FormOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The folder also holds $count other files, which will be synced too.',
      one: 'The folder also holds $count other file, which will be synced too.',
    );
    return '$_temp0';
  }

  @override
  String get s3ConditionsUnchecked =>
      'This server does not check for changes made at the same moment. Avoid editing the same period on two devices at once.';

  @override
  String get s3FormKeyStored => 'Key stored';

  @override
  String get s3FormReplaceKey => 'Replace key';

  @override
  String get s3FormChangeLocationHint =>
      'To use a different bucket or folder, create a new vault.';

  @override
  String s3FormLocationDetail({
    required String region,
    required String addressing,
  }) {
    String _temp0 = intl.Intl.selectLogic(addressing, {
      'path': 'path style',
      'other': 'virtual-hosted style',
    });
    return 'Region $region · $_temp0';
  }

  @override
  String s3FormStoredKeyUnreadable({required String detail}) {
    return 'Could not read the stored key: $detail';
  }

  @override
  String wizardStepOf({
    required int number,
    required int count,
    required String label,
  }) {
    return 'Step $number of $count: $label';
  }

  @override
  String get syncProblemWebDavAuthRejected =>
      'The server rejected the user name or app password. Replace them in the vault settings.';

  @override
  String syncProblemWebDavFolderMissing({required String folder}) {
    return 'The folder $folder is not on the server. If it is on a disk that is not mounted, mount the disk.';
  }

  @override
  String syncProblemWebDavMarkerMissing({required String marker}) {
    return 'The folder no longer holds this vault\'s marker file $marker. If the folder is on a disk that is not mounted, mount the disk. Otherwise, open the vault\'s settings and check the folder; do not remove the vault, it holds the changes not yet synced.';
  }

  @override
  String syncProblemWebDavVersionMissing({required String name}) {
    return 'The server gave no version (ETag) for $name, so FlatPlan cannot sync it safely.';
  }

  @override
  String syncProblemWebDavFileUnusable({
    required String reason,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notText': '$name is not a text file. Move it out of the vault folder.',
      'tooLarge': '$name is larger than 4 MB. Move it out of the vault folder.',
      'other':
          'FlatPlan cannot store a file named $name. Rename it on the server.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemWebDavWriteRefused({required int status}) {
    return 'The server refused to change files in this folder (HTTP $status). Check that the account may write there.';
  }

  @override
  String get syncProblemWebDavStorageFull =>
      'The server has no space left for this folder.';

  @override
  String get connectWebDavAddressMissing => 'Enter the folder address first.';

  @override
  String get connectWebDavUserMissing => 'Enter the user name.';

  @override
  String get connectWebDavPasswordMissing => 'Enter the app password.';

  @override
  String get connectWebDavAddressInvalid =>
      'This is not a folder address. Start it with https:// and the server\'s name.';

  @override
  String get connectWebDavCredentialsRejected =>
      'The server rejected this user name or app password. Check them and try again.';

  @override
  String connectWebDavNotWebDav({required String address}) {
    return 'No WebDAV folder answers at $address. Check the address.';
  }

  @override
  String connectWebDavRedirects({required String location}) {
    return 'This address redirects to $location.';
  }

  @override
  String get connectWebDavUseAddress => 'Use this address';

  @override
  String get connectWebDavReadOnly =>
      'This account can read the folder but not change files in it.';

  @override
  String connectWebDavUnsafe({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ignoresIfNoneMatch':
          'The server overwrites a file that already exists. FlatPlan cannot sync with this server safely.',
      'ignoresIfMatch':
          'The server ignores file versions when changing a file. FlatPlan cannot sync with this server safely.',
      'hidesDotFiles':
          'The server does not list files whose names start with a dot. FlatPlan cannot sync with this server safely.',
      'noVersions':
          'The server gives no file versions (ETags). FlatPlan cannot sync with this server safely.',
      'weakVersions':
          'The server gives only weak file versions, often because its clock is behind. FlatPlan cannot sync with this server safely.',
      'tagsDiffer':
          'The server gives different versions for the same file. FlatPlan cannot sync with this server safely.',
      'other':
          'The server refuses changes to a file at its current version. FlatPlan cannot sync with this server safely.',
    });
    return '$_temp0';
  }

  @override
  String connectWebDavParentMissing({required String parent}) {
    return 'The folder $parent does not exist either. Check the address.';
  }

  @override
  String get connectWebDavMarkerMissing =>
      'This folder does not hold this vault\'s marker file. Use the account the vault was created with.';

  @override
  String get webDavFormAddress => 'Folder address';

  @override
  String get webDavFormAddressHelpTitle => 'Where to find the address';

  @override
  String get webDavFormAddressHelp =>
      'In Nextcloud, open Files and choose \"Files settings\" at the bottom left. Copy the \"WebDAV URL\" and add the folder\'s name to its end, for example …/remote.php/dav/files/alice/Budget. On other servers, use the folder\'s full WebDAV address.';

  @override
  String get webDavFormUserName => 'User name';

  @override
  String get webDavFormPassword => 'App password';

  @override
  String get webDavFormPasswordHelpTitle => 'How to create an app password';

  @override
  String get webDavFormPasswordHelp =>
      'In Nextcloud, open Personal settings, then Security. Under \"Devices & sessions\", enter an app name and choose \"Create new app password\"; use the login and password it shows. On other servers, use your password, or an app password if the server offers one.';

  @override
  String get webDavFormStepSignIn => 'Sign in';

  @override
  String get webDavFormStepVault => 'Vault';

  @override
  String get webDavFormSignedIn => 'signed in';

  @override
  String webDavFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count period files found',
      one: '$count period file found',
    );
    return '$_temp0';
  }

  @override
  String webDavFolderOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other .yaml or .md files, which will be synced too',
      one: '$count other .yaml or .md file, which will be synced too',
    );
    return '$_temp0';
  }

  @override
  String get webDavFolderEmpty => 'This folder is empty.';

  @override
  String get webDavFolderMissing => 'This folder does not exist yet.';

  @override
  String get webDavFormCreateFolder => 'Create folder';

  @override
  String webDavFormProbeLeftover({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'FlatPlan could not remove its test files $names. You can delete them.',
      one: 'FlatPlan could not remove its test file $names. You can delete it.',
    );
    return '$_temp0';
  }

  @override
  String get webDavFormPasswordStored => 'The app password is stored.';

  @override
  String get webDavFormReplacePassword => 'Replace password';

  @override
  String webDavFormPasswordUnreadable({required String detail}) {
    return 'The stored password could not be read: $detail';
  }

  @override
  String get webDavFormChangeLocationHint =>
      'To use a different folder, create a new vault.';

  @override
  String syncProblemWebDavVersionsWeak({required String name}) {
    return 'The server keeps giving a weak version for $name, often because its clock is behind. FlatPlan will try again later.';
  }

  @override
  String get webDavFormCheckFolder => 'Check folder';

  @override
  String get webDavFormMarkerFound =>
      'The folder holds this vault\'s marker file.';

  @override
  String get webDavFormMarkerMissing =>
      'The folder does not hold this vault\'s marker file.';

  @override
  String get webDavFormUseFolder => 'Use this folder for this vault';

  @override
  String get webDavFormUseFolderHint =>
      'FlatPlan will compare every file of this vault with this folder: files on one side only are copied to the other, and where the two differ both versions are kept.';

  @override
  String get webDavFormFolderTaken =>
      'Saving makes this folder the vault\'s folder again.';
}
