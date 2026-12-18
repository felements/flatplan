import 'package:flatplan/l10n/app_localizations.dart';
import 'package:flatplan/l10n/delegates.dart';
import 'package:material_ui/material_ui.dart';

/// A [MaterialApp] carrying the localizations the real app registers, so a
/// widget under test can look up [AppLocalizations] and Material's own strings.
///
/// [theme] is the app's theme when the widget under test reads one.
Widget localizedApp(
  Widget home, {
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) {
  return MaterialApp(
    locale: locale,
    theme: theme,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

/// [localizedApp] for a widget that navigates: a [MaterialApp.router] over
/// [router].
Widget localizedRouterApp(
  RouterConfig<Object> router, {
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) {
  return MaterialApp.router(
    locale: locale,
    theme: theme,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  );
}
