import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';

class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.height = 4,
  });

  /// 0.0 – 1.0
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Container(color: AppColors.ink100),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: v),
              duration: effectiveDuration(context, AppDurations.progress),
              curve: AppCurves.move,
              builder: (context, anim, _) {
                return FractionallySizedBox(
                  widthFactor: anim,
                  child: Container(color: AppColors.ink950),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
