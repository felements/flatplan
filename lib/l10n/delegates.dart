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
/// The first of the [system] locales whose language is supported wins, and
/// when a [supported] entry names a country (`pt-BR`) the system locale must
/// share it. Without a match, or without any system locale, the app shows
/// English. This is what `MaterialApp.localeListResolutionCallback` runs, and
/// what the Settings picker uses to name what "System" means today.
Locale resolveAppLocale(List<Locale>? system, Iterable<Locale> supported) {
  for (final locale in system ?? const <Locale>[]) {
    for (final candidate in supported) {
      if (candidate.languageCode != locale.languageCode) continue;
      final country = candidate.countryCode;
      if (country == null || country.isEmpty || country == locale.countryCode) {
        return candidate;
      }
    }
  }
  return const Locale('en');
}
