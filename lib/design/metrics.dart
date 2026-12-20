/// Spacing, radii, borders and fixed sizes from the design system.
abstract final class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

abstract final class AppRadius {
  /// Buttons, fields, list items, tabs
  static const double sm = 4;

  /// Cards, menus
  static const double md = 6;

  /// Internal windows / sheets
  static const double lg = 8;
}

abstract final class AppBorder {
  static const double thin = 1;
  static const double focus = 2;
}

abstract final class AppSizes {
  // Chrome heights
  static const double menuBar = 28;
  static const double commandBar = 40;
  static const double documentTab = 34;
  static const double listRow = 32;
  static const double listRowCompact = 28;
  static const double statusBar = 24;

  // Controls
  static const double button = 32;
  static const double buttonCompact = 24;
  static const double buttonLarge = 40;
  static const double field = 32;
  static const double iconButton = 32;
  static const double iconButtonLarge = 40;

  // Navigation pane
  static const double navDefault = 260;
  static const double navMin = 200;
  static const double navMax = 360;
  static const double navCollapsed = 48;

  // Content
  static const double contentMargin = 24;
  static const double contentMarginNarrow = 16;
  static const double maxReadingWidth = 720;

  // Window minima
  static const double mainWindowMinWidth = 960;
  static const double mainWindowMinHeight = 600;
}
