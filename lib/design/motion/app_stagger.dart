import 'package:flutter/material.dart';

import 'app_slide_fade.dart';
import 'motion.dart';

/// Cascades up to 6 children with a fixed delay between each.
/// Extra children appear without additional delay.
class AppStagger extends StatelessWidget {
  const AppStagger({
    super.key,
    required this.children,
    this.delayStep = const Duration(milliseconds: 35),
    this.duration = AppDurations.base,
    this.direction = AppSlideDirection.up,
    this.distance = 8,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.min,
  });

  final List<Widget> children;
  final Duration delayStep;
  final Duration duration;
  final AppSlideDirection direction;
  final double distance;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;

  static const int maxStaggered = 6;

  @override
  Widget build(BuildContext context) {
    final reduced = animationsDisabled(context);
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: [
        for (var i = 0; i < children.length; i++)
          AppSlideFade(
            key: ValueKey('stagger_$i'),
            direction: direction,
            distance: distance,
            duration: duration,
            delay: reduced
                ? Duration.zero
                : delayStep * (i < maxStaggered ? i : maxStaggered - 1),
            child: children[i],
          ),
      ],
    );
  }
}
