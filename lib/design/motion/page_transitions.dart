import 'package:flutter/material.dart';

import 'motion.dart';

/// Shared-axis horizontal transition (24 px) for space changes — 360 ms.
/// Simple fade for tab / sub-screen changes.
class AppPageTransitions {
  AppPageTransitions._();

  /// Horizontal shared-axis (enter from right, exit to left) with fade.
  static PageRouteBuilder<T> sharedAxisHorizontal<T>({
    required Widget child,
    RouteSettings? settings,
    bool reverse = false,
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: AppDurations.page,
      reverseTransitionDuration: AppDurations.page,
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final reduced = animationsDisabled(context);
        if (reduced) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.linear),
            child: child,
          );
        }

        const offset = 24.0;
        final enterTween = Tween<Offset>(
          begin: Offset(reverse ? -offset / 1000 : offset / 300, 0),
          end: Offset.zero,
        ).chain(CurveTween(curve: AppCurves.enter));

        // Use pixel offset via Transform for exact 24 px
        final curved = CurvedAnimation(parent: animation, curve: AppCurves.enter);
        final secondaryCurved =
            CurvedAnimation(parent: secondaryAnimation, curve: AppCurves.exit);

        return AnimatedBuilder(
          animation: Listenable.merge([curved, secondaryCurved]),
          builder: (context, _) {
            final enterX = (1 - curved.value) * (reverse ? -offset : offset);
            final exitX = secondaryCurved.value * (reverse ? offset : -offset);
            return Opacity(
              opacity: curved.value,
              child: Transform.translate(
                offset: Offset(enterX + exitX, 0),
                child: child,
              ),
            );
          },
        );
      },
    );
  }

  /// Simple fade for tab switches and sub-screens.
  static PageRouteBuilder<T> fade<T>({
    required Widget child,
    RouteSettings? settings,
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: AppDurations.fast,
      reverseTransitionDuration: AppDurations.instant,
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: effectiveCurve(context, AppCurves.enter),
          ),
          child: child,
        );
      },
    );
  }
}

/// Custom transition delegate helpers for go_router if needed later.
Widget buildSharedAxisTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child, {
  bool reverse = false,
}) {
  final reduced = animationsDisabled(context);
  if (reduced) {
    return FadeTransition(opacity: animation, child: child);
  }

  const offset = 24.0;
  final curved = CurvedAnimation(parent: animation, curve: AppCurves.enter);
  final secondaryCurved =
      CurvedAnimation(parent: secondaryAnimation, curve: AppCurves.exit);

  return AnimatedBuilder(
    animation: Listenable.merge([curved, secondaryCurved]),
    builder: (context, _) {
      final enterX = (1 - curved.value) * (reverse ? -offset : offset);
      final exitX = secondaryCurved.value * (reverse ? offset : -offset);
      return Opacity(
        opacity: curved.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(enterX + exitX, 0),
          child: child,
        ),
      );
    },
  );
}
