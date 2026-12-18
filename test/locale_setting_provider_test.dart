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

  group('readInitialLocale', () {
    test('returns the stored locale', () async {
      SharedPreferences.setMockInitialValues({'app_locale': 'en'});
      expect(
        await readInitialLocale(LocaleSettingsService()),
        const Locale('en'),
      );
    });

    test('a failing read yields system instead of throwing', () async {
      expect(await readInitialLocale(_ThrowingService()), isNull);
    });
  });

  group('effectiveLocale', () {
    const initial = Locale('en');

    test('uses the startup locale while the setting loads', () {
      expect(effectiveLocale(const AsyncLoading<Locale?>(), initial), initial);
    });

    test('System stays System even when a startup locale is set', () {
      expect(effectiveLocale(const AsyncData<Locale?>(null), initial), isNull);
    });

    test('uses the loaded choice', () {
      expect(
        effectiveLocale(const AsyncData<Locale?>(Locale('en')), null),
        const Locale('en'),
      );
    });

    test('uses the startup locale when loading the setting failed', () {
      final failed = AsyncError<Locale?>(
        const FormatException('truncated'),
        StackTrace.empty,
      );
      expect(effectiveLocale(failed, initial), initial);
    });
  });
}

class _ThrowingService implements LocaleSettingsService {
  @override
  Future<Locale?> read() async => throw const FormatException('truncated');

  @override
  Future<void> write(Locale? locale) async {}
}
