import 'package:flutter/material.dart';

/// Design tokens — colors. Only source of Color values in the app.
/// No other Color(0x...) is allowed outside this file.
abstract final class AppColors {
  // Ink scale (≈90 % of the palette)
  static const Color ink950 = Color(0xFF0B0F14);
  static const Color ink900 = Color(0xFF11161C);
  static const Color ink800 = Color(0xFF1A2129);
  static const Color ink700 = Color(0xFF2A333D);
  static const Color ink600 = Color(0xFF3E4A57);
  static const Color ink500 = Color(0xFF5B6875);
  static const Color ink400 = Color(0xFF8793A0);
  static const Color ink300 = Color(0xFFB3BCC6);
  static const Color ink200 = Color(0xFFD5DBE1);
  static const Color ink100 = Color(0xFFE8ECF0);
  static const Color ink50 = Color(0xFFF3F5F7);

  // Content
  static const Color paper = Color(0xFFFFFFFF);

  // Blue (≈10 %, reserved for primary validation / submit buttons only)
  static const Color blue600 = Color(0xFF2D5BFF);
  static const Color blue700 = Color(0xFF2449D6);
  static const Color blue800 = Color(0xFF1C3AAD);
  static const Color blue50 = Color(0xFFEEF2FF);

  // Danger (minimal exception for errors / destructive confirmations)
  static const Color danger600 = Color(0xFFB4443C);

  // Surface aliases
  static const Color chromeSurface = ink50;
  static const Color contentSurface = paper;
  static const Color statusSurface = ink100;
  static const Color selectionBackground = ink100;
  static const Color selectionMarker = ink950;
}
