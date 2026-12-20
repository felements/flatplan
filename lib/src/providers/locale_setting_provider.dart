import 'dart:developer' show log;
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

  /// Switches the app to [locale] (or "System" for `null`) and remembers it.
  ///
  /// The app switches first, so it never lags behind the picker that showed
  /// the choice. A failed write only means the choice is not remembered at
  /// the next launch: it is logged, not thrown at the user.
  Future<void> select(Locale? locale) async {
    state = AsyncData(locale);
    try {
      await ref
          .read(localeSettingsServiceProvider)
          .write(locale?.toLanguageTag());
    } catch (error, stackTrace) {
      log(
        'Could not store the app language; it applies until the app closes',
        name: 'flatplan.settings',
        error: error,
        stackTrace: stackTrace,
      );
    }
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
  } catch (error, stackTrace) {
    log(
      'Could not read the stored app language; following the system',
      name: 'flatplan.settings',
      error: error,
      stackTrace: stackTrace,
    );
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
