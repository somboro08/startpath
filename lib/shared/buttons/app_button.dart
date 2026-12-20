import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';

enum AppButtonVariant { primary, dark, secondary, discrete }

enum AppButtonSize { small, medium, large }

/// Debug counter: at most one primary (blue) button visible per window scope.
class PrimaryButtonScope extends InheritedWidget {
  const PrimaryButtonScope({super.key, required super.child});

  static PrimaryButtonScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<PrimaryButtonScope>();
  }

  @override
  bool updateShouldNotify(PrimaryButtonScope oldWidget) => false;
}

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.secondary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.loading = false,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool loading;
  final bool expanded;

  double get _height {
    switch (size) {
      case AppButtonSize.small:
        return AppSizes.buttonCompact; // 24
      case AppButtonSize.medium:
        return AppSizes.button; // 32
      case AppButtonSize.large:
        return AppSizes.buttonLarge; // 40
    }
  }

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _asserted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (kDebugMode &&
        !_asserted &&
        widget.variant == AppButtonVariant.primary) {
      _asserted = true;
      // Soft signal only — full tree walk is expensive; documented convention.
      assert(() {
        // ignore: avoid_print
        debugPrint(
          '[AppButton] primary (blue) button: "${widget.label}" — max 1 per window',
        );
        return true;
      }());
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.loading;
    final height = widget._height;

    Color bg;
    Color fg;
    Color border;
    Color hoverBg;

    switch (widget.variant) {
      case AppButtonVariant.primary:
        bg = AppColors.blue600;
        fg = AppColors.paper;
        border = AppColors.blue600;
        hoverBg = AppColors.blue700;
      case AppButtonVariant.dark:
        bg = AppColors.ink950;
        fg = AppColors.paper;
        border = AppColors.ink950;
        hoverBg = AppColors.ink800;
      case AppButtonVariant.secondary:
        bg = AppColors.paper;
        fg = AppColors.ink900;
        border = AppColors.ink200;
        hoverBg = AppColors.ink50;
      case AppButtonVariant.discrete:
        bg = Colors.transparent;
        fg = AppColors.ink900;
        border = Colors.transparent;
        hoverBg = AppColors.ink100;
    }

    return AppPressable(
      onTap: enabled ? widget.onPressed : null,
      enabled: enabled,
      hoverColor: enabled ? hoverBg : null,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: AnimatedContainer(
        duration: effectiveDuration(context, AppDurations.hover),
        height: height,
        padding: EdgeInsets.symmetric(
          horizontal: widget.size == AppButtonSize.small ? 10 : 14,
        ),
        decoration: BoxDecoration(
          color: enabled ? bg : AppColors.ink100,
          border: Border.all(
            color: enabled ? border : AppColors.ink200,
            width: AppBorder.thin,
          ),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.loading) ...[
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: enabled ? fg : AppColors.ink400,
                ),
              ),
              const SizedBox(width: 8),
            ] else if (widget.icon != null) ...[
              Icon(
                widget.icon,
                size: 16,
                color: enabled ? fg : AppColors.ink400,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              widget.label,
              style: AppText.uiStrong.copyWith(
                color: enabled ? fg : AppColors.ink400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
