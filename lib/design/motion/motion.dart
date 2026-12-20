import 'package:flutter/animation.dart';
import 'package:flutter/widgets.dart';

/// Durations from the motion design system (03_MOTION.md).
/// Never write a duration in hard-code outside this file.
abstract final class AppDurations {
  static const Duration instant = Duration(milliseconds: 90);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 320);
  static const Duration page = Duration(milliseconds: 360);

  // Catalogue extras
  static const Duration hover = Duration(milliseconds: 120);
  static const Duration press = Duration(milliseconds: 90);
  static const Duration checkbox = Duration(milliseconds: 180);
  static const Duration switchThumb = Duration(milliseconds: 180);
  static const Duration focus = Duration(milliseconds: 150);
  static const Duration progress = Duration(milliseconds: 400);
  static const Duration countUp = Duration(milliseconds: 500);
  static const Duration listInsert = Duration(milliseconds: 220);
  static const Duration listRemove = Duration(milliseconds: 180);
  static const Duration tabIndicator = Duration(milliseconds: 220);
  static const Duration dialogEnter = Duration(milliseconds: 220);
  static const Duration dialogExit = Duration(milliseconds: 150);
  static const Duration toast = Duration(milliseconds: 220);
  static const Duration accordion = Duration(milliseconds: 220);
  static const Duration skeletonSweep = Duration(milliseconds: 1400);
  static const Duration taskValidate = Duration(milliseconds: 200);
  static const Duration generationParagraph = Duration(milliseconds: 150);
  static const Duration generationStagger = Duration(milliseconds: 80);

  // Desktop v2
  static const Duration windowContentFade = Duration(milliseconds: 150);
  static const Duration paneToggle = Duration(milliseconds: 180);
  static const Duration tabAppear = Duration(milliseconds: 160);
  static const Duration tabClose = Duration(milliseconds: 120);
  static const Duration tabReorder = Duration(milliseconds: 150);
  static const Duration treeExpand = Duration(milliseconds: 160);
  static const Duration treeSelect = Duration(milliseconds: 100);
  static const Duration menuFade = Duration(milliseconds: 100);
  static const Duration commandBarCollapse = Duration(milliseconds: 120);
  static const Duration statusFade = Duration(milliseconds: 100);
  static const Duration zoom = Duration(milliseconds: 120);
  static const Duration reducedFade = Duration(milliseconds: 80);
  static const Duration reducedOnly = Duration(milliseconds: 100);
}

/// Curves from the motion design system.
abstract final class AppCurves {
  static const Curve enter = Curves.easeOutCubic;
  static const Curve move = Curves.easeInOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// Spring-like for checkboxes, drag-and-drop settle.
  static const Curve spring = Curves.elasticOut;

  /// Softer spring for press scale return.
  static const Curve springSoft = Curves.easeOutBack;
}

/// Returns a zero (or very short fade) duration when the user prefers reduced motion.
Duration effectiveDuration(BuildContext context, Duration normal) {
  final disable = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  if (disable) {
    if (normal <= AppDurations.instant) return Duration.zero;
    return AppDurations.reducedOnly;
  }
  return normal;
}

/// Curve that becomes linear under reduced motion.
Curve effectiveCurve(BuildContext context, Curve normal) {
  final disable = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  if (disable) return Curves.linear;
  return normal;
}

/// Whether animations should be reduced.
bool animationsDisabled(BuildContext context) {
  return MediaQuery.maybeOf(context)?.disableAnimations ?? false;
}

// Re-exports of motion widgets for convenient import of motion.dart
export 'app_fade_in.dart';
export 'app_slide_fade.dart';
export 'app_stagger.dart';
export 'app_expand.dart';
export 'app_count_up.dart';
export 'app_pressable.dart';
export 'app_skeleton.dart';
export 'page_transitions.dart';
