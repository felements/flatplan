import 'dart:ui' show Locale;

import 'package:flatplan/src/providers/locale_setting_provider.dart';
import 'package:flatplan/src/storage/locale_settings_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('build picks up a stored locale', () async {
    SharedPreferences.setMockInitialValues({'app_locale': 'en'});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      await container.read(localeSettingProvider.future),
      const Locale('en'),
    );
  });

  test('select persists and updates state', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(await container.read(localeSettingProvider.future), isNull);

    await container
        .read(localeSettingProvider.notifier)
        .select(const Locale('en'));

    expect(
      container.read(localeSettingProvider),
      const AsyncData<Locale?>(Locale('en')),
    );
    expect(await LocaleSettingsService().read(), const Locale('en'));
  });
}
