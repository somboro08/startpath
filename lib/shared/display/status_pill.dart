import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../domain/enums/enums.dart';

/// Status with icon + label — no semantic colors.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.icon,
  });

  final String label;
  final IconData? icon;

  factory StatusPill.task(TaskStatus status) {
    return StatusPill(
      label: switch (status) {
        TaskStatus.todo => 'À faire',
        TaskStatus.inProgress => 'En cours',
        TaskStatus.blocked => 'Bloquée',
        TaskStatus.done => 'Terminée',
      },
      icon: switch (status) {
        TaskStatus.todo => AppIcons.clock,
        TaskStatus.inProgress => AppIcons.play,
        TaskStatus.blocked => AppIcons.warning,
        TaskStatus.done => AppIcons.check,
      },
    );
  }

  factory StatusPill.need(NeedStatus status) {
    return StatusPill(
      label: status == NeedStatus.available ? 'Disponible' : 'Manquant',
      icon: status == NeedStatus.available ? AppIcons.check : AppIcons.flag,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.ink50,
        border: Border.all(color: AppColors.ink200, width: AppBorder.thin),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: AppColors.ink600),
            const SizedBox(width: 4),
          ],
          Text(label, style: AppText.caption.copyWith(color: AppColors.ink700)),
        ],
      ),
    );
  }
}
