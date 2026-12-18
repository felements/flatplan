import 'dart:ui' show Locale;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../l10n/app_localizations.dart';
import '../storage/locale_settings_service.dart';

part 'locale_setting_provider.g.dart';

/// The setting service over the locales the app ships.
LocaleSettingsService appLocaleSettingsService() => LocaleSettingsService(
  supportedTags: [
    for (final locale in AppLocalizations.supportedLocales)
      locale.toLanguageTag(),
  ],
);

/// The [supported] locale whose language tag is [tag], or `null` ("System")
/// when there is no tag or no such locale.
///
/// The tag is compared with each locale's own `toLanguageTag()`, so every tag
/// the app writes reads back, whatever its shape (`ru`, `pt-BR`, `es-419`).
Locale? localeForTag(String? tag, Iterable<Locale> supported) {
  if (tag == null) return null;
  for (final locale in supported) {
    if (locale.toLanguageTag() == tag) return locale;
  }
  return null;
}

/// The store the language setting reads and writes; tests override it.
@riverpod
LocaleSettingsService localeSettingsService(Ref ref) =>
    appLocaleSettingsService();

/// Exposes and manages the app language the user picked.
///
/// The state is `null` while the app follows the system language ("System").
@riverpod
class LocaleSetting extends _$LocaleSetting {
  @override
  Future<Locale?> build() async => localeForTag(
    await ref.watch(localeSettingsServiceProvider).read(),
    AppLocalizations.supportedLocales,
  );

  /// Remembers [locale] (or "System" for `null`) and switches the app to it.
  Future<void> select(Locale? locale) async {
    await ref
        .read(localeSettingsServiceProvider)
        .write(locale?.toLanguageTag());
    state = AsyncData(locale);
  }
}

/// Reads the stored language for the first frame; never throws.
///
/// This runs in `main()` before `runApp`, where an exception would keep the
/// app from building any UI. A failing read (a truncated preferences file, a
/// missing platform plugin) therefore means "System"; the setting provider
/// reads the same store again and reports its own error from there.
Future<Locale?> readInitialLocale(
  LocaleSettingsService service, {
  List<Locale> supported = AppLocalizations.supportedLocales,
}) async {
  try {
    return localeForTag(await service.read(), supported);
  } catch (_) {
    return null;
  }
}

/// The locale `MaterialApp` gets: the setting's own value once it has one,
/// else the [initialLocale] read at startup.
///
/// `null` is a real value ("System"), so this tests for data, not for null:
/// after the user picks System the startup locale must not come back.
Locale? effectiveLocale(AsyncValue<Locale?> setting, Locale? initialLocale) =>
    setting.hasValue ? setting.value : initialLocale;
