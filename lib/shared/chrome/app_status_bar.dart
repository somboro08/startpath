import 'package:flutter/material.dart';

import '../../design/design.dart';

class AppStatusBar extends StatelessWidget {
  const AppStatusBar({
    super.key,
    this.left,
    this.center,
    this.right,
  });

  final Widget? left;
  final Widget? center;
  final Widget? right;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.statusBar,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
        color: AppColors.statusSurface,
        border: Border(top: BorderSide(color: AppColors.ink200, width: 1)),
      ),
      child: Row(
        children: [
          if (left != null)
            DefaultTextStyle(
              style: AppText.chrome.copyWith(color: AppColors.ink600),
              child: left!,
            ),
          if (center != null) ...[
            const Spacer(),
            DefaultTextStyle(
              style: AppText.chrome.copyWith(color: AppColors.ink700),
              child: center!,
            ),
            const Spacer(),
          ] else
            const Spacer(),
          if (right != null)
            DefaultTextStyle(
              style: AppText.chrome.copyWith(color: AppColors.ink600),
              child: right!,
            ),
        ],
      ),
    );
  }
}
