import 'dart:ui' show Locale;

import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';

/// Persists the language the user picked for the app.
///
/// The choice is stored as a BCP 47 tag (`ru`, `pt-BR`) under `app_locale`.
/// An absent key means "System": the app follows the operating system's
/// language list. A stored tag that is malformed, or no longer one of the
/// supported locales (a language dropped in a later release), reads as
/// "System" too, so a stale value never leaves the app in a language it cannot
/// show.
class LocaleSettingsService {
  /// [supported] defaults to the locales the app ships translations for;
  /// tests pass their own list to exercise more than one language.
  LocaleSettingsService({List<Locale>? supported})
    : _supported = supported ?? AppLocalizations.supportedLocales;

  static const _key = 'app_locale';

  final List<Locale> _supported;

  /// The stored locale, or `null` for "System".
  ///
  /// The stored tag is compared with each supported locale's own
  /// `toLanguageTag()`, so every tag the app can write reads back, whatever its
  /// shape (`ru`, `pt-BR`, `es-419`, `zh-Hans`).
  Future<Locale?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final tag = prefs.getString(_key);
    if (tag == null) return null;
    for (final locale in _supported) {
      if (locale.toLanguageTag() == tag) return locale;
    }
    return null;
  }

  /// Stores [locale]; `null` clears the choice so the app follows the system.
  Future<void> write(Locale? locale) async {
    final prefs = await SharedPreferences.getInstance();
    if (locale == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, locale.toLanguageTag());
    }
  }
}
