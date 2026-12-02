import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Which way the next tab change should travel.
///
/// The tab bar knows the direction — it has the old index and the new one —
/// but the page that animates is built by the router, which does not. This is
/// the handoff: [AppNavBar]'s callback sets it immediately before `context.go`,
/// and [tabPage] reads it while building the incoming page.
///
/// A single mutable int rather than a provider because it is written and read
/// within one synchronous frame and never outlives it. Nothing observes it.
class TabTransition {
  TabTransition._();

  /// 1 = moving right (Home → Practice), -1 = moving left (History → Home).
  static int direction = 1;

  static void movingTo(int next, int current) {
    direction = next >= current ? 1 : -1;
  }
}

/// A tab page that enters from the side it came from.
///
/// Going Home → Practice slid in from the right, and so did Practice → Home,
/// which made the tab bar feel like it had no geometry: every destination was
/// somehow to the right of every other one.
///
/// The motion is deliberately small. Tabs get pressed dozens of times a
/// session, so this is a *hint* at direction rather than a full page swipe —
/// 7% of the width, faded, over 220ms. A complete slide at this frequency
/// would be exhausting inside a day, and it also delays the content by the
/// full duration of the animation.
Page<void> tabPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;

      final offset = 0.07 * TabTransition.direction;
      final curved = CurvedAnimation(
        parent: animation,
        // Entering, so ease-out: it arrives fast and settles, rather than
        // creeping away from the moment the finger lifted.
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset(offset, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
