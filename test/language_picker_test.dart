import 'dart:io' show FileSystemException;

import 'package:flatplan/src/components/language_picker.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/locale_setting_provider.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/storage/locale_settings_service.dart';
import 'package:flatplan/src/storage/vault_access_problem.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flatplan/src/views/settings_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/localized_app.dart';

void main() {
  Future<void> pumpPicker(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
    LocaleSettingsService? service,
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    // Tall enough for the whole menu: a longer one scrolls to the chosen
    // entry and does not build the ones above it.
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (service != null)
            localeSettingsServiceProvider.overrideWithValue(service),
        ],
        child: localizedApp(
          const Scaffold(
            body: Padding(padding: EdgeInsets.all(24), child: LanguagePicker()),
          ),
        ),
      ),
    );
    // The stored language is read asynchronously.
    await tester.pumpAndSettle();
  }

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byType(DropdownButtonFormField<Locale?>));
    await tester.pumpAndSettle();
  }

  testWidgets('shows System selected by default', (tester) async {
    await pumpPicker(tester);

    expect(find.text('System (English)'), findsOneWidget);
  });

  testWidgets('lists English by its own name', (tester) async {
    await pumpPicker(tester);
    await openMenu(tester);

    // One entry for the System option's label, one for English itself.
    expect(find.text('System (English)'), findsNWidgets(2));
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('picking English stores it', (tester) async {
    await pumpPicker(tester);
    await openMenu(tester);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_locale'), 'en');
    // The field now shows the choice, not "System".
    expect(find.text('English'), findsOneWidget);
    expect(find.text('System (English)'), findsNothing);
  });

  testWidgets('shows the stored language as selected', (tester) async {
    await pumpPicker(tester, prefs: {'app_locale': 'en'});

    expect(find.text('English'), findsOneWidget);
    expect(find.text('System (English)'), findsNothing);
  });

  testWidgets('picking System again clears it', (tester) async {
    await pumpPicker(tester, prefs: {'app_locale': 'en'});
    await openMenu(tester);

    await tester.tap(find.text('System (English)'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('app_locale'), isFalse);
    expect(find.text('System (English)'), findsOneWidget);
  });

  testWidgets('a choice that cannot be stored still applies, in step', (
    tester,
  ) async {
    await pumpPicker(tester, service: _FailingWriteService());
    await openMenu(tester);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    // The app switched with the picker; nothing was thrown at the user.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(LanguagePicker)),
    );
    expect(
      container.read(localeSettingProvider),
      const AsyncData<Locale?>(Locale('en')),
    );
    expect(find.text('English'), findsOneWidget);
    expect(find.text('System (English)'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('app_locale'), isFalse);
  });

  group('the language order', () {
    final endonyms = {
      Locale('uk'): 'Українська',
      Locale('ka'): 'ქართული',
      Locale('sk'): 'Slovenčina',
      Locale('ru'): 'Русский',
      Locale('de'): 'Deutsch',
      Locale('pl'): 'Polski',
      Locale('it'): 'Italiano',
      Locale('cs'): 'Čeština',
      Locale('en'): 'English',
    };

    test('English first, then by own name, diacritics folded', () {
      final sorted = sortByEndonym(endonyms.keys, (l) => endonyms[l]!);
      expect(sorted.map((l) => endonyms[l]), [
        'English',
        'Čeština',
        'Deutsch',
        'Italiano',
        'Polski',
        'Slovenčina',
        'Русский',
        'Українська',
        'ქართული',
      ]);
    });

    test('case and accents do not reorder Latin names', () {
      final names = {
        Locale('en'): 'English',
        Locale('tr'): 'Türkçe',
        Locale('es'): 'español',
        Locale('pt'): 'Português (Brasil)',
        Locale('fr'): 'Français',
        Locale('is'): 'Íslenska',
      };
      expect(sortByEndonym(names.keys, (l) => names[l]!).map((l) => names[l]), [
        'English',
        'español',
        'Français',
        'Íslenska',
        'Português (Brasil)',
        'Türkçe',
      ]);
    });
  });

  testWidgets('Settings has a Language section between Vault and AI Insights', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final vault = Vault(
      id: 'v',
      name: 'Home',
      location: const VaultLocation.local(path: '/home'),
      createdAt: DateTime.utc(2026, 1, 1),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          openVaultProvider.overrideWith(
            (ref) async =>
                OpenVault(vault: vault, accessError: const VaultOpenFailed()),
          ),
          periodRepositoryProvider.overrideWith(
            (ref) => throw const VaultUnavailable(VaultOpenFailed()),
          ),
        ],
        child: localizedApp(const SettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
    expect(find.byType(LanguagePicker), findsOneWidget);
    expect(
      find.text(
        'FlatPlan follows your system language unless you pick one here.',
      ),
      findsOneWidget,
    );
    // The section sits after the Vault card and before the AI Insights one.
    final languageY = tester.getTopLeft(find.text('Language')).dy;
    expect(languageY, greaterThan(tester.getTopLeft(find.text('Vault')).dy));
    expect(
      languageY,
      lessThan(tester.getTopLeft(find.text('AI Insights Data')).dy),
    );
  });
}

class _FailingWriteService extends LocaleSettingsService {
  _FailingWriteService() : super(supportedTags: const ['en']);

  @override
  Future<void> write(String? tag) async =>
      throw const FileSystemException('disk full');
}
