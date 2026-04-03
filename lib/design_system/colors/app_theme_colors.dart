// lib/design_system/colors/app_theme_colors.dart
import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import 'app_color_palette.dart';

/// Semantic color tokens for the app.
/// Access via [AppThemeColors.of(context)].
///
/// Registered as a [ThemeExtension] in [AppThemes.darkTheme] and [AppThemes.lightTheme].
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.background,
    required this.surface,
    required this.card,
    required this.cardExpanded,
    required this.cardExpandedHeader,
    required this.accent,
    required this.onAccent,
    required this.border,
    required this.borderAccent,
    required this.sliderTrackActive,
    required this.sliderTrackInactive,
    required this.inputField,
    required this.dragHandle,
    required this.overlayColor,
    required this.overlayOpacity,
    required this.pickerFade,
    required this.textPrimary,
    required this.textSecondary,
    required this.textInactive,
    required this.toggleActive,
    required this.toggleInactive,
  });

  final Color background;
  final Color surface;
  final Color card;
  final Color cardExpanded;
  final Color cardExpandedHeader;
  final Color accent;
  final Color onAccent;
  final Color border;
  final Color borderAccent;
  final Color sliderTrackActive;
  final Color sliderTrackInactive;
  final Color inputField;
  final Color dragHandle;
  final Color overlayColor;
  final double overlayOpacity;
  final Color pickerFade;
  final Color textPrimary;
  final Color textSecondary;
  final Color textInactive;
  final Color toggleActive;
  final Color toggleInactive;

  static const AppThemeColors dark = AppThemeColors(
    background: AppColorPalette.backgroundDark,
    surface: AppColorPalette.surfaceDark,
    card: AppColorPalette.cardDark,
    cardExpanded: AppColorPalette.cardExpandedDark,
    cardExpandedHeader: AppColorPalette.cardExpandedDark,
    accent: AppColorPalette.accentDark,
    onAccent: Color(0xFFFFFFFF),
    border: AppColorPalette.borderDark,
    borderAccent: AppColorPalette.borderAccentDark,
    sliderTrackActive: AppColorPalette.accentDark,
    sliderTrackInactive: AppColorPalette.sliderTrackDark,
    inputField: AppColorPalette.inputFieldDark,
    dragHandle: AppColorPalette.dragHandleDark,
    overlayColor: Color(0xFF000000),
    overlayOpacity: 0.4,
    pickerFade: AppColorPalette.backgroundDark,
    textPrimary: AppColorPalette.textPrimaryDark,
    textSecondary: AppColorPalette.textSecondaryDark,
    textInactive: AppColorPalette.textInactiveDark,
    toggleActive: AppColorPalette.accentDark,
    toggleInactive: AppColorPalette.borderAccentDark,
  );

  static const AppThemeColors light = AppThemeColors(
    background: AppColorPalette.backgroundLight,
    surface: AppColorPalette.surfaceLight,
    card: AppColorPalette.cardLight,
    cardExpanded: AppColorPalette.cardExpandedLight,
    cardExpandedHeader: AppColorPalette.cardExpandedHeaderLight,
    accent: AppColorPalette.accentLight,
    onAccent: Color(0xFFFFFFFF),
    border: AppColorPalette.borderLight,
    borderAccent: AppColorPalette.borderAccentLight,
    sliderTrackActive: AppColorPalette.accentLight,
    sliderTrackInactive: AppColorPalette.sliderTrackLight,
    inputField: AppColorPalette.inputFieldLight,
    dragHandle: AppColorPalette.dragHandleLight,
    overlayColor: AppColorPalette.backgroundLight,
    overlayOpacity: 0.75,
    pickerFade: AppColorPalette.surfaceLight,
    textPrimary: AppColorPalette.textPrimaryLight,
    textSecondary: AppColorPalette.textSecondaryLight,
    textInactive: AppColorPalette.textInactiveLight,
    toggleActive: AppColorPalette.accentLight,
    toggleInactive: AppColorPalette.borderAccentLight,
  );

  static AppThemeColors of(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeColors>();
    assert(ext != null, 'AppThemeColors not found in Theme. '
        'Add it to ThemeData.extensions.');
    return ext ?? AppThemeColors.dark;
  }

  @override
  AppThemeColors copyWith({
    Color? background,
    Color? surface,
    Color? card,
    Color? cardExpanded,
    Color? cardExpandedHeader,
    Color? accent,
    Color? onAccent,
    Color? border,
    Color? borderAccent,
    Color? sliderTrackActive,
    Color? sliderTrackInactive,
    Color? inputField,
    Color? dragHandle,
    Color? overlayColor,
    double? overlayOpacity,
    Color? pickerFade,
    Color? textPrimary,
    Color? textSecondary,
    Color? textInactive,
    Color? toggleActive,
    Color? toggleInactive,
  }) {
    return AppThemeColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      cardExpanded: cardExpanded ?? this.cardExpanded,
      cardExpandedHeader: cardExpandedHeader ?? this.cardExpandedHeader,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      border: border ?? this.border,
      borderAccent: borderAccent ?? this.borderAccent,
      sliderTrackActive: sliderTrackActive ?? this.sliderTrackActive,
      sliderTrackInactive: sliderTrackInactive ?? this.sliderTrackInactive,
      inputField: inputField ?? this.inputField,
      dragHandle: dragHandle ?? this.dragHandle,
      overlayColor: overlayColor ?? this.overlayColor,
      overlayOpacity: overlayOpacity ?? this.overlayOpacity,
      pickerFade: pickerFade ?? this.pickerFade,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textInactive: textInactive ?? this.textInactive,
      toggleActive: toggleActive ?? this.toggleActive,
      toggleInactive: toggleInactive ?? this.toggleInactive,
    );
  }

  @override
  AppThemeColors lerp(AppThemeColors? other, double t) {
    if (other == null) return this;
    return AppThemeColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardExpanded: Color.lerp(cardExpanded, other.cardExpanded, t)!,
      cardExpandedHeader: Color.lerp(cardExpandedHeader, other.cardExpandedHeader, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderAccent: Color.lerp(borderAccent, other.borderAccent, t)!,
      sliderTrackActive: Color.lerp(sliderTrackActive, other.sliderTrackActive, t)!,
      sliderTrackInactive: Color.lerp(sliderTrackInactive, other.sliderTrackInactive, t)!,
      inputField: Color.lerp(inputField, other.inputField, t)!,
      dragHandle: Color.lerp(dragHandle, other.dragHandle, t)!,
      overlayColor: Color.lerp(overlayColor, other.overlayColor, t)!,
      overlayOpacity: lerpDouble(overlayOpacity, other.overlayOpacity, t)!,
      pickerFade: Color.lerp(pickerFade, other.pickerFade, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textInactive: Color.lerp(textInactive, other.textInactive, t)!,
      toggleActive: Color.lerp(toggleActive, other.toggleActive, t)!,
      toggleInactive: Color.lerp(toggleInactive, other.toggleInactive, t)!,
    );
  }
}
