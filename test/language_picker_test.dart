import 'package:flatplan/src/components/language_picker.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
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
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    await tester.pumpWidget(
      ProviderScope(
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
            (ref) async => OpenVault(vault: vault, accessError: 'Not here.'),
          ),
          periodRepositoryProvider.overrideWith(
            (ref) => throw const VaultUnavailable('Not here.'),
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
