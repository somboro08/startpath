import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';

class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.label,
    this.hint,
    this.enabled = true,
    this.itemLabel,
  });

  final List<T> items;
  final T? value;
  final ValueChanged<T?> onChanged;
  final String? label;
  final String? hint;
  final bool enabled;
  final String Function(T)? itemLabel;

  String _labelOf(T item) =>
      itemLabel != null ? itemLabel!(item) : item.toString();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(label!, style: AppText.uiStrong),
          const SizedBox(height: 4),
        ],
        Container(
          height: AppSizes.field,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: enabled ? AppColors.paper : AppColors.ink50,
            border: Border.all(color: AppColors.ink200, width: AppBorder.thin),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              isDense: true,
              hint: hint != null
                  ? Text(hint!,
                      style: AppText.ui.copyWith(color: AppColors.ink400))
                  : null,
              icon: const AppIcon(AppIcons.chevronDown, size: 16),
              style: AppText.ui,
              dropdownColor: AppColors.paper,
              borderRadius: BorderRadius.circular(AppRadius.md),
              items: items
                  .map(
                    (e) => DropdownMenuItem<T>(
                      value: e,
                      child: Text(_labelOf(e), style: AppText.ui),
                    ),
                  )
                  .toList(),
              onChanged: enabled ? onChanged : null,
            ),
          ),
        ),
      ],
    );
  }
}
