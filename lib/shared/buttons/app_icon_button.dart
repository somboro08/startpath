import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.size = 32,
    this.iconSize = 16,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      waitDuration: AppDurations.focus,
      child: AppPressable(
        onTap: onPressed,
        enabled: enabled,
        hoverColor: AppColors.ink100,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: Icon(
              icon,
              size: iconSize,
              color: enabled ? AppColors.ink700 : AppColors.ink400,
            ),
          ),
        ),
      ),
    );
  }
}
