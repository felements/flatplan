import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../views/app_shell.dart';
import '../views/category_detail_view.dart';
import '../views/category_editor_view.dart';
import '../views/dashboard_view.dart';
import '../views/settings_view.dart';
import '../views/stats_view.dart';
import '../views/vault_form_view.dart';
import '../views/vault_list_view.dart';

part 'app_router.g.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorDashboardKey = GlobalKey<NavigatorState>(
  debugLabel: 'dashboardShell',
);
final _shellNavigatorSettingsKey = GlobalKey<NavigatorState>(
  debugLabel: 'settingsShell',
);
final _shellNavigatorStatsKey = GlobalKey<NavigatorState>(
  debugLabel: 'statsShell',
);

@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          // Dashboard Branch (Index 0)
          StatefulShellBranch(
            navigatorKey: _shellNavigatorDashboardKey,
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const DashboardView(),
                routes: [
                  GoRoute(
                    path: 'period/:periodId',
                    builder: (context, state) {
                      final periodId = state.pathParameters['periodId']!;
                      return DashboardView(periodId: periodId);
                    },
                    routes: [
                      // Category detail scoped to a specific period.
                      GoRoute(
                        path: 'category/:id',
                        builder: (context, state) {
                          final periodId = state.pathParameters['periodId']!;
                          final id = state.pathParameters['id']!;
                          return CategoryDetailView(
                            categoryId: id,
                            periodId: periodId,
                          );
                        },
                      ),
                      // Category editor scoped to a specific period.
                      GoRoute(
                        path: 'categories',
                        builder: (context, state) {
                          final periodId = state.pathParameters['periodId']!;
                          return CategoryEditorView(periodId: periodId);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // Settings Branch (Index 1)
          StatefulShellBranch(
            navigatorKey: _shellNavigatorSettingsKey,
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsView(),
                routes: [
                  GoRoute(
                    path: 'vaults',
                    builder: (context, state) => const VaultListView(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        builder: (context, state) => const VaultFormView(),
                      ),
                      GoRoute(
                        path: ':id/edit',
                        builder: (context, state) =>
                            VaultFormView(vaultId: state.pathParameters['id']),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // Stats Branch (Index 2). Its own branch, so the page keeps its
          // ticks and range while the user visits other pages.
          StatefulShellBranch(
            navigatorKey: _shellNavigatorStatsKey,
            routes: [
              GoRoute(
                path: '/stats',
                builder: (context, state) => const StatsView(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
