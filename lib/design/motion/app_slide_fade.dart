import 'package:flutter/material.dart';

import 'motion.dart';

enum AppSlideDirection { up, down, left, right }

/// Combined slide + fade. Under reduced motion becomes a pure fade.
class AppSlideFade extends StatefulWidget {
  const AppSlideFade({
    super.key,
    required this.child,
    this.direction = AppSlideDirection.up,
    this.distance = 8,
    this.duration = AppDurations.base,
    this.delay = Duration.zero,
    this.curve = AppCurves.enter,
  });

  final Widget child;
  final AppSlideDirection direction;
  final double distance;
  final Duration duration;
  final Duration delay;
  final Curve curve;

  @override
  State<AppSlideFade> createState() => _AppSlideFadeState();
}

class _AppSlideFadeState extends State<AppSlideFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _curved;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _curved = CurvedAnimation(parent: _controller, curve: widget.curve);
    _start();
  }

  void _start() {
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final d = effectiveDuration(context, widget.duration);
    if (_controller.duration != d) {
      _controller.duration = d;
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

  Offset _beginOffset() {
    if (animationsDisabled(context)) return Offset.zero;
    switch (widget.direction) {
      case AppSlideDirection.up:
        return Offset(0, widget.distance);
      case AppSlideDirection.down:
        return Offset(0, -widget.distance);
      case AppSlideDirection.left:
        return Offset(widget.distance, 0);
      case AppSlideDirection.right:
        return Offset(-widget.distance, 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final begin = _beginOffset();
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _curved,
        builder: (context, child) {
          final t = _curved.value;
          return Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset.lerp(begin, Offset.zero, t)!,
              child: child,
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}
