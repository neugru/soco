import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/auth/presentation/auth_placeholder_screens.dart';
import 'package:soco/src/features/auth/presentation/auth_providers.dart';
import 'package:soco/src/routing/placeholder_screens.dart';

part 'app_router.g.dart';

/// Declarative URL-driven router for Soco.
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
                builder: (context, state) => const RoutePlaceholderScreen(
                  title: 'Recipes',
                  subtitle: 'Your dialed-in coffee recipes will appear here.',
                  icon: Icons.menu_book_outlined,
                  showSyncBadge: true,
                ),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) {
                      final beanId = state.uri.queryParameters['beanId'];
                      return RoutePlaceholderScreen(
                        title: 'New Recipe',
                        subtitle: beanId == null
                            ? 'Create a new recipe.'
                            : 'Create a new recipe for bean $beanId.',
                        icon: Icons.add_circle_outline,
                      );
                    },
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return RoutePlaceholderScreen(
                        title: 'Recipe',
                        subtitle: 'Recipe detail view for $id.',
                        icon: Icons.menu_book_outlined,
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) {
                          final id = state.pathParameters['id']!;
                          return RoutePlaceholderScreen(
                            title: 'Edit Recipe',
                            subtitle: 'Edit recipe $id.',
                            icon: Icons.edit_outlined,
                          );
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
                builder: (context, state) => const RoutePlaceholderScreen(
                  title: 'Equipment',
                  subtitle: 'Manage machines, grinders, and custom settings.',
                  icon: Icons.coffee_maker_outlined,
                ),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const RoutePlaceholderScreen(
                      title: 'New Equipment',
                      subtitle: 'Add a new piece of coffee equipment.',
                      icon: Icons.add_circle_outline,
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return RoutePlaceholderScreen(
                        title: 'Equipment Detail',
                        subtitle: 'Equipment detail view for $id.',
                        icon: Icons.coffee_maker_outlined,
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) {
                          final id = state.pathParameters['id']!;
                          return RoutePlaceholderScreen(
                            title: 'Edit Equipment',
                            subtitle: 'Edit equipment $id.',
                            icon: Icons.edit_outlined,
                          );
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
                builder: (context, state) => const RoutePlaceholderScreen(
                  title: 'Beans',
                  subtitle: 'Track your coffee roasters, origins, and bags.',
                  icon: Icons.grain_outlined,
                ),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const RoutePlaceholderScreen(
                      title: 'New Bean',
                      subtitle: 'Add a new coffee bean.',
                      icon: Icons.add_circle_outline,
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return RoutePlaceholderScreen(
                        title: 'Bean Detail',
                        subtitle: 'Bean detail view for $id.',
                        icon: Icons.grain_outlined,
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) {
                          final id = state.pathParameters['id']!;
                          return RoutePlaceholderScreen(
                            title: 'Edit Bean',
                            subtitle: 'Edit bean $id.',
                            icon: Icons.edit_outlined,
                          );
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
                builder: (context, state) => const RoutePlaceholderScreen(
                  title: 'Settings',
                  subtitle: 'Appearance, data export/import, and account.',
                  icon: Icons.tune_outlined,
                ),
                routes: [
                  GoRoute(
                    path: 'account',
                    builder: (context, state) => const RoutePlaceholderScreen(
                      title: 'Account & Sync',
                      subtitle: 'Local-only guest mode is currently active.',
                      icon: Icons.sync_outlined,
                    ),
                  ),
                  GoRoute(
                    path: 'privacy',
                    builder: (context, state) => const RoutePlaceholderScreen(
                      title: 'Privacy & Legal',
                      subtitle: 'Privacy policy and Impressum details.',
                      icon: Icons.privacy_tip_outlined,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/auth/sign-in',
        builder: (context, state) => const AuthPlaceholderScreen(
          title: 'Sign In',
          description: 'Sign in to sync your barista library across devices.',
        ),
      ),
      GoRoute(
        path: '/auth/sign-up',
        builder: (context, state) => const AuthPlaceholderScreen(
          title: 'Create Account',
          description: 'Create an optional account for multi-device sync.',
        ),
      ),
      GoRoute(
        path: '/auth/reset-password',
        builder: (context, state) => const AuthPlaceholderScreen(
          title: 'Reset Password',
          description: 'Request a password reset link for your account.',
        ),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
}
