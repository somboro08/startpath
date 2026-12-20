import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';

class AppStepper extends StatelessWidget {
  const AppStepper({
    super.key,
    required this.steps,
    required this.currentIndex,
    this.onStepTap,
  });

  final List<String> steps;
  final int currentIndex;
  final ValueChanged<int>? onStepTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0)
            Expanded(
              child: AnimatedContainer(
                duration: effectiveDuration(context, AppDurations.base),
                height: 2,
                color: i <= currentIndex ? AppColors.ink950 : AppColors.ink200,
              ),
            ),
          _StepDot(
            index: i,
            label: steps[i],
            state: i < currentIndex
                ? _StepState.done
                : (i == currentIndex ? _StepState.current : _StepState.upcoming),
            onTap: onStepTap != null ? () => onStepTap!(i) : null,
          ),
        ],
      ],
    );
  }
}

enum _StepState { done, current, upcoming }

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.index,
    required this.label,
    required this.state,
    this.onTap,
  });

  final int index;
  final String label;
  final _StepState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final filled = state != _StepState.upcoming;
    return AppPressable(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: state == _StepState.current
                  ? AppColors.ink950
                  : (state == _StepState.done
                      ? AppColors.ink950
                      : AppColors.paper),
              border: Border.all(
                color: filled ? AppColors.ink950 : AppColors.ink300,
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: state == _StepState.done
                ? const Icon(Icons.check, size: 12, color: AppColors.paper)
                : state == _StepState.current
                    ? const SizedBox.shrink()
                    : Text(
                        '${index + 1}',
                        style: AppText.caption.copyWith(
                          color: AppColors.ink500,
                          fontSize: 10,
                        ),
                      ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: 72,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(
                color: state == _StepState.current
                    ? AppColors.ink950
                    : AppColors.ink500,
                fontWeight: state == _StepState.current
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
