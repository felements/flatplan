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
