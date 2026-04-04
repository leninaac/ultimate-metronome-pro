import 'package:flutter/material.dart';
import '../../design_system/colors/app_color_palette.dart';
import '../../design_system/colors/app_theme_colors.dart';
import '../../design_system/typography/app_text_theme.dart';

class AppThemes {
  AppThemes._();

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: AppColorPalette.accentDark,
      onPrimary: AppColorPalette.accentDark,
      secondary: AppColorPalette.borderAccentDark,
      onSecondary: Color(0xFFFFFFFF),
      surface: AppColorPalette.surfaceDark,
      onSurface: AppColorPalette.textPrimaryDark,
      surfaceContainerHighest: AppColorPalette.cardDark,
      error: AppColorPalette.feedbackError,
      onError: Color(0xFFFFFFFF),
    ),
    extensions: const [AppThemeColors.dark],
    textTheme: AppTextTheme.build(),
    scaffoldBackgroundColor: AppColorPalette.backgroundDark,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColorPalette.surfaceDark,
      foregroundColor: AppColorPalette.accentDark,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: AppColorPalette.cardDark,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColorPalette.borderAccentDark, width: 1),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: AppColorPalette.accentDark,
      inactiveTrackColor: AppColorPalette.sliderTrackDark,
      thumbColor: AppColorPalette.accentDark,
      overlayColor: AppColorPalette.accentDark.withValues(alpha: 0.12),
      valueIndicatorColor: AppColorPalette.accentDark,
      showValueIndicator: ShowValueIndicator.onDrag,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColorPalette.borderDark,
      thickness: 1,
    ),
  );

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: AppColorPalette.accentLight,
      onPrimary: AppColorPalette.accentLight,
      secondary: AppColorPalette.borderAccentLight,
      onSecondary: Color(0xFFFFFFFF),
      surface: AppColorPalette.surfaceLight,
      onSurface: AppColorPalette.textPrimaryLight,
      surfaceContainerHighest: AppColorPalette.cardLight,
      error: AppColorPalette.feedbackError,
      onError: Color(0xFFFFFFFF),
    ),
    extensions: const [AppThemeColors.light],
    textTheme: AppTextTheme.build(),
    scaffoldBackgroundColor: AppColorPalette.backgroundLight,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColorPalette.surfaceLight,
      foregroundColor: AppColorPalette.accentLight,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: AppColorPalette.cardLight,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColorPalette.borderAccentLight, width: 1),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: AppColorPalette.accentLight,
      inactiveTrackColor: AppColorPalette.sliderTrackLight,
      thumbColor: AppColorPalette.accentLight,
      overlayColor: AppColorPalette.accentLight.withValues(alpha: 0.12),
      valueIndicatorColor: AppColorPalette.accentLight,
      showValueIndicator: ShowValueIndicator.onDrag,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColorPalette.borderLight,
      thickness: 1,
    ),
  );
}
