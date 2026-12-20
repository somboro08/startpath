import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';

/// Two panes separated by a draggable divider. Immediate follow while dragging.
class ResizablePanes extends StatefulWidget {
  const ResizablePanes({
    super.key,
    required this.left,
    required this.right,
    this.initialLeftWidth = 260,
    this.minLeft = 200,
    this.minRight = 320,
    this.maxLeft = 480,
    this.onLeftWidthChanged,
    this.axis = Axis.horizontal,
  });

  final Widget left;
  final Widget right;
  final double initialLeftWidth;
  final double minLeft;
  final double minRight;
  final double maxLeft;
  final ValueChanged<double>? onLeftWidthChanged;
  final Axis axis;

  @override
  State<ResizablePanes> createState() => _ResizablePanesState();
}

class _ResizablePanesState extends State<ResizablePanes> {
  late double _leftWidth;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _leftWidth = widget.initialLeftWidth.clamp(widget.minLeft, widget.maxLeft);
  }

  void _onDrag(DragUpdateDetails details) {
    final delta =
        widget.axis == Axis.horizontal ? details.delta.dx : details.delta.dy;
    setState(() {
      _leftWidth =
          (_leftWidth + delta).clamp(widget.minLeft, widget.maxLeft);
    });
    widget.onLeftWidthChanged?.call(_leftWidth);
  }

  void _reset() {
    setState(() => _leftWidth = widget.initialLeftWidth);
    widget.onLeftWidthChanged?.call(_leftWidth);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    const step = 8.0;
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
        event.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(() {
        _leftWidth =
            (_leftWidth - step).clamp(widget.minLeft, widget.maxLeft);
      });
      widget.onLeftWidthChanged?.call(_leftWidth);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
        event.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(() {
        _leftWidth =
            (_leftWidth + step).clamp(widget.minLeft, widget.maxLeft);
      });
      widget.onLeftWidthChanged?.call(_leftWidth);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final isH = widget.axis == Axis.horizontal;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxForLeft =
            (isH ? constraints.maxWidth : constraints.maxHeight) -
                widget.minRight -
                4;
        final safeLeft =
            _leftWidth.clamp(widget.minLeft, maxForLeft.clamp(widget.minLeft, widget.maxLeft));

        final leftPane = SizedBox(
          width: isH ? safeLeft : null,
          height: isH ? null : safeLeft,
          child: widget.left,
        );

        final divider = Focus(
          onKeyEvent: _onKey,
          child: MouseRegion(
            cursor: isH
                ? SystemMouseCursors.resizeColumn
                : SystemMouseCursors.resizeRow,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: isH ? _onDrag : null,
              onVerticalDragUpdate: isH ? null : _onDrag,
              onHorizontalDragStart: isH ? (_) => setState(() => _dragging = true) : null,
              onHorizontalDragEnd: isH ? (_) => setState(() => _dragging = false) : null,
              onDoubleTap: _reset,
              child: AnimatedContainer(
                duration: _dragging
                    ? Duration.zero
                    : effectiveDuration(context, AppDurations.instant),
                width: isH ? 4 : null,
                height: isH ? null : 4,
                color: _dragging ? AppColors.ink300 : AppColors.ink200,
              ),
            ),
          ),
        );

        final rightPane = Expanded(child: widget.right);

        if (isH) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [leftPane, divider, rightPane],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [leftPane, divider, rightPane],
        );
      },
    );
  }
}
