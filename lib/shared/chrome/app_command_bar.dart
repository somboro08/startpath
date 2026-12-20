import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';
import '../buttons/app_icon_button.dart';

class CommandBarItem {
  const CommandBarItem({
    required this.id,
    required this.label,
    this.icon,
    this.onPressed,
    this.isPrimary = false,
  });

  final String id;
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isPrimary;
}

/// Command bar 40 px: address (left), contextual commands, search/profile (right).
/// Progressive degradation: label+icon → icon only → overflow menu.
class AppCommandBar extends StatelessWidget {
  const AppCommandBar({
    super.key,
    this.leading,
    this.commands = const [],
    this.trailing,
  });

  final Widget? leading;
  final List<CommandBarItem> commands;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.commandBar,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        color: AppColors.chromeSurface,
        border: Border(bottom: BorderSide(color: AppColors.ink200, width: 1)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          // Thresholds for progressive degradation
          final showLabels = width > 900;
          final maxVisible = width > 1100
              ? commands.length
              : (width > 700 ? 4 : (width > 500 ? 2 : 0));

          final visible = commands.take(maxVisible).toList();
          final overflow = commands.skip(maxVisible).toList();

          return Row(
            children: [
              if (leading != null) ...[
                Flexible(child: leading!),
                const SizedBox(width: 8),
              ],
              for (final cmd in visible) ...[
                _CommandButton(item: cmd, showLabel: showLabels),
                const SizedBox(width: 2),
              ],
              if (overflow.isNotEmpty)
                PopupMenuButton<String>(
                  tooltip: 'Plus',
                  padding: EdgeInsets.zero,
                  child: const SizedBox(
                    width: 32,
                    height: 32,
                    child: Center(child: AppIcon(AppIcons.more, size: 16)),
                  ),
                  itemBuilder: (context) => [
                    for (final c in overflow)
                      PopupMenuItem(
                        value: c.id,
                        child: Text(c.label, style: AppText.ui),
                        onTap: c.onPressed,
                      ),
                  ],
                ),
              const Spacer(),
              if (trailing != null) trailing!,
            ],
          );
        },
      ),
    );
  }
}

class _CommandButton extends StatelessWidget {
  const _CommandButton({required this.item, required this.showLabel});

  final CommandBarItem item;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    if (!showLabel && item.icon != null) {
      return AppIconButton(
        icon: item.icon!,
        tooltip: item.label,
        onPressed: item.onPressed,
      );
    }
    return AppPressable(
      onTap: item.onPressed,
      hoverColor: AppColors.ink100,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.icon != null) ...[
              AppIcon(item.icon!, size: 14),
              const SizedBox(width: 4),
            ],
            Text(item.label, style: AppText.chrome),
          ],
        ),
      ),
    );
  }
}
