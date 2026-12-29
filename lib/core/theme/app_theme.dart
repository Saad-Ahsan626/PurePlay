import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

abstract final class AppTheme {
  static const _fontFamily = 'SchibstedGrotesk';

  static final ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    fontFamily: _fontFamily,
    scaffoldBackgroundColor: AppColors.graphite,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.leaderYellow,
      onPrimary: AppColors.graphite,
      secondary: AppColors.leaderYellow,
      onSecondary: AppColors.graphite,
      surface: AppColors.graphite,
      onSurface: AppColors.warmWhite,
      onSurfaceVariant: AppColors.softGrey,
      surfaceContainer: AppColors.raised,
      outlineVariant: AppColors.track,
    ),
    textTheme: const TextTheme(
      // Screen titles
      titleLarge: TextStyle(
        fontSize: 24,
        height: 1.25,
        letterSpacing: 0,
        fontWeight: FontWeight.w500,
        color: AppColors.warmWhite,
      ),
      // Section titles
      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.5,
        letterSpacing: 0,
        fontWeight: FontWeight.w500,
        color: AppColors.warmWhite,
      ),
      // Song and video titles
      bodyLarge: TextStyle(
        fontSize: 16,
        height: 1.5,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: AppColors.warmWhite,
      ),
      // Artists, durations and messages
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.4,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: AppColors.softGrey,
      ),
    ),
    // Yellow is kept for the logo and playback, so controls are warm white.
    iconTheme: const IconThemeData(color: AppColors.warmWhite),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.graphite,
      foregroundColor: AppColors.warmWhite,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.warmWhite,
        foregroundColor: AppColors.graphite,
        minimumSize: const Size(48, 48),
        textStyle: _button,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.warmWhite,
        minimumSize: const Size(48, 48),
        textStyle: _button,
      ),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: AppColors.raised,
      elevation: 0,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.raised,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.graphite
            : AppColors.softGrey,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.warmWhite
            : AppColors.raised,
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.warmWhite,
      inactiveTrackColor: AppColors.track,
      thumbColor: AppColors.warmWhite,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.warmWhite,
      refreshBackgroundColor: AppColors.track,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.warmWhite,
      selectionColor: AppColors.track,
      selectionHandleColor: AppColors.warmWhite,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.raised,
      hintStyle: const TextStyle(color: AppColors.softGrey),
      prefixIconColor: AppColors.softGrey,
      suffixIconColor: AppColors.softGrey,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        borderSide: const BorderSide(color: AppColors.softGrey),
      ),
    ),
  );

  static const _button = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );
}
