import 'dart:ui' show Locale;

import 'package:flatplan/l10n/delegates.dart';
import 'package:flatplan/src/storage/locale_settings_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('LocaleSettingsService', () {
    test('defaults to system when nothing is stored', () async {
      expect(await LocaleSettingsService(supportedTags: ['en']).read(), isNull);
    });

    test('stores and reads back a supported tag', () async {
      final service = LocaleSettingsService(supportedTags: ['en', 'ru']);
      await service.write('ru');
      expect(await service.read(), 'ru');
    });

    test('unknown stored tag reads as system', () async {
      SharedPreferences.setMockInitialValues({'app_locale': 'xx-YY'});
      expect(await LocaleSettingsService(supportedTags: ['en']).read(), isNull);

      SharedPreferences.setMockInitialValues({'app_locale': 'ru'});
      expect(await LocaleSettingsService(supportedTags: ['en']).read(), isNull);
    });

    test('a malformed stored tag reads as system', () async {
      const supported = ['en', 'pt-BR'];

      SharedPreferences.setMockInitialValues({'app_locale': ''});
      expect(
        await LocaleSettingsService(supportedTags: supported).read(),
        isNull,
      );

      SharedPreferences.setMockInitialValues({'app_locale': 'pt_BR'});
      expect(
        await LocaleSettingsService(supportedTags: supported).read(),
        isNull,
      );
    });

    test('choosing system clears the stored tag', () async {
      final service = LocaleSettingsService(supportedTags: ['en', 'ru']);
      await service.write('ru');
      await service.write(null);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('app_locale'), isFalse);
      expect(await service.read(), isNull);
    });

    test('pt-BR round-trips', () async {
      final service = LocaleSettingsService(supportedTags: ['pt-BR']);
      await service.write('pt-BR');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_locale'), 'pt-BR');
      expect(await service.read(), 'pt-BR');
    });
  });

  group('resolveAppLocale', () {
    test('system locale falls back to English', () {
      expect(
        resolveAppLocale(const [Locale('fr', 'FR')], const [Locale('en')]),
        const Locale('en'),
      );
    });

    test('picks the first supported system locale', () {
      expect(
        resolveAppLocale(
          const [Locale('fr', 'FR'), Locale('ru', 'RU')],
          const [Locale('en'), Locale('ru')],
        ),
        const Locale('ru'),
      );
    });

    test('a supported entry with a country needs the same country', () {
      const supported = [Locale('en'), Locale('pt', 'BR')];
      expect(
        resolveAppLocale(const [Locale('pt', 'PT')], supported),
        const Locale('en'),
      );
      expect(
        resolveAppLocale(const [Locale('pt', 'BR')], supported),
        const Locale('pt', 'BR'),
      );
    });

    test('prefers the exact language and country over the base language', () {
      // gen-l10n lists the base language before its regional variants.
      const supported = [Locale('en'), Locale('pt'), Locale('pt', 'BR')];
      expect(
        resolveAppLocale(const [Locale('pt', 'BR')], supported),
        const Locale('pt', 'BR'),
      );
    });

    test('a region without its own entry falls back to the base language', () {
      const supported = [Locale('en'), Locale('pt'), Locale('pt', 'BR')];
      expect(
        resolveAppLocale(const [Locale('pt', 'PT')], supported),
        const Locale('pt'),
      );
    });

    test('null system list resolves to English', () {
      expect(resolveAppLocale(null, const [Locale('en')]), const Locale('en'));
    });
  });
}
