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
      one: 'about one every $days day',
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
  String dashboardLoadError({required String detail}) {
    return 'Error: $detail';
  }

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
  String get categoryTilePlannedExceedsLimit =>
      'Planned expenses exceed the limit';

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
}
