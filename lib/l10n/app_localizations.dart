import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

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

  /// In the Vault section of Settings, where a local vault shows its folder path: names the kind of a remote vault instead.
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
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
