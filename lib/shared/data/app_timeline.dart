import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';

class TimelineEntry {
  const TimelineEntry({
    required this.id,
    required this.dateLabel,
    required this.title,
    this.summary,
    this.leading,
  });

  final String id;
  final String dateLabel;
  final String title;
  final String? summary;
  final Widget? leading;
}

class AppTimeline extends StatelessWidget {
  const AppTimeline({
    super.key,
    required this.entries,
  });

  final List<TimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    return AppStagger(
      children: [
        for (var i = 0; i < entries.length; i++)
          _TimelineRow(
            entry: entries[i],
            isLast: i == entries.length - 1,
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.entry, required this.isLast});

  final TimelineEntry entry;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 16,
            child: Column(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: const BoxDecoration(
                    color: AppColors.ink400,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 1, color: AppColors.ink200),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.dateLabel,
                    style: AppText.caption.copyWith(color: AppColors.ink500),
                  ),
                  const SizedBox(height: 2),
                  Text(entry.title, style: AppText.uiStrong),
                  if (entry.summary != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      entry.summary!,
                      style: AppText.ui.copyWith(color: AppColors.ink600),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
