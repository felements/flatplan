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
  String get settingsLanguageTitle => 'Language';

  @override
  String settingsLanguageSystem({required String language}) {
    return 'System ($language)';
  }

  @override
  String get settingsLanguageHint =>
      'FlatPlan follows your system language unless you pick one here.';
}
