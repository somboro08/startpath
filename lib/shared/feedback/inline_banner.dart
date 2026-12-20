import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../buttons/app_button.dart';

class InlineBanner extends StatelessWidget {
  const InlineBanner({
    super.key,
    required this.message,
    this.isError = false,
    this.icon,
    this.actions = const [],
  });

  final String message;
  final bool isError;
  final IconData? icon;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.ink50,
        border: Border.all(
          color: isError ? AppColors.danger600 : AppColors.ink200,
          width: AppBorder.thin,
        ),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIcon(
            icon ?? (isError ? AppIcons.warning : AppIcons.info),
            size: 16,
            color: isError ? AppColors.danger600 : AppColors.ink700,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AppText.ui.copyWith(
                color: isError ? AppColors.danger600 : AppColors.ink900,
              ),
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(width: 8),
            ...actions,
          ],
        ],
      ),
    );
  }
}
