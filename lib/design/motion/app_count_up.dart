import 'package:flutter/material.dart';

import 'motion.dart';

/// Counts from 0 (or [begin]) to [value] once when first shown.
class AppCountUp extends StatefulWidget {
  const AppCountUp({
    super.key,
    required this.value,
    this.begin = 0,
    this.duration = AppDurations.countUp,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.fractionDigits = 0,
  });

  final double value;
  final double begin;
  final Duration duration;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final int fractionDigits;

  @override
  State<AppCountUp> createState() => _AppCountUpState();
}

class _AppCountUpState extends State<AppCountUp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _animation;
  bool _played = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = Tween<double>(begin: widget.begin, end: widget.value)
        .animate(CurvedAnimation(parent: _controller, curve: AppCurves.enter));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final d = effectiveDuration(context, widget.duration);
    if (_controller.duration != d) {
      _controller.duration = d;
    }
    if (!_played) {
      _played = true;
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(AppCountUp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _animation = Tween<double>(begin: _animation.value, end: widget.value)
          .animate(CurvedAnimation(parent: _controller, curve: AppCurves.enter));
      _controller
        ..duration = effectiveDuration(context, widget.duration)
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void replay() {
    _controller
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, _) {
          final v = _animation.value;
          final text = widget.fractionDigits > 0
              ? v.toStringAsFixed(widget.fractionDigits)
              : v.round().toString();
          return Text(
            '${widget.prefix}$text${widget.suffix}',
            style: widget.style,
          );
        },
      ),
    );
  }
}
