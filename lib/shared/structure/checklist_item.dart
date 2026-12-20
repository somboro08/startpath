import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';
import '../inputs/app_checkbox.dart';

class ChecklistItem extends StatelessWidget {
  const ChecklistItem({
    super.key,
    required this.title,
    required this.done,
    required this.onChanged,
    this.meta,
    this.onMenu,
  });

  final String title;
  final bool done;
  final ValueChanged<bool?> onChanged;
  final String? meta;
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.listRow,
      child: Row(
        children: [
          AppCheckbox(value: done, onChanged: onChanged),
          const SizedBox(width: 8),
          Expanded(
            child: AnimatedDefaultTextStyle(
              duration: effectiveDuration(context, AppDurations.taskValidate),
              style: AppText.ui.copyWith(
                color: done ? AppColors.ink400 : AppColors.ink900,
                decoration: done ? TextDecoration.lineThrough : null,
                decorationColor: AppColors.ink400,
              ),
              child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
          if (meta != null) ...[
            const SizedBox(width: 8),
            Text(meta!, style: AppText.caption.copyWith(color: AppColors.ink500)),
          ],
          if (onMenu != null)
            IconButton(
              icon: const AppIcon(AppIcons.more, size: 16),
              onPressed: onMenu,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            ),
        ],
      ),
    );
  }
}
