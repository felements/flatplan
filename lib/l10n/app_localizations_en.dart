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
}
