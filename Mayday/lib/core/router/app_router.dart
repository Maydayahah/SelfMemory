import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/collections/screens/collections_screen.dart';
import '../../features/import/screens/import_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/routes/screens/routes_screen.dart';
import '../../shared/widgets/scaffold_with_nav.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  return GoRouter(
    initialLocation: AppRoutes.collections,
    routes: [
      ShellRoute(
        builder: (context, state, child) => ScaffoldWithNav(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.collections,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: CollectionsScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.import,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ImportScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.routes,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: RoutesScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
        ],
      ),
    ],
  );
}

class AppRoutes {
  static const collections = '/collections';
  static const import = '/import';
  static const routes = '/routes';
  static const profile = '/profile';
}
