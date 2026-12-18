import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'l10n/app_localizations.dart';
import 'l10n/delegates.dart';
import 'src/app_theme.dart';
import 'src/components/sync_lifecycle_bridge.dart';
import 'src/providers/locale_setting_provider.dart';
import 'src/routing/app_router.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(localeSettingProvider).value;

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
