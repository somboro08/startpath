import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'motion.dart';

/// Hover background + press scale to 98 % with soft spring return.
/// Cursor becomes click when [onTap] is non-null.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onSecondaryTap,
    this.hoverColor,
    this.borderRadius,
    this.enabled = true,
    this.scaleOnPress = true,
    this.behavior = HitTestBehavior.opaque,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onSecondaryTap;
  final Color? hoverColor;
  final BorderRadius? borderRadius;
  final bool enabled;
  final bool scaleOnPress;
  final HitTestBehavior behavior;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  late Animation<double> _scale;
  bool _hovered = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: AppDurations.press,
      reverseDuration: AppDurations.fast,
    );
    _scale = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(
        parent: _scaleController,
        curve: Curves.easeOut,
        reverseCurve: AppCurves.springSoft,
      ),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (!widget.enabled || !widget.scaleOnPress) return;
    if (animationsDisabled(context)) return;
    _scaleController.forward();
  }

  void _onTapUp(TapUpDetails _) {
    _scaleController.reverse();
  }

  void _onTapCancel() {
    _scaleController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final canTap = widget.enabled && widget.onTap != null;
    final hoverBg = widget.hoverColor;

    Widget child = widget.child;

    if (widget.scaleOnPress) {
      child = ScaleTransition(scale: _scale, child: child);
    }

    if (hoverBg != null || _focused) {
      child = AnimatedContainer(
        duration: effectiveDuration(context, AppDurations.hover),
        curve: AppCurves.enter,
        decoration: BoxDecoration(
          color: _hovered || _focused ? hoverBg : null,
          borderRadius: widget.borderRadius,
        ),
        child: child,
      );
    }

    return FocusableActionDetector(
      enabled: canTap,
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      mouseCursor: canTap ? SystemMouseCursors.click : SystemMouseCursors.basic,
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap?.call();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: widget.behavior,
        onTap: canTap ? widget.onTap : null,
        onSecondaryTap: widget.enabled ? widget.onSecondaryTap : null,
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: child,
      ),
    );
  }
}
