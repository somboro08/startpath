import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';

class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.value,
    required this.label,
    this.delta,
    this.suffix = '',
  });

  final double value;
  final String label;
  final String? delta;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.paper,
        border: Border.all(color: AppColors.ink200, width: AppBorder.thin),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCountUp(
            value: value,
            style: AppText.title,
            suffix: suffix,
          ),
          const SizedBox(height: 4),
          Text(label, style: AppText.caption.copyWith(color: AppColors.ink500)),
          if (delta != null) ...[
            const SizedBox(height: 2),
            Text(delta!, style: AppText.caption.copyWith(color: AppColors.ink600)),
          ],
        ],
      ),
    );
  }
}
