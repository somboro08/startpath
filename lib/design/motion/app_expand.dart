import 'package:flutter/material.dart';

import 'motion.dart';

/// Animated height expansion / collapse (accordion, tree nodes).
class AppExpand extends StatelessWidget {
  const AppExpand({
    super.key,
    required this.expanded,
    required this.child,
    this.duration = AppDurations.accordion,
    this.curve = AppCurves.move,
    this.alignment = Alignment.topCenter,
  });

  final bool expanded;
  final Widget child;
  final Duration duration;
  final Curve curve;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final d = effectiveDuration(context, duration);
    final c = effectiveCurve(context, curve);
    return ClipRect(
      child: AnimatedAlign(
        duration: d,
        curve: c,
        alignment: alignment,
        heightFactor: expanded ? 1.0 : 0.0,
        child: child,
      ),
    );
  }
}

/// Animated rotation for chevrons (0° → 90°).
class AppRotateChevron extends StatelessWidget {
  const AppRotateChevron({
    super.key,
    required this.expanded,
    required this.child,
    this.duration = AppDurations.treeExpand,
  });

  final bool expanded;
  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final d = effectiveDuration(context, duration);
    return AnimatedRotation(
      turns: expanded ? 0.25 : 0.0, // 90 degrees
      duration: d,
      curve: effectiveCurve(context, AppCurves.move),
      child: child,
    );
  }
}
