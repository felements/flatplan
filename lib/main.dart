import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'l10n/app_localizations.dart';
import 'l10n/delegates.dart';
import 'src/app_fonts.dart';
import 'src/app_theme.dart';
import 'src/components/sync_lifecycle_bridge.dart';
import 'src/providers/locale_setting_provider.dart';
import 'src/routing/app_router.dart';
import 'src/storage/locale_settings_service.dart';

Future<void> main() async {
  final initialLocale = await startUp();
  runApp(ProviderScope(child: MyApp(initialLocale: initialLocale)));
}

/// What the app does before its first frame. Returns the stored language,
/// read now so a chosen language shows from the start instead of the
/// system one for a frame.
Future<Locale?> startUp({LocaleSettingsService? localeSettings}) async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  return readInitialLocale(localeSettings ?? appLocaleSettingsService());
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key, this.initialLocale});

  /// The stored language read at startup; used until the setting provider
  /// has its own value.
  final Locale? initialLocale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final locale = effectiveLocale(
      ref.watch(localeSettingProvider),
      initialLocale,
    );

    return MaterialApp.router(
      title: 'FlatPlan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      routerConfig: router,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      localeListResolutionCallback: (system, supported) =>
          resolveAppLocale(system, supported),
      builder: (context, child) => SyncLifecycleBridge(child: child!),
    );
  }
}
