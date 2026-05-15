import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';

class ScaffoldWithNav extends StatelessWidget {
  const ScaffoldWithNav({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    return Scaffold(
      body: child,
      floatingActionButton: location != AppRoutes.import
          ? FloatingActionButton(
              onPressed: () => context.go(AppRoutes.import),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indexFromLocation(location),
        onDestinationSelected: (i) => context.go(_locationFromIndex(i)),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: '收藏',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: '路线',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }

  int _indexFromLocation(String location) {
    if (location.startsWith(AppRoutes.routes)) return 1;
    if (location.startsWith(AppRoutes.profile)) return 2;
    return 0;
  }

  String _locationFromIndex(int index) {
    switch (index) {
      case 1:
        return AppRoutes.routes;
      case 2:
        return AppRoutes.profile;
      default:
        return AppRoutes.collections;
    }
  }
}
