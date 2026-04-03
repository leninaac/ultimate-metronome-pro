import 'package:flutter/material.dart';
import 'app_font_names.dart';
import 'app_font_sizes.dart';
import 'app_font_weights.dart';

/// Builds the app [TextTheme].
///
/// Colors are intentionally omitted — Flutter's [ThemeData] injects
/// foreground color from [ColorScheme.onSurface] automatically.
/// Use [AppThemeColors.of(context)] when a specific color is needed.
class AppTextTheme {
  AppTextTheme._();

  static TextTheme build() => TextTheme(
        displaySmall: TextStyle(
          fontFamily: AppFonts.montserratFont,
          fontSize: AppFontSizes.displaySmall,
          fontWeight: AppFontWeights.light,
          letterSpacing: 2.0,
        ),
        headlineMedium: TextStyle(
          fontFamily: AppFonts.montserratFont,
          fontSize: AppFontSizes.headlineMedium,
          fontWeight: AppFontWeights.bold,
        ),
        titleLarge: TextStyle(
          fontFamily: AppFonts.montserratFont,
          fontSize: AppFontSizes.titleLarge,
          fontWeight: AppFontWeights.semiBold,
        ),
        titleSmall: TextStyle(
          fontFamily: AppFonts.montserratFont,
          fontSize: AppFontSizes.titleSmall,
          fontWeight: AppFontWeights.semiBold,
        ),
        bodyLarge: TextStyle(
          fontFamily: AppFonts.montserratFont,
          fontSize: AppFontSizes.bodyLarge,
          fontWeight: AppFontWeights.regular,
        ),
        bodyMedium: TextStyle(
          fontFamily: AppFonts.montserratFont,
          fontSize: AppFontSizes.bodyMedium,
          fontWeight: AppFontWeights.regular,
        ),
        bodySmall: TextStyle(
          fontFamily: AppFonts.montserratFont,
          fontSize: AppFontSizes.bodySmall,
          fontWeight: AppFontWeights.regular,
        ),
        labelSmall: TextStyle(
          fontFamily: AppFonts.modernSansFont,
          fontSize: AppFontSizes.labelSmall,
          fontWeight: AppFontWeights.medium,
          letterSpacing: 1.5,
        ),
      );
}
