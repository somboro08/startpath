import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../buttons/app_icon_button.dart';

class BreadcrumbSegment {
  const BreadcrumbSegment({required this.label, this.onTap});
  final String label;
  final VoidCallback? onTap;
}

class AddressBar extends StatelessWidget {
  const AddressBar({
    super.key,
    required this.segments,
    this.onBack,
    this.onForward,
    this.onUp,
    this.canBack = false,
    this.canForward = false,
  });

  final List<BreadcrumbSegment> segments;
  final VoidCallback? onBack;
  final VoidCallback? onForward;
  final VoidCallback? onUp;
  final bool canBack;
  final bool canForward;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIconButton(
          icon: AppIcons.chevronRight, // visual: back uses mirrored feel
          tooltip: 'Précédent',
          onPressed: canBack ? onBack : null,
          size: 28,
        ),
        AppIconButton(
          icon: AppIcons.chevronRight,
          tooltip: 'Suivant',
          onPressed: canForward ? onForward : null,
          size: 28,
        ),
        AppIconButton(
          icon: AppIcons.chevronDown,
          tooltip: 'Remonter',
          onPressed: onUp,
          size: 28,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.paper,
              border: Border.all(color: AppColors.ink200),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: segments.length,
              separatorBuilder: (_, __) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text('›',
                    style: AppText.chrome.copyWith(color: AppColors.ink400)),
              ),
              itemBuilder: (context, i) {
                final seg = segments[i];
                final isLast = i == segments.length - 1;
                return Center(
                  child: GestureDetector(
                    onTap: seg.onTap,
                    child: Text(
                      seg.label,
                      style: AppText.chrome.copyWith(
                        fontWeight:
                            isLast ? FontWeight.w600 : FontWeight.w400,
                        color: isLast ? AppColors.ink950 : AppColors.ink600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
