// lib/design_system/colors/app_colors.dart
//
// DEPRECATED — use AppThemeColors.of(context) for all color access.
// This file re-exports AppColorPalette aliases to avoid breaking existing
// code during migration. Remove usages and delete once migration is complete.
//
// ignore_for_file: deprecated_member_use_from_same_package
import 'package:flutter/material.dart';
import 'app_color_palette.dart';

@Deprecated('Use AppThemeColors.of(context) or AppColorPalette')
class AppColors {
  AppColors._();

  @Deprecated('Use AppColorPalette.backgroundDark')
  static const Color backgroundPrimary = AppColorPalette.backgroundDark;
  @Deprecated('Use AppColorPalette.cardDark')
  static const Color surfaceSecondary = AppColorPalette.cardDark;
  @Deprecated('Use AppThemeColors.of(context).accent')
  static const Color neonCyan = AppColorPalette.accentDark;
  @Deprecated('Use AppThemeColors.of(context).textPrimary')
  static const Color textPrimary = AppColorPalette.textPrimaryDark;
  @Deprecated('Use AppThemeColors.of(context).textSecondary')
  static const Color textSecondary = AppColorPalette.textSecondaryDark;
  @Deprecated('Use AppThemeColors.of(context).textInactive')
  static const Color textInactive = AppColorPalette.textInactiveDark;
  @Deprecated('Use AppColorPalette.feedbackError')
  static const Color feedbackError = AppColorPalette.feedbackError;
  @Deprecated('Use AppColorPalette.feedbackAlert')
  static const Color feedbackAlert = AppColorPalette.feedbackAlert;
  @Deprecated('Use AppColorPalette.feedbackSuccess')
  static const Color feedbackSuccess = AppColorPalette.feedbackSuccess;
  @Deprecated('Remove usage')
  static const Color darkCharcoalColor = Color(0xFF333333);
  @Deprecated('Remove usage')
  static const Color darkCharcoalLightColor = Color(0xFF5C5C5C);
  @Deprecated('Remove usage')
  static const Color darkCharcoalDeepColor = Color(0xFF171717);
  @Deprecated('Remove usage')
  static const Color primaryWhiteColor = Color(0xFFFFFFFF);
  @Deprecated('Remove usage')
  static const Color primaryDeepDarkColor = Color(0xFF1C1C1C);
  @Deprecated('Remove usage')
  static const Color primaryGreyColor = Color(0xFF3C3C3C);
  @Deprecated('Remove usage')
  static const Color primaryGreyLightColor = Color(0xFF5C5C5C);
}
