import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'colors.dart';
import 'metrics.dart';
import 'typography.dart';

/// Complete light ThemeData — no elevation, no surface tint, flat borders.
ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: AppFont.family,
    scaffoldBackgroundColor: AppColors.contentSurface,
    canvasColor: AppColors.contentSurface,
    dividerColor: AppColors.ink200,
    disabledColor: AppColors.ink300,
    focusColor: AppColors.ink950.withValues(alpha: 0.08),
    hoverColor: AppColors.ink100,
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    splashFactory: NoSplash.splashFactory,
  );

  return base.copyWith(
    colorScheme: const ColorScheme.light(
      primary: AppColors.blue600,
      onPrimary: AppColors.paper,
      secondary: AppColors.ink950,
      onSecondary: AppColors.paper,
      surface: AppColors.paper,
      onSurface: AppColors.ink900,
      error: AppColors.danger600,
      onError: AppColors.paper,
      outline: AppColors.ink200,
    ),
    textTheme: TextTheme(
      displayLarge: AppText.display,
      displayMedium: AppText.title,
      displaySmall: AppText.heading,
      headlineMedium: AppText.heading,
      titleLarge: AppText.title,
      titleMedium: AppText.uiStrong,
      titleSmall: AppText.ui,
      bodyLarge: AppText.body,
      bodyMedium: AppText.ui,
      bodySmall: AppText.caption,
      labelLarge: AppText.uiStrong,
      labelMedium: AppText.ui,
      labelSmall: AppText.chrome,
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: AppColors.chromeSurface,
      foregroundColor: AppColors.ink950,
      titleTextStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.ink950,
        height: 18 / 13,
      ),
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: AppColors.blue600,
        foregroundColor: AppColors.paper,
        disabledBackgroundColor: AppColors.ink200,
        disabledForegroundColor: AppColors.ink400,
        minimumSize: const Size(0, AppSizes.button),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        textStyle: AppText.uiStrong.copyWith(color: AppColors.paper),
      ).copyWith(
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return AppColors.blue800;
          }
          if (states.contains(WidgetState.hovered)) {
            return AppColors.blue700;
          }
          return null;
        }),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        elevation: 0,
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink900,
        disabledForegroundColor: AppColors.ink400,
        minimumSize: const Size(0, AppSizes.button),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        side: const BorderSide(color: AppColors.ink200, width: AppBorder.thin),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        textStyle: AppText.ui,
      ).copyWith(
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused)) {
            return const BorderSide(color: AppColors.ink300, width: AppBorder.thin);
          }
          return const BorderSide(color: AppColors.ink200, width: AppBorder.thin);
        }),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.ink900,
        disabledForegroundColor: AppColors.ink400,
        minimumSize: const Size(0, AppSizes.button),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: AppText.ui,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.paper,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.ink200, width: AppBorder.thin),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.ink200, width: AppBorder.thin),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.ink950, width: AppBorder.focus),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.danger600, width: AppBorder.thin),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.danger600, width: AppBorder.focus),
      ),
      hintStyle: AppText.ui.copyWith(color: AppColors.ink400),
      labelStyle: AppText.ui.copyWith(color: AppColors.ink600),
      errorStyle: AppText.caption.copyWith(color: AppColors.danger600),
      helperStyle: AppText.caption.copyWith(color: AppColors.ink500),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.ink950;
        return AppColors.paper;
      }),
      checkColor: WidgetStateProperty.all(AppColors.paper),
      side: const BorderSide(color: AppColors.ink300, width: AppBorder.thin),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.paper;
        return AppColors.ink300;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.ink950;
        return AppColors.ink200;
      }),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.ink950;
        return AppColors.ink300;
      }),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.ink950,
      linearTrackColor: AppColors.ink100,
      linearMinHeight: 4,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.ink200,
      thickness: AppBorder.thin,
      space: 1,
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: AppColors.ink950,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      textStyle: AppText.chrome.copyWith(color: AppColors.paper),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered)) return 12;
        return 8;
      }),
      thumbColor: WidgetStateProperty.all(AppColors.ink300),
      radius: const Radius.circular(4),
      minThumbLength: 48,
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStateProperty.all(AppColors.paper),
        surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
        shadowColor: WidgetStateProperty.all(Colors.transparent),
        elevation: WidgetStateProperty.all(0),
        side: WidgetStateProperty.all(
          const BorderSide(color: AppColors.ink300, width: AppBorder.thin),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
        padding: WidgetStateProperty.all(const EdgeInsets.symmetric(vertical: 4)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: const BorderSide(color: AppColors.ink300, width: AppBorder.thin),
      ),
      textStyle: AppText.ui,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.ink200, width: AppBorder.thin),
      ),
      titleTextStyle: AppText.title,
      contentTextStyle: AppText.body,
    ),
    cardTheme: CardThemeData(
      color: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: const BorderSide(color: AppColors.ink200, width: AppBorder.thin),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      dense: true,
      minVerticalPadding: 0,
      contentPadding: EdgeInsets.symmetric(horizontal: 12),
      selectedColor: AppColors.ink950,
      selectedTileColor: AppColors.selectionBackground,
      iconColor: AppColors.ink700,
      textColor: AppColors.ink900,
    ),
    // Explicitly kill all elevation / shadow
    shadowColor: Colors.transparent,
    visualDensity: VisualDensity.compact,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );
}
