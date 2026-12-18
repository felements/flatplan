import 'dart:io' show FileSystemException;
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
    expect(await appLocaleSettingsService().read(), 'en');
  });

  test('a failed write still switches the app, and does not throw', () async {
    final container = ProviderContainer(
      overrides: [
        localeSettingsServiceProvider.overrideWithValue(_FailingWriteService()),
      ],
    );
    addTearDown(container.dispose);
    expect(await container.read(localeSettingProvider.future), isNull);

    await container
        .read(localeSettingProvider.notifier)
        .select(const Locale('en'));

    expect(
      container.read(localeSettingProvider),
      const AsyncData<Locale?>(Locale('en')),
    );
  });

  test('the app service knows every shipped locale by its tag', () async {
    SharedPreferences.setMockInitialValues({'app_locale': 'en'});
    expect(await appLocaleSettingsService().read(), 'en');
  });

  group('localeForTag', () {
    test('finds the supported locale a stored tag names', () {
      const supported = [Locale('en'), Locale('pt', 'BR')];
      expect(localeForTag('pt-BR', supported), const Locale('pt', 'BR'));
      expect(localeForTag('en', supported), const Locale('en'));
    });

    test('a locale only toLanguageTag can spell round-trips', () {
      const supported = [Locale('en'), Locale('es', '419')];
      expect(
        localeForTag(const Locale('es', '419').toLanguageTag(), supported),
        const Locale('es', '419'),
      );
    });

    test('no tag, or one not shipped, is system', () {
      expect(localeForTag(null, const [Locale('en')]), isNull);
      expect(localeForTag('ru', const [Locale('en')]), isNull);
    });
  });

  group('readInitialLocale', () {
    test('returns the stored locale', () async {
      SharedPreferences.setMockInitialValues({'app_locale': 'en'});
      expect(
        await readInitialLocale(appLocaleSettingsService()),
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

class _ThrowingService extends LocaleSettingsService {
  _ThrowingService() : super(supportedTags: const ['en']);

  @override
  Future<String?> read() async => throw const FormatException('truncated');
}

class _FailingWriteService extends LocaleSettingsService {
  _FailingWriteService() : super(supportedTags: const ['en']);

  @override
  Future<void> write(String? tag) async =>
      throw const FileSystemException('disk full');
}
