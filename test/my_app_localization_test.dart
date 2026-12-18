import 'package:flatplan/l10n/app_localizations.dart';
import 'package:flatplan/main.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/routing/app_router.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the one route of the test router saw through its context.
class _Seen {
  Locale? locale;
  AppLocalizations? strings;
  MaterialLocalizations? material;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  /// Pumps the real [MyApp] with a one-page router, so the test sees the
  /// localizations wiring `main` ships rather than the test helper's copy.
  Future<_Seen> pumpMyApp(WidgetTester tester) async {
    final seen = _Seen();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) {
            seen
              ..locale = Localizations.localeOf(context)
              ..strings = AppLocalizations.of(context)
              ..material = MaterialLocalizations.of(context);
            return Text(AppLocalizations.of(context).settingsLanguageTitle);
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    final vault = Vault(
      id: 'v',
      name: 'Home',
      location: const VaultLocation.local(path: '/home'),
      createdAt: DateTime.utc(2026, 1, 1),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appRouterProvider.overrideWithValue(router),
          openVaultProvider.overrideWith(
            (ref) async => OpenVault(vault: vault),
          ),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
    return seen;
  }

  testWidgets('MyApp resolves the app strings', (tester) async {
    final seen = await pumpMyApp(tester);

    expect(seen.strings, isNotNull);
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets("MyApp registers material_ui's Material localizations", (
    tester,
  ) async {
    final seen = await pumpMyApp(tester);

    // Without the delegates MaterialApp falls back to
    // DefaultMaterialLocalizations; the type shows they are registered.
    expect(seen.material, isA<GlobalMaterialLocalizations>());
  });

  testWidgets('an OS language FlatPlan does not ship shows English', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    final seen = await pumpMyApp(tester);

    expect(seen.locale, const Locale('en'));
    expect(seen.strings!.localeName, 'en');
  });
}
