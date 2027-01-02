import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/auth/presentation/auth_placeholder_screens.dart';
import 'package:soco/src/features/auth/presentation/auth_providers.dart';
import 'package:soco/src/features/beans/presentation/bean_detail_screen.dart';
import 'package:soco/src/features/beans/presentation/bean_form_screen.dart';
import 'package:soco/src/features/beans/presentation/beans_list_screen.dart';
import 'package:soco/src/features/equipment/presentation/equipment_detail_screen.dart';
import 'package:soco/src/features/equipment/presentation/equipment_form_screen.dart';
import 'package:soco/src/features/equipment/presentation/equipment_list_screen.dart';
import 'package:soco/src/features/recipes/presentation/recipe_detail_screen.dart';
import 'package:soco/src/features/recipes/presentation/recipe_form_screen.dart';
import 'package:soco/src/features/recipes/presentation/recipes_list_screen.dart';
import 'package:soco/src/features/settings/presentation/account_settings_screen.dart';
import 'package:soco/src/features/settings/presentation/appearance_settings_screen.dart';
import 'package:soco/src/features/settings/presentation/data_settings_screen.dart';
import 'package:soco/src/features/settings/presentation/privacy_settings_screen.dart';
import 'package:soco/src/features/settings/presentation/settings_screen.dart';

part 'app_router.g.dart';

/// Declarative URL-driven router for soco.
///
/// All parameters are encoded in route paths or query parameters; domain
/// objects are never passed through `state.extra`.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refreshNotifier = ValueNotifier<int>(0);
  ref
    ..listen<int>(authRefreshTickProvider, (_, next) {
      refreshNotifier.value = next;
    })
    ..onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: '/recipes',
    refreshListenable: refreshNotifier,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/recipes',
                builder: (context, state) => const RecipesListScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) {
                      final beanId = state.uri.queryParameters['beanId'];
                      return RecipeFormScreen(
                        key: ValueKey('recipe-new-${beanId ?? 'none'}'),
                        initialBeanId: beanId,
                      );
                    },
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return RecipeDetailScreen(recipeId: id);
                    },
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) {
                          final id = state.pathParameters['id']!;
                          return RecipeFormScreen(recipeId: id);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/equipment',
                builder: (context, state) => const EquipmentListScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const EquipmentFormScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return EquipmentDetailScreen(equipmentId: id);
                    },
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) {
                          final id = state.pathParameters['id']!;
                          return EquipmentFormScreen(equipmentId: id);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/beans',
                builder: (context, state) => const BeansListScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const BeanFormScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return BeanDetailScreen(beanId: id);
                    },
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) {
                          final id = state.pathParameters['id']!;
                          return BeanFormScreen(beanId: id);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'appearance',
                    builder: (context, state) =>
                        const AppearanceSettingsScreen(),
                  ),
                  GoRoute(
                    path: 'data',
                    builder: (context, state) => const DataSettingsScreen(),
                  ),
                  GoRoute(
                    path: 'account',
                    builder: (context, state) => const AccountSettingsScreen(),
                  ),
                  GoRoute(
                    path: 'privacy',
                    builder: (context, state) => const PrivacySettingsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      // TODO(phase-7): Wire real Supabase auth screens for `/auth/*` routes.
      GoRoute(
        path: '/auth/sign-in',
        builder: (context, state) => const AuthPlaceholderScreen(
          title: 'Sign in',
          description: 'Sign in to sync your barista library across devices.',
        ),
      ),
      GoRoute(
        path: '/auth/sign-up',
        builder: (context, state) => const AuthPlaceholderScreen(
          title: 'Create account',
          description: 'Create an optional account for multi-device sync.',
        ),
      ),
      GoRoute(
        path: '/auth/reset-password',
        builder: (context, state) => const AuthPlaceholderScreen(
          title: 'Reset password',
          description: 'Request a password reset link for your account.',
        ),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
}
