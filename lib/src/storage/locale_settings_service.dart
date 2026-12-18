import 'dart:ui' show Locale;

import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';

/// Persists the language the user picked for the app.
///
/// The choice is stored as a BCP 47 tag (`ru`, `pt-BR`) under `app_locale`.
/// An absent key means "System": the app follows the operating system's
/// language list. A stored tag that is unparsable, or no longer one of the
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
  Future<Locale?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final tag = prefs.getString(_key);
    if (tag == null) return null;
    final parsed = _parse(tag);
    if (parsed == null) return null;
    for (final locale in _supported) {
      if (locale.languageCode == parsed.languageCode &&
          locale.countryCode == parsed.countryCode) {
        return locale;
      }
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

  /// Parses `ru` or `pt-BR`; anything else is `null`.
  static Locale? _parse(String tag) {
    final match = _tagPattern.firstMatch(tag);
    if (match == null) return null;
    return Locale(match.group(1)!, match.group(2));
  }

  static final _tagPattern = RegExp(r'^([a-z]{2,3})(?:-([A-Z]{2}))?$');
}
