import 'package:flutter/material.dart';

import 'app_colors.dart';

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
  );
}
