import 'dart:ui' show Locale;

import 'package:flutter/widgets.dart' show LocalizationsDelegate;
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import 'app_localizations.dart';

/// Every localizations delegate the app registers.
///
/// The Material, Widgets and Cupertino delegates come from `material_ui`, not
/// from `flutter_localizations`: the app's widgets look up `material_ui`'s
/// `MaterialLocalizations`, which `flutter_localizations` does not register.
/// gen-l10n's own `AppLocalizations.localizationsDelegates` currently builds
/// the same list; this constant is the one place the app and the tests take it
/// from, so a later delegate is added here once.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];

/// The locale the app shows when it follows the system language.
///
/// For each of the [system] locales in turn, the supported entry with the same
/// language and country wins (`pt-BR` for a Brazilian system), then a
/// [supported] entry for the bare language (`pt` for a Portuguese system in
/// Portugal). A supported entry that names a country never serves another
/// country. Without a match, or without any system locale, the app shows
/// English. This is what `MaterialApp.localeListResolutionCallback` runs, and
/// what the Settings picker uses to name what "System" means today.
///
/// gen-l10n lists a base language before its regional variants, so the exact
/// match is looked for first: otherwise `pt` would always shadow `pt-BR`.
Locale resolveAppLocale(List<Locale>? system, Iterable<Locale> supported) {
  for (final locale in system ?? const <Locale>[]) {
    for (final candidate in supported) {
      if (candidate.countryCode != null &&
          candidate.languageCode == locale.languageCode &&
          candidate.countryCode == locale.countryCode) {
        return candidate;
      }
    }
    for (final candidate in supported) {
      if (candidate.countryCode == null &&
          candidate.languageCode == locale.languageCode) {
        return candidate;
      }
    }
  }
  return const Locale('en');
}
