import 'dart:ui' show Locale;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/locale_settings_service.dart';

part 'locale_setting_provider.g.dart';

/// Exposes and manages the app language the user picked.
///
/// The state is `null` while the app follows the system language ("System").
@riverpod
class LocaleSetting extends _$LocaleSetting {
  final _service = LocaleSettingsService();

  @override
  FutureOr<Locale?> build() => _service.read();

  /// Remembers [locale] (or "System" for `null`) and switches the app to it.
  Future<void> select(Locale? locale) async {
    await _service.write(locale);
    state = AsyncData(locale);
  }
}

/// Reads the stored language for the first frame; never throws.
///
/// This runs in `main()` before `runApp`, where an exception would keep the
/// app from building any UI. A failing read (a truncated preferences file, a
/// missing platform plugin) therefore means "System"; the setting provider
/// reads the same store again and reports its own error from there.
Future<Locale?> readInitialLocale(LocaleSettingsService service) async {
  try {
    return await service.read();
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
