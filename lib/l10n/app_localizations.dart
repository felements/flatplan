import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_cs.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ka.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('cs'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('it'),
    Locale('ka'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('sk'),
    Locale('tr'),
    Locale('uk'),
  ];

  /// This language's own name, shown in the Language picker. Translate as the language calls itself (Русский, Čeština).
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageName;

  /// Sidebar item that opens the period covering today (or the dashboard when no period covers it).
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get shellNavToday;

  /// Sidebar item that opens the Stats page, the charts of totals per period.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get shellNavStats;

  /// Label of the sidebar's outlined button, next to a plus icon, that opens the dialog creating the next period.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get shellNextPeriod;

  /// Sidebar item, anchored to the bottom, that opens the Settings page.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get shellNavSettings;

  /// Headline of the Settings page.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Title of the section in Settings that shows the open vault, the folder or remote store holding the period files.
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get settingsVaultTitle;

  /// Shown in the Vault section of Settings, in the error colour, when the open vault could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Error opening vault: {detail}'**
  String settingsVaultOpenError({required String detail});

  /// In the Vault section of Settings, where a local vault shows its folder path: names the kind of a remote vault instead, by the label the kind has in the list of kinds ("GitLab vault"). A kind this version does not know has the label "Unsupported (teleport)".
  ///
  /// In en, this message translates to:
  /// **'{kind} vault'**
  String settingsRemoteVaultLocation({required String kind});

  /// Hint under the open vault in the Vault section of Settings; the vault switcher it points to sits at the bottom of the sidebar.
  ///
  /// In en, this message translates to:
  /// **'A vault is a folder of period files. Switch or manage vaults from the bottom of the sidebar.'**
  String get settingsVaultHint;

  /// Label of the button in the Vault section of Settings that opens the list of vaults.
  ///
  /// In en, this message translates to:
  /// **'Manage vaults'**
  String get settingsManageVaults;

  /// Title of the Language setting in Settings.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// The Language picker's option that follows the system language; the language the system setting currently resolves to is shown in brackets.
  ///
  /// In en, this message translates to:
  /// **'System ({language})'**
  String settingsLanguageSystem({required String language});

  /// Hint under the Language setting explaining what the System option does.
  ///
  /// In en, this message translates to:
  /// **'FlatPlan follows your system language unless you pick one here.'**
  String get settingsLanguageHint;

  /// Title of the section in Settings about the stats file written for AI spending insights.
  ///
  /// In en, this message translates to:
  /// **'AI Insights Data'**
  String get settingsAiTitle;

  /// Label of the switch in the AI Insights Data section of Settings that turns the stats file on or off.
  ///
  /// In en, this message translates to:
  /// **'Generate current period stats'**
  String get settingsAiStatsToggle;

  /// Hint under the stats switch in Settings. current_stats.md is the file's real name: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'Writes a current_stats.md snapshot next to your period files on every change, ready to feed AI spending insights. Disabling removes the file.'**
  String get settingsAiStatsHint;

  /// Title of the section in Settings that shows facts about the period being tracked today.
  ///
  /// In en, this message translates to:
  /// **'Active Tracking Instance'**
  String get settingsTrackingTitle;

  /// Heading of the Active Tracking Instance section in Settings when a period is being tracked.
  ///
  /// In en, this message translates to:
  /// **'Current Period: {name}'**
  String settingsCurrentPeriod({required String name});

  /// A row in the Active Tracking Instance section of Settings: the currency the current period's amounts are kept in. The value is set in a stronger style than the label.
  ///
  /// In en, this message translates to:
  /// **'Base Currency: {value}'**
  String settingsBaseCurrency({required String value});

  /// A row in the Active Tracking Instance section of Settings: how many categories the current period has. The value is set in a stronger style than the label.
  ///
  /// In en, this message translates to:
  /// **'Total Categories: {value}'**
  String settingsTotalCategories({required String value});

  /// Heading of the Active Tracking Instance section in Settings when there is no current period.
  ///
  /// In en, this message translates to:
  /// **'No active period found.'**
  String get settingsNoPeriodTitle;

  /// Hint under the heading shown in Settings when there is no current period.
  ///
  /// In en, this message translates to:
  /// **'You need to generate or load a period template to begin tracking.'**
  String get settingsNoPeriodHint;

  /// Title of the About section at the bottom of Settings.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutTitle;

  /// One-line description of the app in the About section of Settings. FlatPlan is the app's name: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'FlatPlan is a local-first budgeting application.'**
  String get settingsAboutDescription;

  /// The app's version line in the About section of Settings.
  ///
  /// In en, this message translates to:
  /// **'Version: {version}'**
  String settingsVersion({required String version});

  /// Link in the About section of Settings that opens the licence page: the licences of the open-source packages and of the bundled fonts the app uses. 'Licenses' matches the title of the page it opens.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get settingsLicenses;

  /// Greeting at the top of the dashboard before noon; it opens the line that also tells when the period was last revised.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get dashboardGreetingMorning;

  /// Greeting at the top of the dashboard from noon until 5 pm; it opens the line that also tells when the period was last revised.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get dashboardGreetingAfternoon;

  /// Greeting at the top of the dashboard from 5 pm on; it opens the line that also tells when the period was last revised.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get dashboardGreetingEvening;

  /// The small line above the period's name on the dashboard: a greeting for the time of day and when the period was last changed.
  ///
  /// In en, this message translates to:
  /// **'{greeting} • Last revised on {date}'**
  String dashboardGreetingSubtitle({
    required String greeting,
    required String date,
  });

  /// The first and last day of the period, under its name on the dashboard; a bullet and the days remaining (or the period's length) follow it.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String dashboardPeriodDates({required String start, required String end});

  /// Under the period's name on the dashboard, for a period that is running now: how many days are left, today included.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day remaining} other{{count} days remaining}}'**
  String dashboardDaysRemaining({required int count});

  /// Under the period's name on the dashboard, for a period that is not running now (finished or still to come): how many days it lasts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day} other{{count} days}}'**
  String dashboardPeriodLength({required int count});

  /// Tooltip of the three-dots button beside the period's name on the dashboard; it opens a menu with Edit Period and Manage Categories.
  ///
  /// In en, this message translates to:
  /// **'Period actions'**
  String get dashboardPeriodActions;

  /// Item of the dashboard's period menu that opens the dialog to edit the period's name, start date and currency.
  ///
  /// In en, this message translates to:
  /// **'Edit Period'**
  String get dashboardEditPeriod;

  /// Item of the dashboard's period menu that opens the list of the period's categories to add, edit or remove.
  ///
  /// In en, this message translates to:
  /// **'Manage Categories'**
  String get dashboardManageCategories;

  /// Title of the first summary card on the dashboard: the sum of the planned expenses. (plan) says these are planned figures.
  ///
  /// In en, this message translates to:
  /// **'Total Budget (plan)'**
  String get dashboardBudgetTitle;

  /// Subtitle of the Total Budget card, under the planned expenses: they are measured against the planned income.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String dashboardBudgetOf({required String amount});

  /// Tooltip of the Total Budget card's info icon.
  ///
  /// In en, this message translates to:
  /// **'Your total planned expenses compared to your planned income. Colors indicate your planned budget safety margin.'**
  String get dashboardBudgetTooltip;

  /// Title of the second summary card on the dashboard: what has really been spent so far. (fact) says these are actual figures, as opposed to the plan.
  ///
  /// In en, this message translates to:
  /// **'Total Spent (fact)'**
  String get dashboardSpentTitle;

  /// Subtitle of the Total Spent card: the spending set against the income actually received.
  ///
  /// In en, this message translates to:
  /// **'vs {amount} income'**
  String dashboardSpentVsIncome({required String amount});

  /// Tooltip of the Total Spent card's info icon.
  ///
  /// In en, this message translates to:
  /// **'Your actual total spending so far compared to your actual income received. Colors indicate your current spending safety margin.'**
  String get dashboardSpentTooltip;

  /// Title of the third summary card on the dashboard: how far spending is over the plan.
  ///
  /// In en, this message translates to:
  /// **'Over Budget'**
  String get dashboardOverBudgetTitle;

  /// Subtitle of the Over Budget card when no expense category has spent more than its limit.
  ///
  /// In en, this message translates to:
  /// **'all categories within limit'**
  String get dashboardOverBudgetNone;

  /// Subtitle of the Over Budget card when some expense categories have spent more than their limit. The number of categories decides the plural: 1 of 1 category, 1 of 2 categories.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, one{{over} of {total} category over limit} other{{over} of {total} categories over limit}}'**
  String dashboardOverBudgetCount({required int over, required int total});

  /// Tooltip of the Over Budget card's info icon.
  ///
  /// In en, this message translates to:
  /// **'How far you are over plan: the sum of what each category has spent beyond its own limit. Categories still under their limit do not offset it, so this is the money you had to find beyond the plan.'**
  String get dashboardOverBudgetTooltip;

  /// Title of the fourth summary card on the dashboard: the income received that the planned expenses do not claim.
  ///
  /// In en, this message translates to:
  /// **'Free Money'**
  String get dashboardFreeMoneyTitle;

  /// Subtitle of the Free Money card: how the figure is worked out, the income actually received minus the planned expenses.
  ///
  /// In en, this message translates to:
  /// **'fact income – plan expenses'**
  String get dashboardFreeMoneySubtitle;

  /// Tooltip of the Free Money card's info icon.
  ///
  /// In en, this message translates to:
  /// **'The absolute free balance strictly available to you right now. Calculated as actual income received minus total planned expenses required for the period.'**
  String get dashboardFreeMoneyTooltip;

  /// Heading of the dashboard's section of mandatory expense categories (rent, bills); the spent and planned totals of the section sit at its right.
  ///
  /// In en, this message translates to:
  /// **'Mandatory Expenses'**
  String get dashboardSectionMandatory;

  /// Heading of the dashboard's section of optional expense categories (groceries, fun); the spent and planned totals of the section sit at its right.
  ///
  /// In en, this message translates to:
  /// **'Optional Living Pool'**
  String get dashboardSectionOptional;

  /// Heading of the dashboard's section of income categories; the received and planned totals of the section sit at its right.
  ///
  /// In en, this message translates to:
  /// **'Incomes'**
  String get dashboardSectionIncomes;

  /// Insight line on a category tile of the dashboard, after the amount left per day: the usual size of a purchase in this category and how often the budget left affords one.
  ///
  /// In en, this message translates to:
  /// **'usually {amount}, {days, plural, one{about one every day} other{about one every {days} days}}'**
  String dashboardTypicalLine({required String amount, required int days});

  /// Insight line on a category tile of the dashboard: at the pace of the previous period the category will end over its limit. The line is in the error colour.
  ///
  /// In en, this message translates to:
  /// **'averaging {rate}/day — heading {overshoot} over'**
  String dashboardTrendOver({required String rate, required String overshoot});

  /// Insight line on a category tile of the dashboard: at the pace of the previous period the category stays within its limit.
  ///
  /// In en, this message translates to:
  /// **'averaging {rate}/day — within budget'**
  String dashboardTrendWithin({required String rate});

  /// Line on a category tile of a finished period: what was spent per day on average against what the limit allowed per day.
  ///
  /// In en, this message translates to:
  /// **'averaged {average}/day of {planned}/day planned'**
  String dashboardPastPace({required String average, required String planned});

  /// Line on a category tile of a finished period that had no daily plan: what was spent per day on average.
  ///
  /// In en, this message translates to:
  /// **'averaged {average}/day'**
  String dashboardPastPaceUnplanned({required String average});

  /// Message of the banner above the dashboard when syncing the vault failed in a way the user must act on and the server gave no reason.
  ///
  /// In en, this message translates to:
  /// **'Sync needs your attention.'**
  String get dashboardSyncAttention;

  /// Headline of the dashboard's empty state, shown while the vault has no period. FlatPlan is the app's name: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'Welcome to FlatPlan'**
  String get dashboardWelcomeTitle;

  /// Line under the empty state's headline on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'No active tracking period found.'**
  String get dashboardNoPeriod;

  /// Label of the button on the dashboard's empty state that opens the dialog creating the vault's first period.
  ///
  /// In en, this message translates to:
  /// **'Create first period'**
  String get dashboardCreateFirstPeriod;

  /// Headline shown in place of the dashboard when the selected vault cannot be opened; the reason is shown under it.
  ///
  /// In en, this message translates to:
  /// **'Vault unavailable'**
  String get dashboardVaultUnavailable;

  /// Label of the button under the Vault unavailable headline that opens the settings of the vault that cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'Open vault settings'**
  String get dashboardOpenVaultSettings;

  /// Button under the Vault unavailable headline: looks at the vault folder again (or opens the vault again), for when the person connected the disk or network share.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get dashboardCheckAgain;

  /// Under the Vault unavailable explanation when every period file of the vault folder vanished at once; the Use this folder as it is button follows.
  ///
  /// In en, this message translates to:
  /// **'If you emptied the folder on purpose, FlatPlan can start again in it.'**
  String get dashboardEmptyFolderHint;

  /// Button under the Vault unavailable explanation when every period file of the vault folder vanished at once: the person says the folder is meant to be empty, and FlatPlan uses it as an empty vault.
  ///
  /// In en, this message translates to:
  /// **'Use this folder as it is'**
  String get dashboardUseEmptyFolder;

  /// Tooltip of the warning icon that appears when an expense category's planned expenses add up to more than its limit: on the category's tile on the dashboard it sits at the end of the row that holds the category's name, beside the spent and limit figures; on the category's own screen it sits beside the summary line under the name.
  ///
  /// In en, this message translates to:
  /// **'Planned expenses exceed the limit'**
  String get commonPlannedExceedsLimit;

  /// Tooltip of the warning icon that appears when an income category's planned incomes add up to more than the amount expected of it: on the category's tile on the dashboard it sits at the end of the row that holds the category's name, beside the received and expected figures; on the category's own screen it sits beside the summary line under the name.
  ///
  /// In en, this message translates to:
  /// **'Planned incomes exceed the expected amount'**
  String get commonPlannedIncomeExceedsExpected;

  /// Line on the tile of a category with a daily allowance: how much can be spent per day for the rest of the period. Other insights may follow it, set off by a bullet.
  ///
  /// In en, this message translates to:
  /// **'{amount} / day left'**
  String categoryTileDailyLeft({required String amount});

  /// Insight on the tile of a category with a big-purchase threshold, shown before the amount left per day: how much one shopping trip can cost without endangering the rest of the period.
  ///
  /// In en, this message translates to:
  /// **'{amount} safe per shop'**
  String categoryTileSafePerShop({required String amount});

  /// Tooltip of a green dot on a category tile: a planned expense of the category that has been paid.
  ///
  /// In en, this message translates to:
  /// **'Planned Expense: completed'**
  String get categoryTilePlannedCompleted;

  /// Tooltip of an amber dot on a category tile: a planned expense of the category that is not yet paid and not yet due.
  ///
  /// In en, this message translates to:
  /// **'Planned Expense: pending'**
  String get categoryTilePlannedPending;

  /// Tooltip of a red dot on a category tile: a planned expense of the category that is past its due date and not paid.
  ///
  /// In en, this message translates to:
  /// **'Planned Expense: overdue'**
  String get categoryTilePlannedOverdue;

  /// Tooltip of a green dot on an income category's tile: a planned income of the category that has been received.
  ///
  /// In en, this message translates to:
  /// **'Planned Income: received'**
  String get categoryTilePlannedIncomeReceived;

  /// Tooltip of an amber dot on an income category's tile: a planned income of the category that is not yet received and not yet due.
  ///
  /// In en, this message translates to:
  /// **'Planned Income: pending'**
  String get categoryTilePlannedIncomePending;

  /// Tooltip of a red dot on an income category's tile: a planned income of the category that is past its due date and not received.
  ///
  /// In en, this message translates to:
  /// **'Planned Income: overdue'**
  String get categoryTilePlannedIncomeOverdue;

  /// Warning banner above the dashboard when some of the vault's period files could not be read; a View details button follows it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} period file could not be read} other{{count} period files could not be read}}'**
  String periodLoadBanner({required int count});

  /// Label of the button in the period-file warning banner that opens Settings, where each unreadable file is listed.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get periodLoadViewDetails;

  /// Explanation above the list of unreadable period files in Settings.
  ///
  /// In en, this message translates to:
  /// **'These files are in the periods folder but could not be read. They are left untouched — fix or remove them and restart the app.'**
  String get periodLoadListHint;

  /// Notice above the dashboard when the vault holds a second file of a period (a sync client's conflict copy, or a .conflict- file FlatPlan kept when the period was changed in two places at once); a View copies button follows it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} copy of a period file is in the vault} other{{count} copies of period files are in the vault}}'**
  String periodCopiesBanner({required int count});

  /// Label of the button in the copies notice on the dashboard that opens Settings, where each copy is listed with what to do.
  ///
  /// In en, this message translates to:
  /// **'View copies'**
  String get periodCopiesViewDetails;

  /// Explanation above the list of period copies in Settings, for a vault in a folder on this device (possibly synced by Syncthing, Dropbox, iCloud and the like).
  ///
  /// In en, this message translates to:
  /// **'Each of these files holds a second version of a period: a sync client made it, or FlatPlan did when the period was changed in two places at once. FlatPlan shows the period from its main file and never deletes a copy. Compare each copy with the period, enter anything missing in FlatPlan, then delete the copy from the vault folder.'**
  String get periodCopyListHintLocal;

  /// Explanation above the list of period copies in Settings, for a vault on a server: in a GitLab, Gitea / Forgejo or GitHub repository, an S3 bucket or a WebDAV folder.
  ///
  /// In en, this message translates to:
  /// **'Each of these files holds a second version of a period: FlatPlan made it when the period was changed in two places at once. FlatPlan shows the period from its main file and never deletes a copy. Compare each copy with the period, enter anything missing in FlatPlan, then delete the copy from the vault\'s folder on the server: FlatPlan removes it from this device at the next sync.'**
  String get periodCopyListHintRemote;

  /// Under a copy's file name in the Settings list of period copies: which period the copy is of, when the copy was last changed, and which file FlatPlan shows the period from.
  ///
  /// In en, this message translates to:
  /// **'Copy of \"{period}\", changed {copyChanged} · FlatPlan shows {mainFile}, changed {mainChanged}'**
  String periodCopyOf({
    required String period,
    required String copyChanged,
    required String mainFile,
    required String mainChanged,
  });

  /// Under a period copy in Settings when the copy holds exactly what the period's main file holds.
  ///
  /// In en, this message translates to:
  /// **'Holds the same data as the period: you can delete it.'**
  String get periodCopySameAsMain;

  /// One line of the red banner above the dashboard for each period whose edits could not be written to the vault yet.
  ///
  /// In en, this message translates to:
  /// **'Changes to \"{period}\" are not saved yet: {reason}. FlatPlan keeps these changes and saves them when it can.'**
  String periodSaveUnsaved({required String period, required String reason});

  /// Why edits are not saved, put into periodSaveUnsaved and periodSaveFailed after a colon: the vault folder went away (an unplugged disk, an unmounted share). A clause, not a sentence: it starts in lower case where the language allows.
  ///
  /// In en, this message translates to:
  /// **'the vault folder \"{path}\" cannot be found'**
  String periodSaveReasonFolderMissing({required String path});

  /// Why edits are not saved, put into periodSaveUnsaved and periodSaveFailed after a colon: every period file of the vault folder vanished at once, as when a network share is unmounted, so FlatPlan writes nothing there. A clause, not a sentence.
  ///
  /// In en, this message translates to:
  /// **'the vault folder \"{path}\" has no period files any more'**
  String periodSaveReasonVaultEmptied({required String path});

  /// Why edits kept from an earlier session are not saved, put into periodSaveUnsaved after a colon: the selected vault cannot be opened now. A clause, not a sentence.
  ///
  /// In en, this message translates to:
  /// **'the vault cannot be opened'**
  String get periodSaveReasonVaultUnavailable;

  /// Message shown at the bottom of the window when a save found the period's file changed by another device or program, and the person's version, the newer one, was saved; the other version went to a side file.
  ///
  /// In en, this message translates to:
  /// **'\"{period}\" was also changed elsewhere. Your version is saved; the other one is kept in {file}.'**
  String periodSaveKeptMine({required String period, required String file});

  /// Message shown at the bottom of the window when a save found the period's file changed by another device or program more recently: that version stays and is shown, and the person's change went to a side file.
  ///
  /// In en, this message translates to:
  /// **'\"{period}\" was changed elsewhere more recently, and that version is shown. Your change is kept in {file}.'**
  String periodSaveKeptTheirs({required String period, required String file});

  /// Message shown at the bottom of the window when the period's own file could not be read or kept changing while FlatPlan saved, so the change was written to a side file and the period's file left as it was.
  ///
  /// In en, this message translates to:
  /// **'{mainFile} could not be read or kept changing, so your change to \"{period}\" was saved to {file} instead.'**
  String periodSaveSavedAside({
    required String mainFile,
    required String period,
    required String file,
  });

  /// Message shown at the bottom of the window when writing a period's edits to the vault failed; FlatPlan keeps the edits and retries.
  ///
  /// In en, this message translates to:
  /// **'Changes to \"{period}\" could not be saved yet: {reason}. FlatPlan keeps these changes and tries again.'**
  String periodSaveFailed({required String period, required String reason});

  /// Message shown at the bottom of the window when reading or writing the vault folder has taken more than a few seconds, as with a hung network share.
  ///
  /// In en, this message translates to:
  /// **'The vault folder is not responding. FlatPlan keeps your changes and saves them when it answers.'**
  String get periodSaveNotResponding;

  /// Under the name of an unreadable period file in Settings: where in the file the error is and what it is. A short technical note, not a sentence: it starts in lower case where the language allows.
  ///
  /// In en, this message translates to:
  /// **'line {line}, column {column}: {detail}'**
  String periodLoadYamlInvalid({
    required int line,
    required int column,
    required String detail,
  });

  /// Under the name of an unreadable period file in Settings: the file is valid YAML but not a set of "key: value" lines. "Mapping" is YAML's word for such a set: use the word your language's YAML texts use, or say "a set of key: value lines" when there is none. A short technical note, not a sentence: it starts in lower case where the language allows.
  ///
  /// In en, this message translates to:
  /// **'top level is not a mapping'**
  String get periodLoadNotAMapping;

  /// Under the name of an unreadable period file in Settings: a field that a period, or a category or payment in it, must have is absent or empty. A short technical note, not a sentence: it starts in lower case where the language allows.
  ///
  /// In en, this message translates to:
  /// **'line {line}: missing field \"{field}\"'**
  String periodLoadFieldMissing({required int line, required String field});

  /// Under the name of an unreadable period file in Settings: a field of a period, or of a category or payment in it, holds a value that does not fit it. A short technical note, not a sentence: it starts in lower case where the language allows.
  ///
  /// In en, this message translates to:
  /// **'line {line}: invalid field \"{field}\": {detail}'**
  String periodLoadFieldInvalid({
    required int line,
    required String field,
    required String detail,
  });

  /// Shown in place of a payment's comment when the payment has none.
  ///
  /// In en, this message translates to:
  /// **'No comment'**
  String get tagChipNoComment;

  /// Title of the dashboard card listing the most-spent #tags of the period.
  ///
  /// In en, this message translates to:
  /// **'Top tags'**
  String get topTagsTitle;

  /// Tooltip of the info icon on the Top tags card. #tag is how a user marks a tag in a payment's comment: keep the # as written.
  ///
  /// In en, this message translates to:
  /// **'Spending per #tag in payment comments: in this period, and in total across every period. A payment with several tags counts in full under each of them.'**
  String get topTagsTooltip;

  /// Heading, a single short word, of the Top tags card's first amount column: what each tag cost in this period.
  ///
  /// In en, this message translates to:
  /// **'period'**
  String get topTagsPeriodColumn;

  /// Heading, a single short word, of the Top tags card's second amount column: what each tag cost across all periods.
  ///
  /// In en, this message translates to:
  /// **'total'**
  String get topTagsTotalColumn;

  /// Label of the button that closes a dialog without making its change, such as the dialogs that edit a category or a period and the dialog that asks whether to trust a server's certificate.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Label of the button that confirms an edit dialog and saves the change (the dialogs that edit a category, a planned expense or a period) and of the button that saves the edit form of a remote vault.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Label of the button that confirms a dialog that creates an item, such as a category or a planned expense.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// Error under an amount field (a category's limit or threshold, a planned or recorded payment) while its text is no number, such as "abc" or "1.2.3".
  ///
  /// In en, this message translates to:
  /// **'Enter a number, e.g. {example}'**
  String commonAmountInvalid({required String example});

  /// Shown in place of a page's content when what it shows could not be loaded: the dashboard and the Stats page (the periods), a category's own screen and the Manage Categories page (their period).
  ///
  /// In en, this message translates to:
  /// **'Error: {detail}'**
  String commonLoadError({required String detail});

  /// Shown in place of a category's own screen and of the Manage Categories page when the period they were opened for does not exist (any more).
  ///
  /// In en, this message translates to:
  /// **'Period not found.'**
  String get commonPeriodNotFound;

  /// Shown in place of a category's own screen when the period has no category with that id (it was removed).
  ///
  /// In en, this message translates to:
  /// **'Category not found.'**
  String get categoryDetailCategoryNotFound;

  /// Line under the name of an expense category, at the top of its own screen: what has been spent against the limit.
  ///
  /// In en, this message translates to:
  /// **'Spent: {spent} / Limit: {limit}'**
  String categoryDetailSummaryExpense({
    required String spent,
    required String limit,
  });

  /// Line under the name of an income category, at the top of its own screen: what has been received against what was expected.
  ///
  /// In en, this message translates to:
  /// **'Received: {received} / Expected: {expected}'**
  String categoryDetailSummaryIncome({
    required String received,
    required String expected,
  });

  /// Badge at the top right of an income category's own screen once more has been received than expected: the surplus.
  ///
  /// In en, this message translates to:
  /// **'Extra: {amount}'**
  String categoryDetailExtra({required String amount});

  /// Badge at the top right of a category's own screen: what is left of the limit (negative when the limit is exceeded) or, for an income, what is still to be received.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {amount}'**
  String categoryDetailRemaining({required String amount});

  /// Small line on a completed planned expense when the amount really paid differs from the planned one.
  ///
  /// In en, this message translates to:
  /// **'paid {amount}'**
  String categoryDetailPaidAmount({required String amount});

  /// Small line on a completed planned income when the amount really received differs from the planned one.
  ///
  /// In en, this message translates to:
  /// **'received {amount}'**
  String categoryDetailReceivedAmount({required String amount});

  /// Tooltip of the pencil button on a planned expense or income that opens its editor.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get categoryDetailEdit;

  /// Tooltip of the cross button on a planned expense (or planned income), and the confirming button of the dialog that asks whether to remove it.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get categoryDetailRemove;

  /// Title of the dialog that asks for confirmation before a planned expense is removed.
  ///
  /// In en, this message translates to:
  /// **'Remove Planned Expense?'**
  String get categoryDetailRemovePlannedTitle;

  /// Title of the dialog that asks for confirmation before a planned income is removed.
  ///
  /// In en, this message translates to:
  /// **'Remove Planned Income?'**
  String get categoryDetailRemovePlannedIncomeTitle;

  /// Text of the dialog that asks for confirmation before a planned expense is removed: the actual payment ticked off against it goes too. Also shown for a planned income, whose received payment goes too.
  ///
  /// In en, this message translates to:
  /// **'This will remove \"{description}\" and any linked actual record.'**
  String categoryDetailRemovePlannedBody({required String description});

  /// Tooltip of the cross button on a received payment of an income category.
  ///
  /// In en, this message translates to:
  /// **'Remove income'**
  String get categoryDetailRemoveIncome;

  /// Tooltip of the cross button on a payment of an expense category.
  ///
  /// In en, this message translates to:
  /// **'Remove expense'**
  String get categoryDetailRemoveExpense;

  /// Label of the amount field in the row at the bottom of a category's own screen, where a payment is recorded.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get categoryDetailAmountLabel;

  /// Label of the comment field in the row at the bottom of an expense category's own screen, where a payment is recorded; it may carry #tags.
  ///
  /// In en, this message translates to:
  /// **'Comment / Merchant (Optional)'**
  String get categoryDetailCommentLabel;

  /// Label of the comment field in the row at the bottom of an income category's own screen, where a received payment is recorded: who or what it came from; it may carry #tags.
  ///
  /// In en, this message translates to:
  /// **'Comment / Source (Optional)'**
  String get categoryDetailIncomeCommentLabel;

  /// Heading of the list of planned incomes of an income category, left (or, on a narrow screen, above) of the received payments.
  ///
  /// In en, this message translates to:
  /// **'Planned Incomes'**
  String get categoryDetailPlannedIncomesTitle;

  /// Heading of the list of planned expenses of an expense category, left (or, on a narrow screen, above) of the payments.
  ///
  /// In en, this message translates to:
  /// **'Planned Expenses'**
  String get categoryDetailPlannedExpensesTitle;

  /// Heading of the list of payments really received in an income category.
  ///
  /// In en, this message translates to:
  /// **'Actual Income'**
  String get categoryDetailActualIncomeTitle;

  /// Heading of the list of payments really made in an expense category.
  ///
  /// In en, this message translates to:
  /// **'Actual Spending'**
  String get categoryDetailActualSpendingTitle;

  /// Shown in place of the list of planned incomes when an income category has none.
  ///
  /// In en, this message translates to:
  /// **'No planned incomes.'**
  String get categoryDetailNoPlannedIncomes;

  /// Shown in place of the list of planned expenses when an expense category has none.
  ///
  /// In en, this message translates to:
  /// **'No planned expenses.'**
  String get categoryDetailNoPlannedExpenses;

  /// Shown in place of the list of received payments when an income category has none yet.
  ///
  /// In en, this message translates to:
  /// **'No actual income yet.'**
  String get categoryDetailNoActualIncome;

  /// Shown in place of the list of payments when an expense category has none yet.
  ///
  /// In en, this message translates to:
  /// **'No actual spending yet.'**
  String get categoryDetailNoActualSpending;

  /// Label under the big figure of the budget scale (the infographic at the top of a daily-allowance category's own screen): how much can be spent per day for the rest of the period.
  ///
  /// In en, this message translates to:
  /// **'per day left'**
  String get budgetScalePerDayLeft;

  /// Label under the big figure of the budget scale of a finished period: what was spent per day on average.
  ///
  /// In en, this message translates to:
  /// **'averaged per day'**
  String get budgetScaleAveragedPerDay;

  /// Line under the "averaged per day" figure of a finished period: what the limit allowed per day.
  ///
  /// In en, this message translates to:
  /// **'{amount} / day planned'**
  String budgetScalePlannedPerDay({required String amount});

  /// An amount per day, in the budget scale's forecast sentence ("At last period's pace, {amount} / day → …"); it is set in a stronger style.
  ///
  /// In en, this message translates to:
  /// **'{amount} / day'**
  String budgetScaleAmountPerDay({required String amount});

  /// In the budget scale when the limit is already exceeded, in the error colour: under the big figure and in the legend of the Budget bar.
  ///
  /// In en, this message translates to:
  /// **'{amount} over the limit'**
  String budgetScaleOverLimit({required String amount});

  /// Tooltip of the "safe per shop" figure in the budget scale: how much history the advice is drawn from. The history is never shorter than two periods.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Based on your last {count} period.} other{Based on your last {count} periods.}}'**
  String budgetScaleBasedOnPeriods({required int count});

  /// Label under the big figure of the budget scale: how much one shopping trip can cost without endangering the rest of the period.
  ///
  /// In en, this message translates to:
  /// **'safe per shop'**
  String get budgetScaleSafePerShop;

  /// Line under the "safe per shop" figure: what a shopping trip usually cost in the past, for comparison.
  ///
  /// In en, this message translates to:
  /// **'usual shop {amount}'**
  String budgetScaleUsualShop({required String amount});

  /// Label under the big figure of the budget scale for a category without a big-purchase threshold: the median size of a purchase in the past; the line under it says how often the budget left affords one.
  ///
  /// In en, this message translates to:
  /// **'typical purchase'**
  String get budgetScaleTypicalPurchase;

  /// Label above the Budget bar of the budget scale, beside the mark showing where the limit lies.
  ///
  /// In en, this message translates to:
  /// **'Limit {amount}'**
  String budgetScaleLimit({required String amount});

  /// Label, a single short word, at the left of the first bar of the budget scale, which splits the limit into what is spent, held back and left.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budgetScaleBudgetRow;

  /// Label, a single short word, at the left of the second bar of the budget scale, which shows where the period lands at the previous period's pace.
  ///
  /// In en, this message translates to:
  /// **'Forecast'**
  String get budgetScaleForecastRow;

  /// Sentence under the Forecast bar of the budget scale. The rate and the verdict are set in a stronger style, so each reaches the view as a marker it replaces with styled text.
  ///
  /// In en, this message translates to:
  /// **'At last period\'s pace, {rate} → {projected} · {verdict}'**
  String budgetScaleForecast({
    required String rate,
    required String projected,
    required String verdict,
  });

  /// The verdict of the forecast sentence when the period will end over its limit; it is set in the error colour.
  ///
  /// In en, this message translates to:
  /// **'{amount} over budget'**
  String budgetScaleOverBudget({required String amount});

  /// The verdict of the forecast sentence when the period will end within its limit.
  ///
  /// In en, this message translates to:
  /// **'{amount} under the limit'**
  String budgetScaleUnderLimit({required String amount});

  /// First item of the legend of the Budget bar: what has been spent so far. The amount is set in a stronger style, so it reaches the view as a marker it replaces with styled text.
  ///
  /// In en, this message translates to:
  /// **'Spent {amount}'**
  String budgetScaleSpent({required String amount});

  /// Tooltip of the "Small purchases" item in the legend of the Budget bar: how much of the budget small purchases took in the past. The history is never shorter than two periods.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Small purchases took up to {share}% of the budget in your last {count} period.} other{Small purchases took up to {share}% of the budget in your last {count} periods.}}'**
  String budgetScaleReserveTooltip({required int share, required int count});

  /// Legend item of the Budget bar: the part of the budget held back for small purchases. The amount is set in a stronger style, so it reaches the view as a marker it replaces with styled text.
  ///
  /// In en, this message translates to:
  /// **'Small purchases {amount} · {share}% of limit'**
  String budgetScaleReserve({required String amount, required int share});

  /// Legend item of the Budget bar when the money held back for small purchases has been spent.
  ///
  /// In en, this message translates to:
  /// **'Small purchases reserve used up'**
  String get budgetScaleReserveUsedUp;

  /// Legend item of the Budget bar: the part of the budget for shopping trips, as the number of trips left times the safe cost of one, and how often a trip comes. The amount is set in a stronger style, so it reaches the view as a marker it replaces with styled text.
  ///
  /// In en, this message translates to:
  /// **'Shops {amount} = {trips} × {basket} · {cadence}'**
  String budgetScaleShops({
    required String amount,
    required String trips,
    required String basket,
    required String cadence,
  });

  /// How often something recurs in the budget scale: once in so many days. One message serves two referents, a shopping trip (in the Shops legend item) and a purchase (in the typical-purchase figure), so a translation must fit both: avoid a wording whose gender or agreement fits only one of them (a gendered "one"). The number is rounded to one decimal, so it may be fractional (2.5).
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{one every day} other{one every {days} days}}'**
  String budgetScaleCadence({required num days});

  /// Legend item of the Budget bar: the part of the budget still free to spend. The amount is set in a stronger style, so it reaches the view as a marker it replaces with styled text.
  ///
  /// In en, this message translates to:
  /// **'Remaining {amount}'**
  String budgetScaleRemaining({required String amount});

  /// Legend item of the Budget bar: the part of the budget still free to spend, as roughly so many typical purchases. The amount is set in a stronger style, so it reaches the view as a marker it replaces with styled text.
  ///
  /// In en, this message translates to:
  /// **'Remaining {amount} ≈ {count} × {typical} · from {purchases, plural, one{{purchases} past purchase} other{{purchases} past purchases}}'**
  String budgetScaleRemainingTypical({
    required String amount,
    required int count,
    required String typical,
    required int purchases,
  });

  /// Legend item of the Budget bar like the one with ≈, for when the free money does not afford even one typical purchase. The amount is set in a stronger style, so it reaches the view as a marker it replaces with styled text.
  ///
  /// In en, this message translates to:
  /// **'Remaining {amount} < 1 × {typical} · from {purchases, plural, one{{purchases} past purchase} other{{purchases} past purchases}}'**
  String budgetScaleRemainingLessThanOne({
    required String amount,
    required String typical,
    required int purchases,
  });

  /// Title of the dialog that opens when a planned expense is ticked off: it asks what was really paid.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid'**
  String get plannedPaymentTitlePaid;

  /// Title of the dialog that opens when a planned income is ticked off: it asks what was really received.
  ///
  /// In en, this message translates to:
  /// **'Mark as received'**
  String get plannedPaymentTitleReceived;

  /// Line under the planned expense's description in the Mark as paid dialog: the amount that was planned.
  ///
  /// In en, this message translates to:
  /// **'Planned {amount}'**
  String plannedPaymentPlanned({required String amount});

  /// Label of the amount field in the Mark as paid dialog of a planned expense.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get plannedPaymentAmountPaid;

  /// Label of the amount field in the Mark as received dialog of a planned income.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get plannedPaymentAmountReceived;

  /// Label of the confirming button of the Mark as paid dialog; it records the payment.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get plannedPaymentConfirmPaid;

  /// Label of the confirming button of the Mark as received dialog; it records the income.
  ///
  /// In en, this message translates to:
  /// **'Mark received'**
  String get plannedPaymentConfirmReceived;

  /// Tooltip of the arrow button at the top left of the Manage Categories page; it returns to the period's dashboard.
  ///
  /// In en, this message translates to:
  /// **'Back to Period'**
  String get categoryEditorBackTooltip;

  /// Headline of the page that lists a period's categories for editing; the period's name sits under it.
  ///
  /// In en, this message translates to:
  /// **'Manage Categories'**
  String get categoryEditorTitle;

  /// Label of the button, beside a plus icon, at the top right of the Manage Categories page that opens the dialog creating a category.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get categoryEditorAddCategory;

  /// Line under the headline of the Manage Categories page: how many categories the period has. The number decides the plural: 1 category, 2 categories.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} category configured} other{{count} categories configured}}'**
  String categoryEditorCount({required int count});

  /// Heading in the middle of the Manage Categories page when the period has no category.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get categoryEditorEmptyTitle;

  /// Hint under the No categories yet heading. It names the Add Category button, so it must use the same words as that button's label.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add Category\" to get started.'**
  String get categoryEditorEmptyHint;

  /// Title of the dialog that asks for confirmation before a category is deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get categoryEditorDeleteTitle;

  /// Text of the dialog that asks for confirmation before an expense category (mandatory or optional) is deleted: its planned and recorded payments go with it.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? All planned and recorded expenses in this category will be lost.'**
  String categoryEditorDeleteBodyExpense({required String name});

  /// Text of the dialog that asks for confirmation before an income category is deleted: its planned and recorded incomes go with it.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? All planned and recorded incomes in this category will be lost.'**
  String categoryEditorDeleteBodyIncome({required String name});

  /// Label of the red button of the delete-category dialog that deletes the category.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get categoryEditorDeleteConfirm;

  /// Snackbar shown after a category was deleted on the Manage Categories page.
  ///
  /// In en, this message translates to:
  /// **'Category \"{name}\" deleted'**
  String categoryEditorDeleted({required String name});

  /// Small red badge at the left of a category's row on the Manage Categories page: the category is a mandatory expense.
  ///
  /// In en, this message translates to:
  /// **'Mandatory'**
  String get categoryEditorBadgeMandatory;

  /// Small badge at the left of a category's row on the Manage Categories page: the category is an optional expense.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get categoryEditorBadgeOptional;

  /// Small green badge at the left of a category's row on the Manage Categories page: the category is an income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categoryEditorBadgeIncome;

  /// Badge at the right of an expense category's row on the Manage Categories page: the spending limit set for the category.
  ///
  /// In en, this message translates to:
  /// **'{amount} limit'**
  String categoryEditorLimitBadge({required String amount});

  /// Badge at the right of an income category's row on the Manage Categories page: the income expected for the category.
  ///
  /// In en, this message translates to:
  /// **'{amount} expected'**
  String categoryEditorExpectedBadge({required String amount});

  /// Tooltip of the small calendar icon on a category's row on the Manage Categories page: the category shows a per-day budget.
  ///
  /// In en, this message translates to:
  /// **'Daily allowance enabled'**
  String get categoryEditorDailyAllowanceTooltip;

  /// Tooltip of the checklist icon and number on an expense category's row on the Manage Categories page: how many planned expenses the category has. The number decides the plural: 1 planned expense, 2 planned expenses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} planned expense} other{{count} planned expenses}}'**
  String categoryEditorPlannedExpensesTooltip({required int count});

  /// Tooltip of the checklist icon and number on an income category's row on the Manage Categories page: how many planned incomes the category has. The number decides the plural: 1 planned income, 2 planned incomes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} planned income} other{{count} planned incomes}}'**
  String categoryEditorPlannedIncomesTooltip({required int count});

  /// Tooltip of the trash button at the right of a category's row on the Manage Categories page; it opens the delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get categoryEditorDeleteTooltip;

  /// Title of the dialog that edits an existing category.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get categoryDialogTitleEdit;

  /// Title of the dialog that creates a category.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get categoryDialogTitleNew;

  /// Label of the name field of the category dialog.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryDialogNameLabel;

  /// Hint inside the empty name field of the category dialog: two examples of category names.
  ///
  /// In en, this message translates to:
  /// **'e.g. Groceries, Rent'**
  String get categoryDialogNameHint;

  /// Label of the description field of the category dialog; the field may stay empty.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get categoryDialogDescriptionLabel;

  /// Label of the amount field of the category dialog for an expense category: the most the category should spend in a period; the field may stay empty.
  ///
  /// In en, this message translates to:
  /// **'Spending Limit (optional)'**
  String get categoryDialogLimitLabel;

  /// Label of the amount field of the category dialog for an income category: the income the category should bring in a period; the field may stay empty.
  ///
  /// In en, this message translates to:
  /// **'Expected Amount (optional)'**
  String get categoryDialogExpectedLabel;

  /// Hint inside the empty amount field of the category dialog: an example amount, written the way the language writes decimals.
  ///
  /// In en, this message translates to:
  /// **'e.g. 500.00'**
  String get categoryDialogLimitHint;

  /// Label above the drop-down list in the category dialog that picks what kind of category it is.
  ///
  /// In en, this message translates to:
  /// **'Category Type'**
  String get categoryDialogTypeLabel;

  /// Entry of the category type drop-down: spending that cannot be skipped (rent, bills).
  ///
  /// In en, this message translates to:
  /// **'Mandatory Expense'**
  String get categoryDialogTypeMandatory;

  /// Entry of the category type drop-down: spending that is a choice (groceries, fun).
  ///
  /// In en, this message translates to:
  /// **'Optional Expense'**
  String get categoryDialogTypeOptional;

  /// Entry of the category type drop-down: money coming in.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categoryDialogTypeIncome;

  /// Title of the switch in the category dialog that turns the per-day budget of the category on.
  ///
  /// In en, this message translates to:
  /// **'Daily Allowance'**
  String get categoryDialogDailyAllowance;

  /// Line under the Daily Allowance switch of the category dialog.
  ///
  /// In en, this message translates to:
  /// **'Show per-day remaining budget for this category.'**
  String get categoryDialogDailyAllowanceHint;

  /// Label of the field, shown once Daily Allowance is on, that sets the amount from which a payment counts as a shop (a big purchase).
  ///
  /// In en, this message translates to:
  /// **'Big-purchase threshold'**
  String get categoryDialogThresholdLabel;

  /// Helper text under the big-purchase threshold field when there is no suggestion: what the threshold does.
  ///
  /// In en, this message translates to:
  /// **'Amounts at or above this count as a shop; below it as small incidental spending. Leave empty to skip the per-shop advice.'**
  String get categoryDialogThresholdHelper;

  /// Helper text under the big-purchase threshold field when the app can suggest a value from the period's history: the suggestion first, then what the threshold does.
  ///
  /// In en, this message translates to:
  /// **'Suggested from your history: {amount} — amounts at or above this count as a shop; below it as small incidental spending. Leave empty to skip the per-shop advice.'**
  String categoryDialogThresholdHelperSuggested({required String amount});

  /// Snackbar shown after an existing category was saved from the category dialog.
  ///
  /// In en, this message translates to:
  /// **'Category \"{name}\" updated'**
  String categoryDialogUpdated({required String name});

  /// Snackbar shown instead of 'Category … updated' when the category being edited in the dialog was deleted meanwhile, on another device or in the vault folder, so the dialog's change could not be applied.
  ///
  /// In en, this message translates to:
  /// **'This category was removed elsewhere, so the change was not applied'**
  String get categoryDialogRemovedElsewhere;

  /// Snackbar shown after a new category was created from the category dialog.
  ///
  /// In en, this message translates to:
  /// **'Category \"{name}\" added'**
  String categoryDialogAdded({required String name});

  /// Snackbar shown after the first period of a vault was created.
  ///
  /// In en, this message translates to:
  /// **'Period \"{name}\" created!'**
  String periodDialogCreated({required String name});

  /// Snackbar shown when a new period (the first one, or a rollover) could not be created because the vault cannot be opened; nothing was saved or kept.
  ///
  /// In en, this message translates to:
  /// **'Period \"{name}\" was not created: {reason}'**
  String periodDialogNotCreated({required String name, required String reason});

  /// Snackbar shown after the next period was generated from the current one.
  ///
  /// In en, this message translates to:
  /// **'Successfully rolled over to {name}!'**
  String periodDialogRolledOver({required String name});

  /// Snackbar shown after the Edit Period dialog saved a change to a period's name or start date.
  ///
  /// In en, this message translates to:
  /// **'Period \"{name}\" updated.'**
  String periodDialogUpdated({required String name});

  /// Label, followed by a button showing the date, in the three period dialogs (create first, generate next, edit): the day the period starts.
  ///
  /// In en, this message translates to:
  /// **'Start Date:'**
  String get periodDialogStartDate;

  /// Title of the dialog that renames a period and moves its start date.
  ///
  /// In en, this message translates to:
  /// **'Edit Period'**
  String get periodDialogEditTitle;

  /// Label of the name field of the Edit Period dialog.
  ///
  /// In en, this message translates to:
  /// **'Period Name'**
  String get periodDialogNameLabel;

  /// Note with an info icon in the Edit Period dialog: where the period before this one ends.
  ///
  /// In en, this message translates to:
  /// **'The previous period will end the day before this start date.'**
  String get periodDialogEditPreviousEnds;

  /// Warning in red in the Edit Period dialog, shown when the new start date moves the period past other periods. The move can go either way, to a later date or an earlier one, so the text must not say "after" or "later than".
  ///
  /// In en, this message translates to:
  /// **'This moves the period past {names}. Periods run in start-date order, so the sidebar order and the current period may change.'**
  String periodDialogEditMovesPast({required String names});

  /// A period's name in quotation marks, as the edit-period warning lists the periods a move passes. The quotation marks belong to the message so a language can use its own (« », „ “).
  ///
  /// In en, this message translates to:
  /// **'\"{name}\"'**
  String periodDialogQuotedName({required String name});

  /// Joins the last two items of a list of period names, which are already quoted: the items before them are separated by commas in the code, this message supplies the conjunction.
  ///
  /// In en, this message translates to:
  /// **'{rest} and {last}'**
  String periodDialogNamesAnd({required String rest, required String last});

  /// Title of the dialog that creates the first period of an empty vault.
  ///
  /// In en, this message translates to:
  /// **'Create First Period'**
  String get periodDialogCreateFirstTitle;

  /// Label of the name field of the Create First Period dialog; the example in brackets names a month and a year, so use a month of your language.
  ///
  /// In en, this message translates to:
  /// **'Period Name (e.g. February 2026)'**
  String get periodDialogCreateFirstNameLabel;

  /// Label of the currency field of the Create First Period dialog; the examples are ISO currency codes.
  ///
  /// In en, this message translates to:
  /// **'Base Currency (e.g. EUR, USD)'**
  String get periodDialogCurrencyLabel;

  /// Note with an info icon in the Create First Period dialog: how the period's end date is worked out.
  ///
  /// In en, this message translates to:
  /// **'End date is computed automatically: 30 days from start, or until the next period begins.'**
  String get periodDialogCreateFirstEndDate;

  /// Label of the confirming button of the Create First Period dialog.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get periodDialogCreateConfirm;

  /// Title of the dialog that creates the next period from the current one.
  ///
  /// In en, this message translates to:
  /// **'Generate Next Period'**
  String get periodDialogGenerateTitle;

  /// Label of the name field of the Generate Next Period dialog; the example in brackets names a month and a year, so use a month of your language.
  ///
  /// In en, this message translates to:
  /// **'New Period Name (e.g. March 2026)'**
  String get periodDialogGenerateNameLabel;

  /// Note with a copy icon in the Generate Next Period dialog: what the new period takes over from the current one.
  ///
  /// In en, this message translates to:
  /// **'Categories and recurring planned payments are carried over from \"{template}\". One-off payments and spending are not.'**
  String periodDialogGenerateCarriedOver({required String template});

  /// Note with an info icon in the Generate Next Period dialog: where the current period ends once the new one starts.
  ///
  /// In en, this message translates to:
  /// **'The previous period will automatically end the day before this start date.'**
  String get periodDialogGeneratePreviousEnds;

  /// Label of the confirming button of the Generate Next Period dialog.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get periodDialogGenerateConfirm;

  /// Due date of a planned expense that falls on the same day every month, in the category screen's list of planned payments. English writes the day as an ordinal (1st, 2nd, 3rd, 4th, 11th, 21st). The case names one, two, few and other are the English ordinal categories (1st, 2nd, 3rd, and every other day), chosen by the app; all four cases must stay, but a language without such endings may give every case the same text.
  ///
  /// In en, this message translates to:
  /// **'{ordinal, select, one{{day}st of month} two{{day}nd of month} few{{day}rd of month} other{{day}th of month}}'**
  String plannedExpenseDueDayOfMonth({
    required int day,
    required String ordinal,
  });

  /// Title of the dialog that edits an existing planned expense.
  ///
  /// In en, this message translates to:
  /// **'Edit Planned Expense'**
  String get plannedExpenseTitleEdit;

  /// Title of the dialog that edits an existing planned income.
  ///
  /// In en, this message translates to:
  /// **'Edit Planned Income'**
  String get plannedIncomeTitleEdit;

  /// Title of the dialog that creates a planned expense.
  ///
  /// In en, this message translates to:
  /// **'New Planned Expense'**
  String get plannedExpenseTitleNew;

  /// Title of the dialog that creates a planned income.
  ///
  /// In en, this message translates to:
  /// **'New Planned Income'**
  String get plannedIncomeTitleNew;

  /// Label of the description field of the planned expense dialog.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get plannedExpenseDescriptionLabel;

  /// Hint inside the empty description field of the planned expense dialog: two examples of planned expenses.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rent, Insurance'**
  String get plannedExpenseDescriptionHint;

  /// Hint inside the empty description field of the planned income dialog: two examples of planned incomes.
  ///
  /// In en, this message translates to:
  /// **'e.g. Salary, Bonus'**
  String get plannedIncomeDescriptionHint;

  /// Label of the amount field of the planned expense dialog.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get plannedExpenseAmountLabel;

  /// Hint inside the empty amount field of the planned expense dialog: an example amount, written the way the language writes decimals.
  ///
  /// In en, this message translates to:
  /// **'e.g. 150.00'**
  String get plannedExpenseAmountHint;

  /// Label above the two-way switch of the planned expense dialog that chooses how the due date is given.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get plannedExpenseDueDateTitle;

  /// Label above the two-way switch of the planned income dialog that chooses how the day the income is expected on is given.
  ///
  /// In en, this message translates to:
  /// **'Expected Date'**
  String get plannedIncomeDueDateTitle;

  /// Left segment of the switch in the planned expense dialog: the payment is due on the same day every month.
  ///
  /// In en, this message translates to:
  /// **'Day of Month'**
  String get plannedExpenseDueTypeDayOfMonth;

  /// Right segment of the switch in the planned expense dialog: the payment is due on one calendar date.
  ///
  /// In en, this message translates to:
  /// **'Exact Date'**
  String get plannedExpenseDueTypeExact;

  /// Label of the day field of the planned expense dialog, shown when the due date is a day of the month.
  ///
  /// In en, this message translates to:
  /// **'Day (1-31)'**
  String get plannedExpenseDayLabel;

  /// Label of the date field of the planned expense dialog, shown when the due date is one exact date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get plannedExpenseDateLabel;

  /// Shown in the date field of the planned expense dialog until a date has been picked.
  ///
  /// In en, this message translates to:
  /// **'Select a date'**
  String get plannedExpenseDatePlaceholder;

  /// Snackbar shown after an existing planned expense was saved from its dialog.
  ///
  /// In en, this message translates to:
  /// **'Planned expense \"{description}\" updated'**
  String plannedExpenseUpdated({required String description});

  /// Snackbar shown after an existing planned income was saved from its dialog.
  ///
  /// In en, this message translates to:
  /// **'Planned income \"{description}\" updated'**
  String plannedIncomeUpdated({required String description});

  /// Snackbar shown instead of 'Planned expense … updated' when the planned expense being edited was deleted meanwhile, on another device or in the vault folder, so the dialog's change could not be applied.
  ///
  /// In en, this message translates to:
  /// **'This planned expense was removed elsewhere, so the change was not applied'**
  String get plannedExpenseRemovedElsewhere;

  /// Snackbar shown instead of 'Planned income … updated' when the planned income being edited was deleted meanwhile, on another device or in the vault folder, so the dialog's change could not be applied.
  ///
  /// In en, this message translates to:
  /// **'This planned income was removed elsewhere, so the change was not applied'**
  String get plannedIncomeRemovedElsewhere;

  /// Snackbar shown after a new planned expense was created from its dialog.
  ///
  /// In en, this message translates to:
  /// **'Planned expense \"{description}\" added'**
  String plannedExpenseAdded({required String description});

  /// Snackbar shown after a new planned income was created from its dialog.
  ///
  /// In en, this message translates to:
  /// **'Planned income \"{description}\" added'**
  String plannedIncomeAdded({required String description});

  /// Title at the top of the Stats page, beside the chart icon.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get statsTitle;

  /// Shown in place of the Stats page's list and chart while the vault has no period that has started.
  ///
  /// In en, this message translates to:
  /// **'No periods to chart yet.'**
  String get statsNoPeriods;

  /// The Stats page's range, meaning no narrowing: the label of the button at the top right when no month range is set, and the first choice of the range dialog.
  ///
  /// In en, this message translates to:
  /// **'All periods'**
  String get statsAllPeriods;

  /// Label of the button at the top right of the Stats page when a month range is set: its first and last month. The en dash between them reads as "to"; a language may write the span in its own way.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String statsRangeSpan({required String start, required String end});

  /// Title of the dialog opened by the range button of the Stats page, where the user picks which periods to chart.
  ///
  /// In en, this message translates to:
  /// **'Period range'**
  String get statsRangeTitle;

  /// Second choice of the range dialog: the user picks a first and a last month from the two month menus beneath it.
  ///
  /// In en, this message translates to:
  /// **'From – to'**
  String get statsRangeFromTo;

  /// Label of the range dialog's button that applies the chosen range to the chart.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get statsRangeApply;

  /// Name of the first row of the Stats page's list of things to chart: everything spent and everything earned in each period, drawn as two lines. The list is narrow, so a short translation fits better.
  ///
  /// In en, this message translates to:
  /// **'All (spent & earned)'**
  String get statsSubjectAll;

  /// Heading, shown in capitals, of the Stats list's group that holds the whole-period row. A language that does not capitalise may write it in its usual case.
  ///
  /// In en, this message translates to:
  /// **'TOTALS'**
  String get statsGroupTotals;

  /// Heading, shown in capitals, of the Stats list's group of expense categories. A language that does not capitalise may write it in its usual case.
  ///
  /// In en, this message translates to:
  /// **'EXPENSES'**
  String get statsGroupExpenses;

  /// Heading, shown in capitals, of the Stats list's group of income categories. A language that does not capitalise may write it in its usual case.
  ///
  /// In en, this message translates to:
  /// **'INCOME'**
  String get statsGroupIncome;

  /// Heading, shown in capitals, of the Stats list's group of payment tags. A language that does not capitalise may write it in its usual case.
  ///
  /// In en, this message translates to:
  /// **'TAGS'**
  String get statsGroupTags;

  /// Hint of the search box above the Stats list, which filters the categories and tags by name.
  ///
  /// In en, this message translates to:
  /// **'Search…'**
  String get statsSearchHint;

  /// Name of the line that charts everything spent in each period, in the Stats legend, the chart's tooltip and the title of the payments list under the chart.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get statsLineSpent;

  /// Name of the line that charts everything earned in each period, in the Stats legend, the chart's tooltip and the title of the payments list under the chart.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get statsLineEarned;

  /// Shown in the Stats chart's place when the chosen month range holds no period that has started.
  ///
  /// In en, this message translates to:
  /// **'No periods in this range.'**
  String get statsNoPeriodsInRange;

  /// Shown under the Stats chart when every ticked subject has nothing but zeros or gaps in the periods shown.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded for these subjects in this range.'**
  String get statsNothingRecorded;

  /// How many payments a picked dot on the Stats chart adds up, in the header of the payments list under the chart; an amount follows it after a bullet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} payment} other{{count} payments}}'**
  String statsPaymentCount({required int count});

  /// Shown in the payments list under the Stats chart when the picked dot has no payment behind it.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded in this period.'**
  String get statsPaymentsEmpty;

  /// Tooltip of the button that closes the payments list under the Stats chart.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get statsPaymentsClose;

  /// Line of the Stats chart's tooltip under an expense category's amount: the category's budget limit for the period. Two spaces separate the word from the amount, and the line break before the line is added in code.
  ///
  /// In en, this message translates to:
  /// **'limit  {amount}'**
  String statsChartTooltipLimit({required String amount});

  /// Line of the Stats chart's tooltip under an income category's amount: the income expected of the category in the period. Two spaces separate the word from the amount, and the line break before the line is added in code.
  ///
  /// In en, this message translates to:
  /// **'expected  {amount}'**
  String statsChartTooltipExpected({required String amount});

  /// Sync problem, shown in full under the dashboard banner, after "Sync failed:" in the vault switcher and the vault list, and on its own in a remote vault's connect form. The secure (TLS) connection to the vault's server could not be set up.
  ///
  /// In en, this message translates to:
  /// **'Secure connection to {host} failed: {detail}'**
  String syncProblemTls({required String host, required String detail});

  /// Sync problem, shown in full under the dashboard banner, after "Sync failed:" in the vault switcher and the vault list, and on its own in a remote vault's connect form. The vault's server did not answer in time. The number of seconds decides the plural; the unit is the abbreviation for seconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, one{{host} did not answer within {seconds} s.} other{{host} did not answer within {seconds} s.}}'**
  String syncProblemTimeout({required String host, required int seconds});

  /// Sync problem, shown in full under the dashboard banner, after "Sync failed:" in the vault switcher and the vault list, and on its own in a remote vault's connect form. The vault's server could not be reached: no network, a refused connection or an unknown host.
  ///
  /// In en, this message translates to:
  /// **'Could not reach {host}: {detail}'**
  String syncProblemNetwork({required String host, required String detail});

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The vault's server asked to come back later (an HTTP 502, 503 or 504 answer, or 429 for "too many requests"). The app retries on its own.
  ///
  /// In en, this message translates to:
  /// **'{host} answered {status}; will retry later.'**
  String syncProblemBusy({required String host, required int status});

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. GitHub's rate limit was reached. The app retries on its own. FlatPlan is the app's name: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'GitHub asked FlatPlan to slow down; will retry later.'**
  String get syncProblemRateLimited;

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The server refused the vault's access token and gave no reason. The token is replaced in the vault settings.
  ///
  /// In en, this message translates to:
  /// **'{provider, select, gitlab{GitLab rejected the token. Replace it in the vault settings.} github{GitHub rejected the token. Replace it in the vault settings.} other{The server rejected the token. Replace it in the vault settings.}}'**
  String syncProblemAuthRejected({required String provider});

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The server refused the vault's access token and said why. The token is replaced in the vault settings.
  ///
  /// In en, this message translates to:
  /// **'{provider, select, gitlab{GitLab rejected the token: {reason}. Replace it in the vault settings.} github{GitHub rejected the token: {reason}. Replace it in the vault settings.} other{The server rejected the token: {reason}. Replace it in the vault settings.}}'**
  String syncProblemAuthRejectedReason({
    required String provider,
    required String reason,
  });

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The server's TLS certificate is not trusted and does not match the one the vault pinned. The user decides in the vault settings whether to trust it.
  ///
  /// In en, this message translates to:
  /// **'The certificate of {host} is not trusted or has changed. Trust it in the vault settings.'**
  String syncProblemCertificate({required String host});

  /// Sync problem, shown in full under the dashboard banner, after "Sync failed:" in the vault switcher and the vault list, and on its own in a remote vault's connect form. The server refused a request and gave no message of its own, so only the HTTP status is shown. Keep "HTTP" as written.
  ///
  /// In en, this message translates to:
  /// **'HTTP {status}'**
  String syncProblemRequestStatus({required int status});

  /// Sync problem, shown in full under the dashboard banner, after "Sync failed:" in the vault switcher and the vault list, and on its own in a remote vault's connect form. The server answered something that could not be read.
  ///
  /// In en, this message translates to:
  /// **'{provider, select, gitlab{Unexpected answer from GitLab: {detail}} github{Unexpected answer from GitHub: {detail}} other{Unexpected answer from the server: {detail}}}'**
  String syncProblemUnexpectedAnswer({
    required String provider,
    required String detail,
  });

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. GitLab accepted a file but did not say which stored object it became. A blob id is the identifier git gives a file's content.
  ///
  /// In en, this message translates to:
  /// **'GitLab did not return a blob id for {path}'**
  String syncProblemBlobIdMissing({required String path});

  /// Sync problem, shown in full under the dashboard banner, after "Sync failed:" in the vault switcher and the vault list, and on its own in a remote vault's connect form. The server answered with a redirect to another address, which the app does not follow (the repository was probably renamed or moved).
  ///
  /// In en, this message translates to:
  /// **'{provider, select, github{GitHub redirects to {location}.} other{The server redirects to {location}.}}'**
  String syncProblemRedirected({
    required String provider,
    required String location,
  });

  /// Sync problem, shown in full under the dashboard banner, after "Sync failed:" in the vault switcher and the vault list, and on its own in a remote vault's connect form. The server answered with a redirect but did not say where to, so the app cannot follow it. Keep "HTTP" as written.
  ///
  /// In en, this message translates to:
  /// **'{provider, select, github{GitHub answered HTTP {status} without saying where to.} other{The server answered HTTP {status} without saying where to.}}'**
  String syncProblemRedirectedNoLocation({
    required String provider,
    required int status,
  });

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The vault's repository was renamed on the server, so the vault no longer points at it. Needs the user's attention.
  ///
  /// In en, this message translates to:
  /// **'{repository} was renamed to {newName}. Create a new vault for it.'**
  String syncProblemRenamed({
    required String repository,
    required String newName,
  });

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The vault's repository moved to another address, so the vault no longer points at it. Needs the user's attention.
  ///
  /// In en, this message translates to:
  /// **'{repository} has moved. Create a new vault for it.'**
  String syncProblemMoved({required String repository});

  /// Sync problem, shown in full under the dashboard banner, after "Sync failed:" in the vault switcher and the vault list, and on its own in a remote vault's connect form. The vault's repository does not exist on the server (for GitHub, also when the token has no access to it). Needs the user's attention.
  ///
  /// In en, this message translates to:
  /// **'{provider, select, github{Repository {repository} was not found, or the token cannot see it. It may have been renamed or deleted.} other{Repository {repository} was not found. It may have been renamed or deleted.}}'**
  String syncProblemRepositoryMissing({
    required String provider,
    required String repository,
  });

  /// Sync problem, shown in full under the dashboard banner, after "Sync failed:" in the vault switcher and the vault list, and on its own in a remote vault's connect form. Another repository now lives at the path the vault was created with, so syncing could mix up two budgets. Needs the user's attention.
  ///
  /// In en, this message translates to:
  /// **'{repository} is no longer the repository this vault was created with. Create a new vault.'**
  String syncProblemRepositoryReplaced({required String repository});

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The vault's GitHub repository is archived: it can be read but not changed. Needs the user's attention.
  ///
  /// In en, this message translates to:
  /// **'{repository} is archived on GitHub, so nothing can be pushed to it.'**
  String syncProblemRepositoryArchived({required String repository});

  /// Sync problem, shown in full under the dashboard banner, after "Sync failed:" in the vault switcher and the vault list, and on its own in a remote vault's connect form. The vault's branch does not exist in the repository.
  ///
  /// In en, this message translates to:
  /// **'Branch \'{branch}\' was not found in {repository}.'**
  String syncProblemBranchMissing({
    required String branch,
    required String repository,
  });

  /// Sync problem, shown in full under the dashboard banner, after "Sync failed:" in the vault switcher and the vault list, and on its own in a remote vault's connect form. The vault's folder in the repository is a file.
  ///
  /// In en, this message translates to:
  /// **'\'{path}\' is a file, not a folder.'**
  String syncProblemNotAFolder({required String path});

  /// Sync problem, shown in full under the dashboard banner, after "Sync failed:" in the vault switcher and the vault list, and on its own in a remote vault's connect form. GitHub returned only part of the vault's folder, so syncing it could delete files that exist. FlatPlan is the app's name: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'GitHub listed \'{folder}\' only in part, so FlatPlan will not sync it.'**
  String syncProblemPartialListing({required String folder});

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The server refused to take the vault's changes: the branch is protected or the token may not write. Keep Maintainer, Contents: Read and write and write:repository as written: they are names in the server's own settings.
  ///
  /// In en, this message translates to:
  /// **'{provider, select, gitlab{GitLab refused the push to \'{branch}\': {detail}. Use another branch or a token with the Maintainer role.} github{GitHub refused the push to \'{branch}\': {detail}. Check that the token has Contents: Read and write and the branch is not protected.} other{The server refused the push to \'{branch}\': {detail}. Check that the token has write:repository and the branch is not protected.}}'**
  String syncProblemPushRefused({
    required String provider,
    required String branch,
    required String detail,
  });

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The server's files changed on every attempt, so the push was given up for now. The app retries on its own.
  ///
  /// In en, this message translates to:
  /// **'The remote kept changing during sync; will retry later.'**
  String get syncProblemKeptChanging;

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. Shown when a sync failed and the error has no text of its own.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get syncProblemUnknown;

  /// Status line of a remote vault in the vault switcher and the vault list while a sync runs.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncStatusSyncing;

  /// Status line of a remote vault whose server cannot be reached. When changes wait to be sent, the pending text follows it after a bullet.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get syncStatusOffline;

  /// Status line of a remote vault with edits not sent yet, alone or after "Offline" and a bullet. The number decides the plural: 1 change, 2 changes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} change pending} other{{count} changes pending}}'**
  String syncStatusPending({required int count});

  /// Status line of a remote vault whose last sync failed for a reason that has no text of its own.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncStatusFailed;

  /// Status line of a remote vault whose last sync failed, with the reason after the colon.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {problem}'**
  String syncStatusFailedWith({required String problem});

  /// Status line of a remote vault that has never been synced.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncStatusNever;

  /// Status line of a remote vault that was synced less than a minute ago.
  ///
  /// In en, this message translates to:
  /// **'Synced just now'**
  String get syncStatusSyncedNow;

  /// Status line of a remote vault that was synced between one minute and one hour ago. The number decides the plural; "min" is the abbreviation for minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, one{Synced {minutes} min ago} other{Synced {minutes} min ago}}'**
  String syncStatusSyncedMinutes({required int minutes});

  /// Status line of a remote vault that was synced between one hour and one day ago. The number decides the plural; "h" is the abbreviation for hours.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, one{Synced {hours} h ago} other{Synced {hours} h ago}}'**
  String syncStatusSyncedHours({required int hours});

  /// Status line of a remote vault that was synced a day or more ago. The number decides the plural; "d" is the abbreviation for days.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Synced {days} d ago} other{Synced {days} d ago}}'**
  String syncStatusSyncedDays({required int days});

  /// Second line of the vault switcher in the sidebar, in the error colour, when the open vault cannot be opened or its sync needs the user (a rejected token, a repository that changed).
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get vaultSwitcherNeedsAttention;

  /// Tooltip of the vault switcher at the bottom of the sidebar, which opens a menu of the vaults.
  ///
  /// In en, this message translates to:
  /// **'Switch vault'**
  String get vaultSwitcherTooltip;

  /// Last item of the vault switcher's menu; it opens the list of vaults. The ellipsis tells that it opens another page.
  ///
  /// In en, this message translates to:
  /// **'Manage vaults…'**
  String get vaultSwitcherManage;

  /// The name of the first vault FlatPlan creates on a first launch, in the language the app shows at that moment. It is only the starting name: the user can rename the vault, and an existing vault keeps its name.
  ///
  /// In en, this message translates to:
  /// **'My budget'**
  String get vaultsDefaultName;

  /// Why a vault cannot be removed when it is the only one left. It appears under the list of vaults, as the tooltip of the disabled Remove button on the vault's edit page, and in place of the removal failure's reason.
  ///
  /// In en, this message translates to:
  /// **'The last vault cannot be removed.'**
  String get vaultsLastNotRemovable;

  /// Why the selected vault cannot be opened when it was made for a storage service this version of FlatPlan does not know (for example by a newer version). Shown in the red box of the Vault section in Settings and on the dashboard, and as the location line of such a vault in the list of vaults.
  ///
  /// In en, this message translates to:
  /// **'This vault type is not supported in this version.'**
  String get vaultAccessKindUnsupported;

  /// Why the selected remote vault cannot be opened: the access token it needs is no longer in the system's secure storage. Shown in the red box of the Vault section in Settings and on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'Sign in to this vault again in its settings.'**
  String get vaultAccessSecretMissing;

  /// Why the selected vault cannot be opened: the folder the user picked for it is gone (moved, renamed or on a disk that is not connected). Shown in the red box of the Vault section in Settings and on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'The folder \"{path}\" could not be found. Choose it again in the vault settings.'**
  String vaultAccessFolderMissing({required String path});

  /// Why the selected vault cannot be used right now: every period file of the user-picked vault folder vanished at once, as when a network share is unmounted or a disk unplugged and only the empty mount point is left. FlatPlan writes nothing there and shows the vault as unavailable until the files are back. Shown on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'The vault folder \"{path}\" has no period files any more. If it is on a disk or a network share, connect it again.'**
  String vaultFolderEmptied({required String path});

  /// Why the selected vault cannot be opened: the system refused FlatPlan access to the folder the user picked (macOS asks for permission once per folder). Shown in the red box of the Vault section in Settings and on the dashboard. The sibling message with a reason is used when the system explains.
  ///
  /// In en, this message translates to:
  /// **'FlatPlan could not open \"{path}\": access was denied. Choose the folder again in the vault settings.'**
  String vaultAccessFolderDenied({required String path});

  /// Why the selected vault cannot be opened: the system's permission to the folder the user picked no longer works (macOS keeps a bookmark that can go stale). Shown in the red box of the Vault section in Settings and on the dashboard. The reason is the system's own text, in brackets.
  ///
  /// In en, this message translates to:
  /// **'FlatPlan could not open \"{path}\" ({detail}). Choose the folder again in the vault settings.'**
  String vaultAccessFolderDeniedDetail({
    required String path,
    required String detail,
  });

  /// Why the selected vault cannot be opened when nothing more is known. Shown in the red box of the Vault section in Settings and on the dashboard. The sibling message with a reason is used when the storage service explains.
  ///
  /// In en, this message translates to:
  /// **'This vault could not be opened.'**
  String get vaultAccessOpenFailed;

  /// Why the selected vault cannot be opened, when the storage service for a remote vault reported a reason (a bad address, rejected credentials). Shown in the red box of the Vault section in Settings and on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'This vault could not be opened: {detail}'**
  String vaultAccessOpenFailedDetail({required String detail});

  /// Banner at the top of the dashboard, shown once after the file that lists the vaults was damaged. FlatPlan set it aside under a new name and made a fresh list; the period files are not touched.
  ///
  /// In en, this message translates to:
  /// **'Your vault list could not be read. It was moved to {file} and a fresh list was created. Your period files are untouched.'**
  String vaultBannerBrokenRegistry({required String file});

  /// Button of the banner that reports a damaged vault list; it hides the banner.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get vaultBannerDismiss;

  /// Second sentence of the dashboard banner that says the open remote vault's sync needs the user, after the sentence naming the problem: how many edits are not yet sent. The number decides the plural: 1 change, 2 changes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} change is waiting to sync.} other{{count} changes are waiting to sync.}}'**
  String vaultBannerPending({required int count});

  /// Button of the dashboard banner that says the open remote vault's sync needs the user; it opens the vault's edit page, where the token or certificate can be replaced.
  ///
  /// In en, this message translates to:
  /// **'Open vault settings'**
  String get vaultBannerOpenSettings;

  /// Title of the dialog that asks the user to confirm forgetting a vault, from the list of vaults or the vault's edit page.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\"?'**
  String vaultRemoveTitle({required String name});

  /// Text of the dialog that asks the user to confirm forgetting a vault: the vault leaves FlatPlan's list, but the period files in the folder or the repository stay where they are.
  ///
  /// In en, this message translates to:
  /// **'FlatPlan will forget this vault. Your files are not deleted.'**
  String get vaultRemoveBody;

  /// Label of the button that confirms the dialog that forgets a vault.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get vaultRemoveConfirm;

  /// Message at the bottom of the screen when forgetting a vault failed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove \"{name}\": {detail}'**
  String vaultRemoveFailed({required String name, required String detail});

  /// Label of the action that starts forgetting a vault: the Remove item in a vault's menu in the list of vaults and the Remove button in the header of a vault's edit page. Both open the dialog that asks to confirm, whose own button is the confirm label.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get vaultRemoveAction;

  /// Headline of the page that lists every vault (Settings → Manage vaults).
  ///
  /// In en, this message translates to:
  /// **'Vaults'**
  String get vaultListTitle;

  /// Label of the button, at the top of the list of vaults, that opens the page for creating a vault.
  ///
  /// In en, this message translates to:
  /// **'New vault'**
  String get vaultListNewVault;

  /// Small chip beside the name of the vault in the list of vaults that is open right now.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get vaultListCurrent;

  /// Small chip, in the error colour, beside the name of the open vault in the list of vaults when that vault cannot be opened. The reason is shown in Settings.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get vaultListNeedsAttention;

  /// Label of the button on the open remote vault's card in the list of vaults that starts a sync right away instead of waiting for the next automatic one.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get vaultListSyncNow;

  /// Label of the Edit item in a vault's menu in the list of vaults; it opens the vault's edit page.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get vaultListEdit;

  /// Name of the kind of vault that keeps its period files in a folder on this device. It is a choice in the list of kinds when a vault is created.
  ///
  /// In en, this message translates to:
  /// **'Local folder'**
  String get vaultKindLocal;

  /// Name of the kind of a remote vault that was made for a storage service this version of FlatPlan does not know (for example by a newer version). Settings uses it to name the vault's location ("Unsupported (teleport) vault").
  ///
  /// In en, this message translates to:
  /// **'Unsupported ({kind})'**
  String vaultKindUnsupported({required String kind});

  /// Notice, in the error colour, under a remote vault in the list of vaults when the access token's expiry date has passed. The vault can no longer sync until the token is replaced.
  ///
  /// In en, this message translates to:
  /// **'Token expired on {date}'**
  String vaultKindTokenExpired({required String date});

  /// Notice, in the error colour, under a remote vault in the list of vaults when the access token's last day is today.
  ///
  /// In en, this message translates to:
  /// **'Token expires today'**
  String get vaultKindTokenExpiresToday;

  /// Notice, in the error colour, under a remote vault in the list of vaults when the access token's last day is tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Token expires tomorrow'**
  String get vaultKindTokenExpiresTomorrow;

  /// Notice, in the error colour, under a remote vault in the list of vaults when the access token expires within the next two weeks, but not today or tomorrow. The number decides the plural; the English text never shows 1, but other languages may need the singular form.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Token expires in {days} day} other{Token expires in {days} days}}'**
  String vaultKindTokenExpiresInDays({required int days});

  /// Notice, in the normal text colour, under a remote vault in the list of vaults when the access token expires more than two weeks from now.
  ///
  /// In en, this message translates to:
  /// **'Token expires on {date}'**
  String vaultKindTokenExpiresOn({required String date});

  /// Headline of the page for creating a vault.
  ///
  /// In en, this message translates to:
  /// **'New vault'**
  String get vaultFormTitleNew;

  /// Headline of the page for editing an existing vault.
  ///
  /// In en, this message translates to:
  /// **'Edit vault'**
  String get vaultFormTitleEdit;

  /// Shown in place of a vault's edit page when the vault was removed while the page was open or its address is out of date.
  ///
  /// In en, this message translates to:
  /// **'This vault no longer exists.'**
  String get vaultFormMissing;

  /// Shown in place of the edit form of a remote vault that was made for a storage service this version of FlatPlan does not know (for example by a newer version). It tells the user to update the app; the vault itself is left untouched.
  ///
  /// In en, this message translates to:
  /// **'This vault type is not supported in this version. Update FlatPlan to open it.'**
  String get vaultFormUnsupported;

  /// Title of the system's folder-picker window that opens from the Choose folder button of the form of a vault in a folder on this device.
  ///
  /// In en, this message translates to:
  /// **'Select vault folder'**
  String get vaultFormSelectFolder;

  /// Shown in the folder box of the form of a vault in a folder on this device (desktop) while no folder is chosen: the vault's files then live in FlatPlan's own private area.
  ///
  /// In en, this message translates to:
  /// **'Stored inside the app until you choose a folder.'**
  String get vaultFormFolderDefault;

  /// Label of the button, beside the folder box of the form of a vault in a folder on this device (desktop), that opens the system's folder picker. The ellipsis tells that it opens another window.
  ///
  /// In en, this message translates to:
  /// **'Choose folder…'**
  String get vaultFormChooseFolder;

  /// Shown in place of the folder box in the form of a vault on a device that cannot pick a folder (a phone or tablet): the vault's files live in FlatPlan's own private area.
  ///
  /// In en, this message translates to:
  /// **'This vault is stored inside the app on this device.'**
  String get vaultFormStoredOnDevice;

  /// Error under the Gitea / Forgejo connect form when Connect is pressed with the server address field empty.
  ///
  /// In en, this message translates to:
  /// **'Enter the server address first.'**
  String get connectAddressMissing;

  /// Error under a remote vault's connect form (Gitea / Forgejo, GitHub) when Connect is pressed with the access token field empty.
  ///
  /// In en, this message translates to:
  /// **'Enter an access token first.'**
  String get connectTokenMissing;

  /// Error under a remote vault's connect form, or in the folder line, when the server refused the access token the user typed.
  ///
  /// In en, this message translates to:
  /// **'{provider, select, gitlab{GitLab rejected this token. Check it and try again.} github{GitHub rejected this token. Check it and try again.} other{The server rejected this token. Check it and try again.}}'**
  String connectTokenRejected({required String provider});

  /// Error under a remote vault's connect form after picking a repository the account may read but not write to. "Push" is the git word for sending changes to the server.
  ///
  /// In en, this message translates to:
  /// **'You can read this repository but not push to it.'**
  String get connectCannotPush;

  /// Error under a remote vault's connect form after picking a repository that its owner archived, which a server never accepts changes to. "Pushed" is the git word for sending changes to the server.
  ///
  /// In en, this message translates to:
  /// **'This repository is archived, so nothing can be pushed to it.'**
  String get connectRepositoryArchived;

  /// Error under a remote vault's connect form when a test showed that the access token may read the repository but not write to it. The permission names ("Contents", "Repository", "Read and write") are the labels on the server's own token page: keep them as written.
  ///
  /// In en, this message translates to:
  /// **'{provider, select, github{This token can read but not write. Create a token with Contents: Read and write.} other{This token can read but not write. Create a token with Repository: Read and Write.}}'**
  String connectTokenReadOnly({required String provider});

  /// Error under the GitHub connect form when the token is a classic token without the "repo" scope. "Classic" and "fine-grained" are the names GitHub gives the two kinds of token. The button below it is the one that opens GitHub's token page.
  ///
  /// In en, this message translates to:
  /// **'This classic token cannot reach private repositories. Create a fine-grained token with the button below.'**
  String get connectClassicTokenWithoutRepo;

  /// Error under the GitLab connect form when the token is a legacy token without the "api" scope. "api" is the scope's name on GitLab's token page: keep it as written, in quotes. The permissions are listed below the error.
  ///
  /// In en, this message translates to:
  /// **'This legacy token needs the \"api\" scope. Create a new token with that scope, or a fine-grained token with the permissions listed below.'**
  String get connectLegacyTokenWithoutApi;

  /// Error under the Gitea / Forgejo connect form when the address answers, but not as a Gitea or Forgejo server. Gitea and Forgejo are product names. API is the interface the app talks to.
  ///
  /// In en, this message translates to:
  /// **'No Gitea or Forgejo API found at {address}. Check the address.'**
  String connectNoGiteaApi({required String address});

  /// Error under the Gitea / Forgejo connect form when the typed address redirects to another one, which is the one to type.
  ///
  /// In en, this message translates to:
  /// **'The server redirects to {server}. Use that address instead.'**
  String connectServerRedirects({required String server});

  /// Error under the Gitea / Forgejo connect form when the server is too old. Gitea and Forgejo are product names; FlatPlan is the app's name: keep all three as written. The text reads "1.20" for the oldest release.
  ///
  /// In en, this message translates to:
  /// **'This server runs version {version}; FlatPlan needs Gitea or Forgejo 1.{minimumMinor} or newer.'**
  String connectServerTooOld({
    required String version,
    required int minimumMinor,
  });

  /// Error under the Connect button or the Folder field of a remote vault's form. The server asked to come back later (an HTTP 502, 503 or 504 answer, or 429 for "too many requests"). The wizard does not retry on its own: the person tries again.
  ///
  /// In en, this message translates to:
  /// **'{host} answered {status}. Try again in a moment.'**
  String connectRemoteBusy({required String host, required int status});

  /// Error under the Connect button or the Folder field of a remote vault's form. GitHub's rate limit was reached. The wizard does not retry on its own: the person tries again. FlatPlan is the app's name: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'GitHub asked FlatPlan to slow down. Try again in a moment.'**
  String get connectRemoteRateLimited;

  /// Error under a remote vault's connect form for a failure the app has no wording for.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error: {detail}'**
  String connectUnexpected({required String detail});

  /// Line under the Folder field of a remote vault's connect form while the app looks at the folder on the server.
  ///
  /// In en, this message translates to:
  /// **'Checking folder…'**
  String get connectFolderChecking;

  /// Line under the Folder field of a remote vault's connect form when the folder holds period files (one file per budget period). The number decides the plural: 1 file, 2 files.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} period file found} other{{count} period files found}}'**
  String connectFolderPeriodFiles({required int count});

  /// Line under the Folder field of a remote vault's connect form when the folder exists but holds no period files. They are created the first time the vault syncs.
  ///
  /// In en, this message translates to:
  /// **'No period files here yet, they will be created on first sync'**
  String get connectFolderEmpty;

  /// Line under the Folder field of a remote vault's connect form when the folder does not exist on the server. It is created the first time the vault syncs.
  ///
  /// In en, this message translates to:
  /// **'Folder not found, it will be created on first sync'**
  String get connectFolderMissing;

  /// Line under the Folder field of a remote vault's connect form when the chosen repository has no commit yet. The branch is created the first time the vault syncs.
  ///
  /// In en, this message translates to:
  /// **'New repository, the branch will be created on first sync'**
  String get connectFolderNewRepository;

  /// Line under the Folder field of a remote vault's connect form when the folder could not be read and no reason is known.
  ///
  /// In en, this message translates to:
  /// **'Could not read the folder'**
  String get connectFolderUnreadable;

  /// Hint under the repository field of the GitHub connect form. A public repository is not in the list of the token's own repositories, so it is typed or pasted as owner/repo (for example alice/budget): keep "owner/repo" as written.
  ///
  /// In en, this message translates to:
  /// **'Public repository? Paste owner/repo.'**
  String get connectListHintPublicRepository;

  /// Hint under the repository field of the GitHub connect form when the token was given no private repository, so the list is empty. "Repository access" is the label of that choice on GitHub's token page: keep it as written. owner/repo is how a repository is typed, for example alice/budget: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'This token has no private repositories. Pick one under Repository access when creating the token, or paste owner/repo.'**
  String get connectListHintNoPrivateRepositories;

  /// Label of the button next to the access token field in the GitLab, Gitea / Forgejo and GitHub vault forms. It checks the token against the server and moves the form to the next step.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get remoteFormConnect;

  /// Line in the edit form of a remote vault (GitLab, Gitea / Forgejo, GitHub) saying that its access token is already saved on this device. The "Replace token" button sits next to it.
  ///
  /// In en, this message translates to:
  /// **'Token stored'**
  String get remoteFormTokenStored;

  /// Label of the button next to "Token stored" in the edit form of a remote vault. It shows the access token field, so the user can enter a new token.
  ///
  /// In en, this message translates to:
  /// **'Replace token'**
  String get remoteFormReplaceToken;

  /// Line under the access token field of the GitLab vault form once the server accepted the token. The Gitea / Forgejo form shows it only when it could not tell which server answered; otherwise it shows "Connected to {server}" instead.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get remoteFormConnected;

  /// The last part of the one-line summary the wizard shows for its finished first step. The app puts the server's host name and a " · " separator in front of it, for example "gitlab.com · Token verified"; the Gitea / Forgejo form also puts the server's name and version first, for example "Forgejo 7.0 · git.example.org · Token verified".
  ///
  /// In en, this message translates to:
  /// **'Token verified'**
  String get remoteFormTokenVerified;

  /// Helper text under the server address field of the GitLab (self-hosted) and Gitea / Forgejo vault forms. An address starting with http:// instead of https:// is accepted for a server on the user's own network. Keep "http://" as written.
  ///
  /// In en, this message translates to:
  /// **'http:// is allowed for internal servers.'**
  String get remoteFormHttpAllowed;

  /// Title of the help that opens under the access token field of the GitLab and Gitea / Forgejo vault forms. The help explains where the server's token page is and what the token needs.
  ///
  /// In en, this message translates to:
  /// **'How to create a token'**
  String get remoteFormTokenHelpTitle;

  /// Label of the first of the three steps shown above the wizard of a remote vault (GitLab, Gitea / Forgejo, GitHub): the user enters an access token. Short, because the three labels share one row.
  ///
  /// In en, this message translates to:
  /// **'Token'**
  String get remoteFormStepToken;

  /// Label of the second of the three steps shown above the wizard of a remote vault: the user picks the git repository that holds the vault. Short, because the three labels share one row.
  ///
  /// In en, this message translates to:
  /// **'Repository'**
  String get remoteFormStepRepository;

  /// Label of the third of the three steps shown above the wizard of a remote vault: the user picks the branch and the folder inside the repository, and names the vault. Short, because the three labels share one row.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get remoteFormStepLocation;

  /// Heading in the edit form of a remote vault, above the line that says where the vault lives (the server, the repository and the folder).
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get remoteFormLocation;

  /// Hint under the location line in the edit form of a remote vault. The repository and folder of an existing vault cannot be changed.
  ///
  /// In en, this message translates to:
  /// **'To use a different repository or folder, create a new vault.'**
  String get remoteFormChangeLocationHint;

  /// Heading in the edit form of a self-hosted remote vault, above the fingerprint of the server certificate the user chose to trust.
  ///
  /// In en, this message translates to:
  /// **'Trusted certificate'**
  String get remoteFormTrustedCertificate;

  /// Label of the button under the trusted certificate in the edit form of a remote vault. It fetches the certificate the server presents now and asks whether to trust it, for a server whose certificate has changed.
  ///
  /// In en, this message translates to:
  /// **'Trust again'**
  String get remoteFormTrustAgain;

  /// Label of the dropdown that picks the git branch of the repository, in the wizard of a remote vault. A branch is a line of work inside a git repository.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get remoteFormBranch;

  /// Helper text under the Branch dropdown in the wizards of the Gitea / Forgejo and GitHub vaults when the repository is still empty, so the branch shown does not exist yet. The branch is created the first time the vault syncs.
  ///
  /// In en, this message translates to:
  /// **'Will be created on first sync'**
  String get remoteFormBranchWillBeCreated;

  /// Label of the field that picks the git repository that holds the vault, in the wizards of the Gitea / Forgejo and GitHub vaults (the GitLab wizard calls it Project). The user types in it to search or filter the list under it.
  ///
  /// In en, this message translates to:
  /// **'Repository'**
  String get remoteFormRepository;

  /// Label of the field that names the folder inside the repository that holds the vault's period files, in the wizard of a remote vault.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get remoteFormFolder;

  /// Helper text under the Folder field of a remote vault's wizard until the app has looked at the folder; the result of that look then replaces it. Leaving the field empty means the vault's files sit at the top level of the repository.
  ///
  /// In en, this message translates to:
  /// **'Empty means the repository root.'**
  String get remoteFormFolderHelper;

  /// Label of the field that holds the vault's name, in every vault form: the form of a vault in a folder on this device and the forms of the remote vaults (GitLab, Gitea / Forgejo, GitHub).
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get vaultFormName;

  /// Error under the Name field of every vault form, local and remote, when the user saves with the name left empty.
  ///
  /// In en, this message translates to:
  /// **'Give the vault a name.'**
  String get vaultFormNameRequired;

  /// Label of the button that saves a new vault: at the bottom of the form of a vault in a folder on this device and at the end of the wizard of a remote vault. In the edit form of a vault the same button reads "Save".
  ///
  /// In en, this message translates to:
  /// **'Create vault'**
  String get vaultFormCreateVault;

  /// Label of the button that returns the wizard of a remote vault to its previous step.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get remoteFormBack;

  /// Message in the snack bar at the bottom of the screen when saving a vault failed, in every vault form: the form of a vault in a folder on this device and the forms of the remote vaults (GitLab, Gitea / Forgejo, GitHub).
  ///
  /// In en, this message translates to:
  /// **'Could not save the vault: {detail}'**
  String vaultFormSaveFailed({required String detail});

  /// Error above the access token field in the edit form of a remote vault (GitLab, Gitea / Forgejo, GitHub) when the token saved on this device could not be read from the system's keychain. The field then accepts a new token.
  ///
  /// In en, this message translates to:
  /// **'Could not read the stored token: {detail}'**
  String remoteFormStoredTokenUnreadable({required String detail});

  /// Title of the dialog that asks whether to trust a server's TLS certificate, which the system does not accept. A certificate proves a server's identity. The dialog opens in the GitLab and Gitea / Forgejo vault forms.
  ///
  /// In en, this message translates to:
  /// **'Trust this certificate?'**
  String get remoteFormTrustTitle;

  /// First line of the dialog that asks whether to trust a server's TLS certificate. It says which server presented the certificate that the system does not accept, for example because a self-hosted server signed it itself.
  ///
  /// In en, this message translates to:
  /// **'{host} presented a certificate your system does not trust.'**
  String remoteFormTrustIntro({required String host});

  /// Line in the certificate dialog that names the party the certificate was issued to, as the certificate states it. "Subject" is the certificate's own field name.
  ///
  /// In en, this message translates to:
  /// **'Subject: {subject}'**
  String remoteFormTrustSubject({required String subject});

  /// Line in the certificate dialog that shows the certificate's fingerprint, a hash that identifies it, in monospace type. Keep "SHA-256", the name of the hash, as written.
  ///
  /// In en, this message translates to:
  /// **'SHA-256: {fingerprint}'**
  String remoteFormTrustFingerprint({required String fingerprint});

  /// Last paragraph of the certificate dialog. If the user trusts the certificate, the app accepts exactly this one for the vault and no other, and asks the user to check the fingerprint above against the server's own.
  ///
  /// In en, this message translates to:
  /// **'Only this exact certificate will be accepted. Compare the fingerprint with your server before trusting it.'**
  String get remoteFormTrustWarning;

  /// Label of the button in the certificate dialog that accepts the server's certificate for the vault. The other button, "Cancel", closes the dialog without trusting it.
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get remoteFormTrustConfirm;

  /// Label of the checkbox in the GitLab vault form that switches from gitlab.com to a GitLab server the user runs themselves. Checking it shows the Instance URL field.
  ///
  /// In en, this message translates to:
  /// **'Self-hosted instance'**
  String get gitlabFormSelfHosted;

  /// Label of the field in the GitLab vault form that takes the web address of the user's own GitLab server. The instance is the GitLab installation.
  ///
  /// In en, this message translates to:
  /// **'Instance URL'**
  String get gitlabFormInstanceUrl;

  /// Label of the search field in the GitLab vault wizard that picks the project, GitLab's name for a git repository, that holds the vault.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get gitlabFormProject;

  /// Hint inside the Project search field of the GitLab vault wizard. A project is also found by pasting its path, as group/repo (for example alice/budget): keep "group/repo" as written.
  ///
  /// In en, this message translates to:
  /// **'Type to search, or paste group/repo'**
  String get gitlabFormProjectHint;

  /// Hint under the project list of the GitLab vault wizard when the token may not fetch project logos. "Avatar: Read" is the permission's name on GitLab's token page: keep it as written. The initials are the first letter of each project's name, shown in place of its logo.
  ///
  /// In en, this message translates to:
  /// **'Project logos need the Avatar: Read permission on the token; initials are shown instead.'**
  String get gitlabFormAvatarsForbidden;

  /// Heading in the token help of the GitLab vault form, above the steps for the newer kind of token. "Fine-grained token" is the name GitLab gives it: keep it as written and translate only "recommended".
  ///
  /// In en, this message translates to:
  /// **'Fine-grained token (recommended)'**
  String get gitlabFormFineGrainedTitle;

  /// Steps in the token help of the GitLab vault form for creating a fine-grained token. The menu names ("User settings", "Access", "Personal access tokens", "Generate token", "Fine-grained", "Group and project access", "User") and the permission names ("Project: Read", "Branch: Read", "Repository: Read", "Commit: Create", "Avatar: Read") are the labels on GitLab's own pages: keep them as written. A tier is a GitLab plan (Free, Premium, Ultimate).
  ///
  /// In en, this message translates to:
  /// **'User settings → Access → Personal access tokens → Generate token → Fine-grained. Under \"Group and project access\" pick the vault repository, then grant Project: Read, Branch: Read, Repository: Read and Commit: Create; add Avatar: Read to see project logos. Under the User tab grant Project: Read. Available on every tier from GitLab 19.2.'**
  String get gitlabFormFineGrainedHelp;

  /// Heading in the token help of the GitLab vault form, above the notes on the older kind of token, which is the only kind an old GitLab server accepts. "Legacy token" is the entry in GitLab's own "Generate token" menu: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'Legacy token'**
  String get gitlabFormLegacyTitle;

  /// Notes in the token help of the GitLab vault form on the legacy token. "Legacy" is GitLab's own name for this kind of token: keep the word, as with "fine-grained". "api" is the scope's name on GitLab's token page: keep it as written, in quotes. A scope is the permission set a token carries. An instance is a GitLab installation, an admin its administrator.
  ///
  /// In en, this message translates to:
  /// **'Scope \"api\". Needed on instances older than GitLab 18.10. Admins can block legacy tokens after a date they set; GitLab then answers with the fine-grained permissions to use instead.'**
  String get gitlabFormLegacyHelp;

  /// Label of the field in the Gitea / Forgejo vault form that takes the web address of the user's own Gitea or Forgejo server.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get giteaFormServerUrl;

  /// Label of the field in the Gitea / Forgejo vault form that takes the access token the user created on their server. The token is hidden as it is typed.
  ///
  /// In en, this message translates to:
  /// **'Access token'**
  String get giteaFormToken;

  /// Line under the access token field of the Gitea / Forgejo vault form once the server accepted the token. It names the server by the product and version it reported. When the form could not tell which server answered, it shows "Connected" instead.
  ///
  /// In en, this message translates to:
  /// **'Connected to {server}'**
  String giteaFormConnectedTo({required String server});

  /// Hint inside the Repository search field of the Gitea / Forgejo vault wizard. A repository is also found by pasting its path, as owner/repo (for example alice/budget): keep "owner/repo" as written.
  ///
  /// In en, this message translates to:
  /// **'Type to search, or paste owner/repo'**
  String get giteaFormRepositoryHint;

  /// Hint under the repository list of the Gitea / Forgejo vault wizard, for a repository that belongs to someone else and is public, so it is not in the list. Keep "owner/repo" as written: it is the repository's path, for example alice/budget.
  ///
  /// In en, this message translates to:
  /// **'Public repository? Type its name or paste owner/repo.'**
  String get giteaFormPublicRepositoryHint;

  /// Steps in the token help of the Gitea / Forgejo vault form for creating the access token on the user's server. The page and setting names ("User settings", "Applications", "Repository and organization access", "All", "repository") are the labels on the server's own pages: keep them as written, in quotes. The labels of the token page's buttons differ between Gitea and Forgejo and between versions, so the text does not quote them.
  ///
  /// In en, this message translates to:
  /// **'In User settings → Applications, generate a new token. Give it a name, set \"Repository and organization access\" to \"All\" (or, where the server offers it, the repositories the vault needs), and set the \"repository\" permission to read and write. Nothing else is needed. The token is shown once; copy it before leaving the page.'**
  String get giteaFormTokenHelp;

  /// Label of the button under the access token field of the GitHub vault form. It opens GitHub's page for creating a fine-grained token in the browser, with the permissions the vault needs filled in. "GitHub" is a brand name.
  ///
  /// In en, this message translates to:
  /// **'Create a token on GitHub'**
  String get githubFormCreateToken;

  /// Line under the access token field of the GitHub vault form once GitHub accepted the token, and the one-line summary that replaces the token step once the wizard has moved on. "GitHub" is a brand name.
  ///
  /// In en, this message translates to:
  /// **'Connected to GitHub'**
  String get githubFormConnected;

  /// Hint inside the Repository field of the GitHub vault wizard. Typing narrows the list of the user's repositories under it. A repository is also found by pasting its path, as owner/repo (for example alice/budget): keep "owner/repo" as written.
  ///
  /// In en, this message translates to:
  /// **'Filter, or paste owner/repo'**
  String get githubFormRepositoryHint;

  /// Title of the help that opens under the access token field of the GitHub vault form. The help explains which choices to make on GitHub's page for creating the token.
  ///
  /// In en, this message translates to:
  /// **'What the token needs'**
  String get githubFormTokenHelpTitle;

  /// Steps in the token help of the GitHub vault form for finishing the token on GitHub's page, which the "Create a token on GitHub" button opens. The names of the page's sections, choices and buttons ("Repository access", "Only select repositories", "Contents: Read and write", "No expiration", "Generate token") are the labels on GitHub's own page: keep them as written, in quotes. "GitHub" is a brand name.
  ///
  /// In en, this message translates to:
  /// **'Under \"Repository access\", choose \"Only select repositories\" and pick the repository for your budget. \"Contents: Read and write\" is already set. You may change the expiry, up to \"No expiration\". Press \"Generate token\" and paste the token here: GitHub shows it only once.'**
  String get githubFormTokenHelp;

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. An S3 vault's server does not know its access key ID (deleted or mistyped). S3 is a product name: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'The S3 server does not know the access key {accessKeyId}. Replace it in the vault settings.'**
  String syncProblemS3KeyUnknown({required String accessKeyId});

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. An S3 vault's secret key does not belong to its access key ID. S3 is a product name: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'The S3 server did not accept the signature of the access key {accessKeyId}: the secret key is wrong, or a proxy changes the requests. Check the key in the vault settings.'**
  String syncProblemS3SignatureMismatch({required String accessKeyId});

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The S3 server accepted the vault's access key but refused it one kind of request on its bucket. "list" is reading which files a folder holds; "other" is deleting a file.
  ///
  /// In en, this message translates to:
  /// **'{operation, select, list{The access key may not list {location}. Give it that permission, or check the key in the vault settings.} read{The access key may not read {location}. Give it that permission, or check the key in the vault settings.} write{The access key may not write {location}. Give it that permission, or check the key in the vault settings.} other{The access key may not delete {location}. Give it that permission, or check the key in the vault settings.}}'**
  String syncProblemS3AccessDenied({
    required String operation,
    required String location,
  });

  /// Sync problem, shown like syncProblemS3AccessDenied, when the server also said why, in its own words.
  ///
  /// In en, this message translates to:
  /// **'{operation, select, list{The access key may not list {location} ({detail}). Give it that permission, or check the key in the vault settings.} read{The access key may not read {location} ({detail}). Give it that permission, or check the key in the vault settings.} write{The access key may not write {location} ({detail}). Give it that permission, or check the key in the vault settings.} other{The access key may not delete {location} ({detail}). Give it that permission, or check the key in the vault settings.}}'**
  String syncProblemS3AccessDeniedDetail({
    required String operation,
    required String location,
    required String detail,
  });

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list, and in the S3 connect form. A bucket is S3's name for a storage container.
  ///
  /// In en, this message translates to:
  /// **'Bucket {bucket} was not found. It may have been deleted, or the access key cannot see it.'**
  String syncProblemS3BucketMissing({required String bucket});

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list, and in the S3 connect form. The bucket lives in another region than the one the vault was set up with; the region is part of the vault's location, which cannot be changed, hence a new vault.
  ///
  /// In en, this message translates to:
  /// **'Bucket {bucket} is in region {region}. Create a new vault with that region and its endpoint.'**
  String syncProblemS3WrongRegion({
    required String bucket,
    required String region,
  });

  /// Sync problem, shown like syncProblemS3WrongRegion, when the server redirected without naming the region.
  ///
  /// In en, this message translates to:
  /// **'The server sends bucket {bucket} to another address. Check the endpoint and region, and create a new vault with the right ones.'**
  String syncProblemS3WrongRegionUnnamed({required String bucket});

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list, and in the S3 connect form. S3 servers check the time inside every request.
  ///
  /// In en, this message translates to:
  /// **'{host} refused the request because this device\'s clock is wrong. Correct the date and time, then sync again.'**
  String syncProblemS3ClockSkewed({required String host});

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The S3 server's list of the vault's files was incomplete; syncing it could delete files that exist. FlatPlan is the app's name: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'The server listed {location} only in part, so FlatPlan will not sync it. Check the server, or use a folder with fewer files.'**
  String syncProblemS3PartialListing({required String location});

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. Every S3 vault folder holds a small marker file FlatPlan made; it is missing now, so syncing could have deleted the budget on this device. ".flatplan-vault" is a file name and FlatPlan the app's name: keep both as written.
  ///
  /// In en, this message translates to:
  /// **'The marker file .flatplan-vault is gone from {location}: the folder was emptied or replaced, a lifecycle rule expired its files, or the key now sees another bucket. FlatPlan will not sync it, so nothing is removed from this device. Turn off any lifecycle rule that expires the folder\'s files, then create a new vault for the folder.'**
  String syncProblemS3FolderMarkerMissing({required String location});

  /// Sync problem, shown like syncProblemS3FolderMarkerMissing, when the marker file is there but was made for another vault. ".flatplan-vault" is a file name and FlatPlan the app's name: keep both as written.
  ///
  /// In en, this message translates to:
  /// **'{location} now belongs to another vault: its marker file .flatplan-vault changed. FlatPlan will not sync it. Create a new vault for the folder.'**
  String syncProblemS3FolderMarkerReplaced({required String location});

  /// Sync problem, shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. A file someone else put into an S3 vault's folder is too large to be a budget file, so sync stops until it is moved. MB is megabytes.
  ///
  /// In en, this message translates to:
  /// **'{location} is {megabytes} MB, larger than any file FlatPlan writes. Move it out of the vault\'s folder.'**
  String syncProblemS3ObjectTooLarge({
    required String location,
    required int megabytes,
  });

  /// Sync problem, shown like syncProblemS3ObjectTooLarge, for a file in the vault's folder that is not text (an image, an archive).
  ///
  /// In en, this message translates to:
  /// **'{location} is not a text file, so it cannot be a budget file. Move it out of the vault\'s folder.'**
  String syncProblemS3ObjectNotText({required String location});

  /// Sync problem, and an error under the S3 connect form: the S3 server answered something that is not the listing or the result FlatPlan asked for, so reading it could make the folder look empty. A listing is the server's list of the files in the folder. Shown after "Sync failed:" in the vault list.
  ///
  /// In en, this message translates to:
  /// **'{fault, select, notAListing{The server answered with {value} instead of the folder\'s listing. Check the endpoint and addressing.} otherBucket{The server listed bucket {value} instead of this vault\'s. Check the endpoint and addressing.} otherPrefix{The server listed another folder ({value}) than the one asked for.} noTruncationFlag{The server\'s listing does not say whether more of it follows.} entryIncomplete{The server\'s listing has a file without a name, version or size.} subfolderIncomplete{The server\'s listing has a subfolder without a name.} keyOutsideFolder{The server\'s listing holds {value}, which is outside the folder.} probeObjectExists{The server says a test file with a new random name already exists, so it cannot be trusted to refuse a write over a file.} other{The server\'s answer cannot be read.}} FlatPlan does not sync with an answer it cannot trust.'**
  String syncProblemS3UnexpectedAnswer({
    required String fault,
    required String value,
  });

  /// Error under the S3 connect form when Connect is pressed with a required field empty. The field names match the form's labels: "Endpoint", "Region", "Bucket", "Access key ID", "Secret access key". "Endpoint" is the address of the S3 server, "bucket" the S3 word for the storage container, an "access key ID" and a "secret access key" the two halves of an S3 key, as the storage services name them.
  ///
  /// In en, this message translates to:
  /// **'{field, select, endpoint{Enter the endpoint first.} region{Enter the region first.} bucket{Enter the bucket name first.} accessKeyId{Enter the access key ID first.} secretAccessKey{Enter the secret access key first.} other{Fill in every field first.}}'**
  String connectS3FieldMissing({required String field});

  /// Error under the S3 connect form when a field holds something no request can carry. https://host and https://host:port are examples of the format: keep them as written. The dots in ". or .." are the folder names meaning "this folder" and "the parent folder": keep them.
  ///
  /// In en, this message translates to:
  /// **'{field, select, endpoint{Enter the endpoint as https://host or https://host:port, with nothing after it.} region{A region has only letters, digits, dots, dashes and underscores, like eu-west-3.} bucket{A bucket name has only letters, digits, dots, dashes and underscores, and is not . or .. alone.} folder{A folder name cannot be . or .. anywhere in its path.} accessKeyId{An access key ID has no spaces or slashes.} other{Check this field.}}'**
  String connectS3FieldInvalid({required String field});

  /// Error under the S3 connect form when the chosen addressing cannot reach this bucket. "Virtual-hosted style" and "path style" are the two choices of the form's Addressing field: use the same words as those labels. localhost is a host name: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, ipOrLocalhost{Virtual-hosted style puts the bucket name in front of the server\'s host name, which an IP address or localhost cannot have. Choose path style.} capitals{Virtual-hosted style puts the bucket name into a host name, which cannot hold capital letters or underscores. Choose path style.} other{With dots in the bucket name, virtual-hosted style does not match the server\'s https certificate. Choose path style.}}'**
  String connectS3VirtualHostUnsuitable({required String reason});

  /// Error under the S3 connect form when the server refused the key the user typed.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, unknownKey{The server does not know the access key ID {accessKeyId}. Check it and try again.} other{The server did not accept the signature: the secret access key does not belong to {accessKeyId}, or a proxy changes the requests. Check it and try again.}}'**
  String connectS3KeyRejected({
    required String reason,
    required String accessKeyId,
  });

  /// Error under the S3 connect form when the endpoint was typed without https:// or http://, the app tried https, and the secure connection failed. http:// is what the user types: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'A secure connection to {host} failed ({detail}). If the server does not use https, type the endpoint with http:// in front.'**
  String connectS3TlsTryHttp({required String host, required String detail});

  /// Error under the S3 connect form when a test showed that the key may list the folder but not write to it. "Object" is the S3 word for a stored file.
  ///
  /// In en, this message translates to:
  /// **'This key can read the folder but not write to it. Give it permission to write and delete objects in the folder, or use another key.'**
  String get connectS3KeyReadOnly;

  /// Same as connectS3KeyReadOnly, with the server's own message.
  ///
  /// In en, this message translates to:
  /// **'This key can read the folder but not write to it ({detail}). Give it permission to write and delete objects in the folder, or use another key.'**
  String connectS3KeyReadOnlyDetail({required String detail});

  /// Error under the S3 connect form when a test showed that the key may write objects but not delete them. .flatplan-probe is the start of a file name: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'This key can write to the folder but not delete from it, and FlatPlan needs both. The test left a file whose name starts with .flatplan-probe in the folder; FlatPlan ignores it, and you can delete it.'**
  String get connectS3KeyCannotDelete;

  /// Same as connectS3KeyCannotDelete, with the server's own message.
  ///
  /// In en, this message translates to:
  /// **'This key can write to the folder but not delete from it ({detail}), and FlatPlan needs both. The test left a file whose name starts with .flatplan-probe in the folder; FlatPlan ignores it, and you can delete it.'**
  String connectS3KeyCannotDeleteDetail({required String detail});

  /// Error under the S3 connect form when the folder holds a file named .flatplan-vault whose content is not the identifier FlatPlan writes there. .flatplan-vault is a file name: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'This folder holds a .flatplan-vault file that FlatPlan did not write (it begins with “{detail}”). Use another folder.'**
  String connectS3MarkerUnreadable({required String detail});

  /// Error under the S3 vault's settings when a replacement key sees another vault's marker file, or none, at the vault's bucket and folder: the key points at another bucket. .flatplan-vault is a file name: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'This key reaches a different folder than the vault\'s: its .flatplan-vault file is missing or belongs to another vault. Use a key for this vault\'s bucket.'**
  String get connectS3OtherVault;

  /// Error under the S3 connect form when the bucket is in another region than the one typed in the Region field. The form can still change it.
  ///
  /// In en, this message translates to:
  /// **'Bucket {bucket} is in region {region}. Enter that region, and that region\'s endpoint if the provider has one per region.'**
  String connectS3WrongRegion({required String bucket, required String region});

  /// Error under the S3 connect form when the server redirects the bucket elsewhere without naming the region.
  ///
  /// In en, this message translates to:
  /// **'The server sends bucket {bucket} to another address. Check the endpoint and the region.'**
  String connectS3WrongRegionUnnamed({required String bucket});

  /// The kind of vault, in the kind chooser and the vault list: a folder in a bucket on Amazon S3 or another storage service that speaks the same protocol (Cloudflare R2, Backblaze B2, a server of one's own). S3 is a product name: keep it as written.
  ///
  /// In en, this message translates to:
  /// **'S3-compatible storage'**
  String get vaultKindS3;

  /// Label of the S3 form's field for the address of the storage service, such as https://s3.eu-central-1.amazonaws.com. "Endpoint" is the word the storage services use for it.
  ///
  /// In en, this message translates to:
  /// **'Endpoint'**
  String get s3FormEndpoint;

  /// Label of the S3 form's field for the storage region, such as eu-central-1, as the storage services call it.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get s3FormRegion;

  /// Label of the S3 form's choice of how the bucket appears in each request's address: after the endpoint, or in front of its host name.
  ///
  /// In en, this message translates to:
  /// **'Addressing'**
  String get s3FormAddressing;

  /// One choice of the S3 form's Addressing field: the bucket name follows the endpoint in the address. "endpoint/bucket" shows the shape: translate the two words, keep the slash.
  ///
  /// In en, this message translates to:
  /// **'Path style (endpoint/bucket)'**
  String get s3FormAddressingPath;

  /// One choice of the S3 form's Addressing field: the bucket name comes in front of the endpoint's host name. "bucket.endpoint" shows the shape: translate the two words, keep the dot.
  ///
  /// In en, this message translates to:
  /// **'Virtual-hosted style (bucket.endpoint)'**
  String get s3FormAddressingVirtualHost;

  /// Label of the S3 form's field for the bucket name: the storage container a vault's folder is in, as the storage services call it.
  ///
  /// In en, this message translates to:
  /// **'Bucket'**
  String get s3FormBucket;

  /// Helper under the S3 form's Folder field: an empty folder keeps the vault's files at the top of the bucket.
  ///
  /// In en, this message translates to:
  /// **'Empty means the whole bucket.'**
  String get s3FormFolderHelper;

  /// Label of the S3 form's field for the public half of an S3 key, as the storage services name it.
  ///
  /// In en, this message translates to:
  /// **'Access key ID'**
  String get s3FormAccessKeyId;

  /// Label of the S3 form's field for the secret half of an S3 key, as the storage services name it. The app keeps it in the system's keychain.
  ///
  /// In en, this message translates to:
  /// **'Secret access key'**
  String get s3FormSecretAccessKey;

  /// Title of the S3 form's expandable help about the endpoint, the region and the key on each storage service.
  ///
  /// In en, this message translates to:
  /// **'Where to find these'**
  String get s3FormHelpTitle;

  /// Help paragraph of the S3 form. IAM, s3:ListBucket, s3:GetObject, s3:PutObject and s3:DeleteObject are names on Amazon's own pages: keep them as written. The address is an example: keep it.
  ///
  /// In en, this message translates to:
  /// **'Amazon S3: the endpoint of the bucket\'s region, such as https://s3.eu-central-1.amazonaws.com. Use an IAM user\'s access key whose policy allows s3:ListBucket on the bucket for the prefix of the folder, and s3:GetObject, s3:PutObject and s3:DeleteObject on the folder\'s objects. Nothing else is needed.'**
  String get s3FormHelpAws;

  /// Help paragraph of the S3 form. "auto" is what the user types: keep it. "Object Read & Write" is the label on Cloudflare's own page: keep it as written. Translate "account ID" inside the address.
  ///
  /// In en, this message translates to:
  /// **'Cloudflare R2: the endpoint is https://<account ID>.r2.cloudflarestorage.com and the region is auto. Create an R2 API token with Object Read & Write, limited to the bucket.'**
  String get s3FormHelpR2;

  /// Help paragraph of the S3 form. Translate "region" inside the address.
  ///
  /// In en, this message translates to:
  /// **'Backblaze B2: the endpoint is https://s3.<region>.backblazeb2.com, as the bucket\'s page shows it. Create an application key limited to the bucket. B2 keeps every overwritten version of a file until a lifecycle rule removes them.'**
  String get s3FormHelpB2;

  /// Help paragraph of the S3 form. Garage, SeaweedFS and MinIO are product names: keep them as written. "Path style" is one choice of the form's Addressing field: use the same words.
  ///
  /// In en, this message translates to:
  /// **'Garage, SeaweedFS, MinIO and other servers of your own: usually path style, and the region the server is set up with.'**
  String get s3FormHelpSelfHosted;

  /// Help paragraph of the S3 form. A lifecycle rule is a storage service setting that deletes files after some time.
  ///
  /// In en, this message translates to:
  /// **'Never let a lifecycle rule expire the folder\'s files: it would delete budget files on every device, and FlatPlan notices only once the marker file .flatplan-vault is gone.'**
  String get s3FormHelpLifecycle;

  /// Line under the S3 form's folder check once connected: files in the folder that are not period files, which the vault will still copy to every device.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{The folder also holds {count} other file, which will be synced too.} other{The folder also holds {count} other files, which will be synced too.}}'**
  String s3FormOtherFiles({required int count});

  /// Notice under an S3 vault in the vault list, and line on the S3 form before Create, when the server does not support the checks that stop two devices from overwriting each other's changes made in the same second.
  ///
  /// In en, this message translates to:
  /// **'This server does not check for changes made at the same moment. Avoid editing the same period on two devices at once.'**
  String get s3ConditionsUnchecked;

  /// Line on an S3 vault's settings: its secret access key is in the system's keychain.
  ///
  /// In en, this message translates to:
  /// **'Key stored'**
  String get s3FormKeyStored;

  /// Button on an S3 vault's settings that shows the fields for a new access key ID and secret access key.
  ///
  /// In en, this message translates to:
  /// **'Replace key'**
  String get s3FormReplaceKey;

  /// Hint under the read-only location of an S3 vault's settings.
  ///
  /// In en, this message translates to:
  /// **'To use a different bucket or folder, create a new vault.'**
  String get s3FormChangeLocationHint;

  /// Second line of an S3 vault's read-only location in its settings. "path style" and "virtual-hosted style" are the choices of the form's Addressing field: use the same words.
  ///
  /// In en, this message translates to:
  /// **'Region {region} · {addressing, select, path{path style} other{virtual-hosted style}}'**
  String s3FormLocationDetail({
    required String region,
    required String addressing,
  });

  /// Error on an S3 vault's settings when the system keychain could not give back the secret access key.
  ///
  /// In en, this message translates to:
  /// **'Could not read the stored key: {detail}'**
  String s3FormStoredKeyUnreadable({required String detail});

  /// Spoken description of a step in the row of numbered steps above a wizard, which screen readers read aloud. It is not shown on screen.
  ///
  /// In en, this message translates to:
  /// **'Step {number} of {count}: {label}'**
  String wizardStepOf({
    required int number,
    required int count,
    required String label,
  });

  /// Sync problem of a WebDAV vault (a folder on Nextcloud, ownCloud, a NAS or another WebDAV server), shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The server answered 401: the user name or app password is wrong or was revoked. "App password" is the password Nextcloud creates for one app (Personal settings → Security).
  ///
  /// In en, this message translates to:
  /// **'The server rejected the user name or app password. Replace them in the vault settings.'**
  String get syncProblemWebDavAuthRejected;

  /// Sync problem of a WebDAV vault (a folder on Nextcloud, ownCloud, a NAS or another WebDAV server), shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The vault's folder is gone from the server. It can be a disk of the server that is not mounted right now.
  ///
  /// In en, this message translates to:
  /// **'The folder {folder} is not on the server. If it is on a disk that is not mounted, mount the disk.'**
  String syncProblemWebDavFolderMissing({required String folder});

  /// Sync problem of a WebDAV vault (a folder on Nextcloud, ownCloud, a NAS or another WebDAV server), shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. Every WebDAV vault folder holds a small hidden marker file that FlatPlan made when the vault was created. The folder answers but the marker is gone, so it may not be the vault's folder any more (an empty mount point, a folder deleted and made again). FlatPlan syncs nothing until it is back, or until the user chooses "Use this folder for this vault" in the vault's settings. Removing the vault would lose the changes made since sync stopped.
  ///
  /// In en, this message translates to:
  /// **'The folder no longer holds this vault\'s marker file {marker}. If the folder is on a disk that is not mounted, mount the disk. Otherwise, open the vault\'s settings and check the folder; do not remove the vault, it holds the changes not yet synced.'**
  String syncProblemWebDavMarkerMissing({required String marker});

  /// Sync problem of a WebDAV vault (a folder on Nextcloud, ownCloud, a NAS or another WebDAV server), shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The server listed a file without its version tag ("ETag" is the protocol's word; keep it in parentheses, untranslated).
  ///
  /// In en, this message translates to:
  /// **'The server gave no version (ETag) for {name}, so FlatPlan cannot sync it safely.'**
  String syncProblemWebDavVersionMissing({required String name});

  /// Sync problem of a WebDAV vault (a folder on Nextcloud, ownCloud, a NAS or another WebDAV server), shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. A file in the vault folder that FlatPlan cannot sync. notText: its content is not text (a photo, say). tooLarge: it is larger than 4 megabytes. other: its name has a character FlatPlan's files cannot have (a backslash).
  ///
  /// In en, this message translates to:
  /// **'{reason, select, notText{{name} is not a text file. Move it out of the vault folder.} tooLarge{{name} is larger than 4 MB. Move it out of the vault folder.} other{FlatPlan cannot store a file named {name}. Rename it on the server.}}'**
  String syncProblemWebDavFileUnusable({
    required String reason,
    required String name,
  });

  /// Sync problem of a WebDAV vault (a folder on Nextcloud, ownCloud, a NAS or another WebDAV server), shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The server let FlatPlan read the folder but refused to write or delete a file.
  ///
  /// In en, this message translates to:
  /// **'The server refused to change files in this folder (HTTP {status}). Check that the account may write there.'**
  String syncProblemWebDavWriteRefused({required int status});

  /// Sync problem of a WebDAV vault (a folder on Nextcloud, ownCloud, a NAS or another WebDAV server), shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The server answered 507 Insufficient Storage: the account's quota or the disk is full.
  ///
  /// In en, this message translates to:
  /// **'The server has no space left for this folder.'**
  String get syncProblemWebDavStorageFull;

  /// Error under the sign-in fields of the WebDAV vault form. Connect was pressed with the folder address field empty.
  ///
  /// In en, this message translates to:
  /// **'Enter the folder address first.'**
  String get connectWebDavAddressMissing;

  /// Error under the sign-in fields of the WebDAV vault form. Connect was pressed with the user name field empty.
  ///
  /// In en, this message translates to:
  /// **'Enter the user name.'**
  String get connectWebDavUserMissing;

  /// Error under the sign-in fields of the WebDAV vault form. Connect was pressed with the app password field empty.
  ///
  /// In en, this message translates to:
  /// **'Enter the app password.'**
  String get connectWebDavPasswordMissing;

  /// Error under the sign-in fields of the WebDAV vault form. The address field holds something that is not a web address. "https://" is typed as is.
  ///
  /// In en, this message translates to:
  /// **'This is not a folder address. Start it with https:// and the server\'s name.'**
  String get connectWebDavAddressInvalid;

  /// Error under the sign-in fields of the WebDAV vault form. The server answered 401.
  ///
  /// In en, this message translates to:
  /// **'The server rejected this user name or app password. Check them and try again.'**
  String get connectWebDavCredentialsRejected;

  /// Error under the sign-in fields of the WebDAV vault form. The address answers, but not as a WebDAV folder (a web page, say). "WebDAV" is the protocol's name.
  ///
  /// In en, this message translates to:
  /// **'No WebDAV folder answers at {address}. Check the address.'**
  String connectWebDavNotWebDav({required String address});

  /// Error under the sign-in fields of the WebDAV vault form. The server sends the app on to another address. When it is on the same server, a "Use this address" button follows.
  ///
  /// In en, this message translates to:
  /// **'This address redirects to {location}.'**
  String connectWebDavRedirects({required String location});

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Button after the redirect error: connects to the address the server redirects to.
  ///
  /// In en, this message translates to:
  /// **'Use this address'**
  String get connectWebDavUseAddress;

  /// Error under the sign-in fields of the WebDAV vault form. The write test was refused: the account may only read.
  ///
  /// In en, this message translates to:
  /// **'This account can read the folder but not change files in it.'**
  String get connectWebDavReadOnly;

  /// Error under the sign-in fields of the WebDAV vault form. While connecting, FlatPlan writes two hidden test files to check that the server protects files from being overwritten by another device; the server failed one check. Each case names what it did wrong. "ETags" is the protocol's word for file versions; keep it in parentheses, untranslated. "FlatPlan cannot sync with this server safely." ends every case.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, ignoresIfNoneMatch{The server overwrites a file that already exists. FlatPlan cannot sync with this server safely.} ignoresIfMatch{The server ignores file versions when changing a file. FlatPlan cannot sync with this server safely.} hidesDotFiles{The server does not list files whose names start with a dot. FlatPlan cannot sync with this server safely.} noVersions{The server gives no file versions (ETags). FlatPlan cannot sync with this server safely.} weakVersions{The server gives only weak file versions, often because its clock is behind. FlatPlan cannot sync with this server safely.} tagsDiffer{The server gives different versions for the same file. FlatPlan cannot sync with this server safely.} other{The server refuses changes to a file at its current version. FlatPlan cannot sync with this server safely.}}'**
  String connectWebDavUnsafe({required String reason});

  /// Error under the sign-in fields of the WebDAV vault form. "Create folder" was pressed, but the folder that would hold the new one is missing too. FlatPlan creates one folder level only.
  ///
  /// In en, this message translates to:
  /// **'The folder {parent} does not exist either. Check the address.'**
  String connectWebDavParentMissing({required String parent});

  /// Error under the sign-in fields of the WebDAV vault form. In the vault's settings, a new user name was signed in, but the folder it reaches does not hold the vault's hidden marker file, so it is another account's folder.
  ///
  /// In en, this message translates to:
  /// **'This folder does not hold this vault\'s marker file. Use the account the vault was created with.'**
  String get connectWebDavMarkerMissing;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Label of the field for the folder's WebDAV address.
  ///
  /// In en, this message translates to:
  /// **'Folder address'**
  String get webDavFormAddress;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Title of the help that opens under the folder address field.
  ///
  /// In en, this message translates to:
  /// **'Where to find the address'**
  String get webDavFormAddressHelpTitle;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Help under the folder address field. "Files settings" and "WebDAV URL" are labels in Nextcloud's own web page: keep them as written, in quotes. The example path is typed as is. "Nextcloud" is a brand name.
  ///
  /// In en, this message translates to:
  /// **'In Nextcloud, open Files and choose \"Files settings\" at the bottom left. Copy the \"WebDAV URL\" and add the folder\'s name to its end, for example …/remote.php/dav/files/alice/Budget. On other servers, use the folder\'s full WebDAV address.'**
  String get webDavFormAddressHelp;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Label of the field for the account's login name.
  ///
  /// In en, this message translates to:
  /// **'User name'**
  String get webDavFormUserName;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Label of the field for the password. On Nextcloud it is an app password: a separate password created for one app.
  ///
  /// In en, this message translates to:
  /// **'App password'**
  String get webDavFormPassword;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Title of the help that opens under the app password field.
  ///
  /// In en, this message translates to:
  /// **'How to create an app password'**
  String get webDavFormPasswordHelpTitle;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Help under the app password field. "Devices & sessions" and "Create new app password" are labels in Nextcloud's own web page: keep them as written, in quotes. "Nextcloud" is a brand name.
  ///
  /// In en, this message translates to:
  /// **'In Nextcloud, open Personal settings, then Security. Under \"Devices & sessions\", enter an app name and choose \"Create new app password\"; use the login and password it shows. On other servers, use your password, or an app password if the server offers one.'**
  String get webDavFormPasswordHelp;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Name of the first step of the wizard for a new WebDAV vault: the address, user name and password.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get webDavFormStepSignIn;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Name of the second step of the wizard for a new WebDAV vault: what the folder holds, and the vault's name.
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get webDavFormStepVault;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Ends the summary line of the finished sign-in step, after the server's name and the folder ("cloud.example.com · Budget · signed in"). Lowercase in English because it follows a middle dot.
  ///
  /// In en, this message translates to:
  /// **'signed in'**
  String get webDavFormSignedIn;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Line under the sign-in summary when the folder holds period files (one file per budget period). The number decides the plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} period file found} other{{count} period files found}}'**
  String webDavFolderPeriodFiles({required int count});

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Line under the sign-in summary when the folder also holds files of the kinds FlatPlan syncs (.yaml and .md) that are not period files, such as the AI stats file, kept copies from a conflict, or notes of the user's own. FlatPlan copies them to the app too. Keep '.yaml' and '.md' as they are. The number decides the plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} other .yaml or .md file, which will be synced too} other{{count} other .yaml or .md files, which will be synced too}}'**
  String webDavFolderOtherFiles({required int count});

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Line under the sign-in summary when the folder holds no files yet.
  ///
  /// In en, this message translates to:
  /// **'This folder is empty.'**
  String get webDavFolderEmpty;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Line under the sign-in summary when the address points at a folder that is not on the server. A "Create folder" button follows.
  ///
  /// In en, this message translates to:
  /// **'This folder does not exist yet.'**
  String get webDavFolderMissing;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Button that creates the missing folder on the server.
  ///
  /// In en, this message translates to:
  /// **'Create folder'**
  String get webDavFormCreateFolder;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Warning after connecting: FlatPlan writes two hidden test files to check the server, and one or both could not be removed. They harm nothing. The number decides the plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{FlatPlan could not remove its test file {names}. You can delete it.} other{FlatPlan could not remove its test files {names}. You can delete them.}}'**
  String webDavFormProbeLeftover({required int count, required String names});

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Line in the vault's settings: the password is kept in the system's secure storage.
  ///
  /// In en, this message translates to:
  /// **'The app password is stored.'**
  String get webDavFormPasswordStored;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Button in the vault's settings that shows the user name and password fields again.
  ///
  /// In en, this message translates to:
  /// **'Replace password'**
  String get webDavFormReplacePassword;

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Error in the vault's settings when the system's secure storage would not give the password back.
  ///
  /// In en, this message translates to:
  /// **'The stored password could not be read: {detail}'**
  String webDavFormPasswordUnreadable({required String detail});

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Hint under the read-only folder address in the vault's settings.
  ///
  /// In en, this message translates to:
  /// **'To use a different folder, create a new vault.'**
  String get webDavFormChangeLocationHint;

  /// Sync problem of a WebDAV vault (a folder on Nextcloud, ownCloud, a NAS or another WebDAV server), shown in full under the dashboard banner and after "Sync failed:" in the vault switcher and the vault list. The server marks the file's version tag as provisional ("weak") even after waiting, so FlatPlan cannot safely change the file now. It retries on its own.
  ///
  /// In en, this message translates to:
  /// **'The server keeps giving a weak version for {name}, often because its clock is behind. FlatPlan will try again later.'**
  String syncProblemWebDavVersionsWeak({required String name});

  /// WebDAV vault form (a vault in a folder on Nextcloud, ownCloud, a NAS or another WebDAV server). Button in the vault's settings that looks at the vault's folder on the server and says whether it still holds the vault's marker file.
  ///
  /// In en, this message translates to:
  /// **'Check folder'**
  String get webDavFormCheckFolder;

  /// WebDAV vault form. Result of "Check folder": the folder is the vault's folder (it holds the small hidden marker file FlatPlan made when the vault was created).
  ///
  /// In en, this message translates to:
  /// **'The folder holds this vault\'s marker file.'**
  String get webDavFormMarkerFound;

  /// WebDAV vault form. Result of "Check folder", or of signing in with another user name: the folder answers but lacks the vault's hidden marker file, so it may be another folder than the vault's (an empty mount point, a folder made again, another account's folder). What the folder holds follows, then the "Use this folder for this vault" button.
  ///
  /// In en, this message translates to:
  /// **'The folder does not hold this vault\'s marker file.'**
  String get webDavFormMarkerMissing;

  /// WebDAV vault form. Button shown when the folder lacks the vault's marker file: makes this folder the vault's folder again.
  ///
  /// In en, this message translates to:
  /// **'Use this folder for this vault'**
  String get webDavFormUseFolder;

  /// WebDAV vault form. Explains the "Use this folder for this vault" button: nothing is deleted; every file is compared again.
  ///
  /// In en, this message translates to:
  /// **'FlatPlan will compare every file of this vault with this folder: files on one side only are copied to the other, and where the two differ both versions are kept.'**
  String get webDavFormUseFolderHint;

  /// WebDAV vault form. Shown after "Use this folder for this vault" succeeded: the change takes effect when the user presses Save.
  ///
  /// In en, this message translates to:
  /// **'Saving makes this folder the vault\'s folder again.'**
  String get webDavFormFolderTaken;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'cs',
    'de',
    'en',
    'es',
    'it',
    'ka',
    'pl',
    'pt',
    'ru',
    'sk',
    'tr',
    'uk',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'cs':
      return AppLocalizationsCs();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'it':
      return AppLocalizationsIt();
    case 'ka':
      return AppLocalizationsKa();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'sk':
      return AppLocalizationsSk();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
