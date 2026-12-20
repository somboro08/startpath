import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'colors.dart';

/// Resolves the UI font family according to the platform.
/// Windows → Segoe UI Variable (system)
/// macOS  → system font
/// Linux / fallback → Inter (bundled assets)
abstract final class AppFont {
  static String resolve() {
    if (kIsWeb) return 'Inter';
    try {
      if (Platform.isWindows) return 'Segoe UI Variable';
      if (Platform.isMacOS) return '.SF Pro Text'; // system
      return 'Inter';
    } catch (_) {
      return 'Inter';
    }
  }

  static String get family => resolve();
}

/// Text styles matching the design system exactly.
abstract final class AppText {
  static TextStyle get display => TextStyle(
        fontFamily: AppFont.family,
        fontSize: 28,
        height: 36 / 28,
        fontWeight: FontWeight.w600,
        color: AppColors.ink950,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle get title => TextStyle(
        fontFamily: AppFont.family,
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w600,
        color: AppColors.ink950,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle get heading => TextStyle(
        fontFamily: AppFont.family,
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w600,
        color: AppColors.ink950,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle get body => TextStyle(
        fontFamily: AppFont.family,
        fontSize: 14,
        height: 22 / 14,
        fontWeight: FontWeight.w400,
        color: AppColors.ink900,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle get ui => TextStyle(
        fontFamily: AppFont.family,
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w400,
        color: AppColors.ink900,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle get uiStrong => TextStyle(
        fontFamily: AppFont.family,
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w600,
        color: AppColors.ink950,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle get chrome => TextStyle(
        fontFamily: AppFont.family,
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
        color: AppColors.ink900,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle get caption => TextStyle(
        fontFamily: AppFont.family,
        fontSize: 11,
        height: 15 / 11,
        fontWeight: FontWeight.w500,
        color: AppColors.ink500,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
