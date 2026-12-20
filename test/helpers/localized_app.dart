import 'package:flatplan/l10n/app_localizations.dart';
import 'package:flatplan/l10n/delegates.dart';
import 'package:material_ui/material_ui.dart';

/// A [MaterialApp] carrying the localizations the real app registers, so a
/// widget under test can look up [AppLocalizations] and Material's own strings.
Widget localizedApp(Widget home, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}
