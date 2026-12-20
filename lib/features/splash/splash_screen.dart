import 'package:flutter/material.dart';

import '../../design/branding.dart';
import '../../design/design.dart';
import '../../design/motion/motion.dart';

/// Startup splash: logo + name, then continues via [onFinished].
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
    this.minDuration = const Duration(milliseconds: 1400),
  });

  final VoidCallback onFinished;
  final Duration minDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: AppDurations.dialogEnter,
    );
    _fade = CurvedAnimation(parent: _c, curve: AppCurves.enter);
    _scale = Tween<double>(begin: 0.96, end: 1).animate(
      CurvedAnimation(parent: _c, curve: AppCurves.enter),
    );
    _c.forward();
    Future<void>.delayed(widget.minDuration, () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = animationsDisabled(context);
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: Center(
        child: FadeTransition(
          opacity: reduce ? const AlwaysStoppedAnimation(1) : _fade,
          child: ScaleTransition(
            scale: reduce ? const AlwaysStoppedAnimation(1) : _scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: Image.asset(
                    AppBranding.iconAsset,
                    width: 96,
                    height: 96,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (_, __, ___) => Container(
                      width: 96,
                      height: 96,
                      color: AppColors.ink950,
                      alignment: Alignment.center,
                      child: Text(
                        'P',
                        style: AppText.title.copyWith(color: AppColors.paper),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                Text(AppBranding.appName, style: AppText.title),
                const SizedBox(height: AppSpace.sm),
                Text(
                  AppBranding.tagline,
                  style: AppText.ui.copyWith(color: AppColors.ink500),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
