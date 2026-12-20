import 'package:flutter/material.dart';

import '../../design/design.dart';
import 'resizable_panes.dart';

/// List on the left, detail/preview on the right. Below 900 px stacks vertically.
class SplitListDetail extends StatelessWidget {
  const SplitListDetail({
    super.key,
    required this.list,
    required this.detail,
    this.listWidth = 320,
    this.breakpoint = 900,
  });

  final Widget list;
  final Widget detail;
  final double listWidth;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 2, child: list),
              const Divider(height: 1, color: AppColors.ink200),
              Expanded(flex: 3, child: detail),
            ],
          );
        }
        return ResizablePanes(
          initialLeftWidth: listWidth,
          minLeft: 220,
          minRight: 320,
          maxLeft: 480,
          left: list,
          right: detail,
        );
      },
    );
  }
}
