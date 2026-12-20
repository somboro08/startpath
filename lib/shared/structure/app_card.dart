import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      margin: margin,
      padding: padding ?? const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.paper,
        border: Border.all(color: AppColors.ink200, width: AppBorder.thin),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: child,
    );

    if (onTap == null) return content;

    return AppPressable(
      onTap: onTap,
      hoverColor: AppColors.ink50,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: content,
    );
  }
}
