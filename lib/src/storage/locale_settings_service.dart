import 'package:shared_preferences/shared_preferences.dart';

/// Persists the language the user picked for the app.
///
/// The choice is stored as a BCP 47 language tag (`ru`, `pt-BR`) under
/// `app_locale`. An absent key means "System": the app follows the operating
/// system's language list. A stored tag that is malformed, or no longer one of
/// the [supportedTags] (a language dropped in a later release), reads as
/// "System" too, so a stale value never leaves the app in a language it cannot
/// show.
///
/// Plain tags, not `Locale`s: storage stays free of Flutter and of the
/// translations. The provider layer turns them into locales.
class LocaleSettingsService {
  /// [supportedTags] are the tags of the locales the app ships, as
  /// `Locale.toLanguageTag()` spells them; the provider passes them in.
  LocaleSettingsService({required List<String> supportedTags})
    : _supportedTags = supportedTags;

  static const _key = 'app_locale';

  final List<String> _supportedTags;

  /// The stored tag, or `null` for "System".
  Future<String?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final tag = prefs.getString(_key);
    return _supportedTags.contains(tag) ? tag : null;
  }

  /// Stores [tag]; `null` clears the choice so the app follows the system.
  Future<void> write(String? tag) async {
    final prefs = await SharedPreferences.getInstance();
    if (tag == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, tag);
    }
  }
}
