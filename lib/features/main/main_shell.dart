import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/app_router.dart';
import '../../core/router/tab_transition.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/app_icon.dart';
import 'widgets/app_nav_bar.dart';

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  static const _destinations = [
    AppNavDestination(icon: HugeIcons.strokeRoundedHome01, label: 'Home'),
    AppNavDestination(icon: HugeIcons.strokeRoundedNoteEdit, label: 'Practice'),
    AppNavDestination(icon: HugeIcons.strokeRoundedClock01, label: 'History'),
    AppNavDestination(icon: HugeIcons.strokeRoundedUser, label: 'Profile'),
  ];

  static const _routes = [
    AppRoutes.home,
    AppRoutes.practice,
    AppRoutes.history,
    AppRoutes.profile,
  ];

  int _locationToIndex(String location) {
    for (var i = 0; i < _routes.length; i++) {
      if (location.startsWith(_routes[i])) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    return Scaffold(
      // The body runs behind the bar, so the pill floats over the content
      // rather than sitting on an opaque ledge at the bottom of the screen.
      extendBody: true,
      body: child,
      bottomNavigationBar: AppNavBar(
        destinations: _destinations,
        currentIndex: _locationToIndex(location),
        onSelected: (index) {
          // Tell the router which way to travel before navigating: the bar is
          // the only place that knows both the old index and the new one.
          TabTransition.movingTo(index, _locationToIndex(location));
          context.go(_routes[index]);
        },
      ),
    );
  }
}
