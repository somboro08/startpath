import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';

class AppTabs extends StatelessWidget {
  const AppTabs({
    super.key,
    required this.tabs,
    required this.index,
    required this.onChanged,
  });

  final List<String> tabs;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.documentTab,
      child: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Divider(height: 1, color: AppColors.ink200),
          ),
          Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                _TabItem(
                  label: tabs[i],
                  selected: i == index,
                  onTap: () => onChanged(i),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      hoverColor: AppColors.ink50,
      child: AnimatedContainer(
        duration: effectiveDuration(context, AppDurations.tabIndicator),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.ink950 : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppText.ui.copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? AppColors.ink950 : AppColors.ink600,
          ),
        ),
      ),
    );
  }
}
