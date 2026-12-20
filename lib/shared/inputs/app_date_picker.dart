import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../design/design.dart';
import '../buttons/app_icon_button.dart';
import 'app_text_field.dart';

class AppDatePicker extends StatelessWidget {
  const AppDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.enabled = true,
    this.firstDate,
    this.lastDate,
  });

  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String? label;
  final bool enabled;
  final DateTime? firstDate;
  final DateTime? lastDate;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? now,
      firstDate: firstDate ?? DateTime(now.year - 5),
      lastDate: lastDate ?? DateTime(now.year + 5),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.ink950,
              onPrimary: AppColors.paper,
              surface: AppColors.paper,
              onSurface: AppColors.ink900,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final text = value != null
        ? DateFormat.yMMMd('fr').format(value!)
        : null;
    return AppTextField(
      label: label,
      enabled: enabled,
      controller: TextEditingController(text: text ?? ''),
      hint: 'Choisir une date',
      suffix: AppIconButton(
        icon: AppIcons.calendar,
        tooltip: 'Choisir une date',
        onPressed: enabled ? () => _pick(context) : null,
        size: 28,
      ),
    );
  }
}

class AppTimePicker extends StatelessWidget {
  const AppTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.enabled = true,
  });

  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?> onChanged;
  final String? label;
  final bool enabled;

  Future<void> _pick(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: value ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.ink950,
              onPrimary: AppColors.paper,
              surface: AppColors.paper,
              onSurface: AppColors.ink900,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final text = value?.format(context);
    return AppTextField(
      label: label,
      enabled: enabled,
      controller: TextEditingController(text: text ?? ''),
      hint: 'Choisir une heure',
      suffix: AppIconButton(
        icon: AppIcons.clock,
        tooltip: 'Choisir une heure',
        onPressed: enabled ? () => _pick(context) : null,
        size: 28,
      ),
    );
  }
}
