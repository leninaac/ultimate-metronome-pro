// lib/design_system/colors/app_color_palette.dart
import 'package:flutter/material.dart';

/// Two-layer color system.
///
/// Layer 1 (private): raw hex primitives — no duplicate values.
/// Layer 2 (public): semantic aliases mapping primitives to roles.
///
/// Widgets must NOT import this file directly.
/// Use [AppThemeColors.of(context)] for all color access.
class AppColorPalette {
  AppColorPalette._();

  // ── Dark primitives ─────────────────────────────────────────────────────────
  static const Color _dark900 = Color(0xFF0F0F0F);
  static const Color _dark800 = Color(0xFF141414);
  static const Color _dark700 = Color(0xFF1E1E1E);
  static const Color _dark700teal = Color(0xFF0D2A2A);
  static const Color _tealSubtleDark = Color(0xFF1E3A3A);
  static const Color _accentDark = Color(0xFF00E5E5);
  static const Color _grey600 = Color(0xFF606060);
  static const Color _grey400 = Color(0xFFA0A0A0);
  static const Color _grey200 = Color(0xFFE0E0E0);
  static const Color _handleDark = Color(0xFF333333);

  // ── Light primitives ─────────────────────────────────────────────────────────
  static const Color _light100 = Color(0xFFF2F2F2);
  static const Color _light0 = Color(0xFFFFFFFF);
  static const Color _light200 = Color(0xFFEBEBEB);
  static const Color _tealFaintLight = Color(0xFFE8F5F5);
  static const Color _tealLightMid = Color(0xFFB2DFDF);
  static const Color _tealSubtleLight = Color(0xFFC8E6E6);
  static const Color _tealInputLight = Color(0xFFD4EEEE);
  static const Color _accentLight = Color(0xFF007A7A);
  static const Color _textPrimaryLight = Color(0xFF007A7A); // same as _accentLight for now
  static const Color _handleLight = Color(0xFFCCCCCC);

  // ── Shared primitives ────────────────────────────────────────────────────────
  static const Color _error = Color(0xFFB00020);
  static const Color _alert = Color(0xFFFFC107);
  static const Color _success = Color(0xFF28A745);

  // ── Dark semantic aliases ─────────────────────────────────────────────────────
  static const Color backgroundDark = _dark900;
  static const Color surfaceDark = _dark800;
  static const Color cardDark  = _dark700;   // intentional: card surface = border in dark theme
  static const Color borderDark = _dark700;  // intentional: see cardDark above
  static const Color cardExpandedDark = _dark700teal;
  static const Color borderAccentDark   = _tealSubtleDark; // intentional: teal elements share muted primitive
  static const Color sliderTrackDark    = _tealSubtleDark; // intentional: see borderAccentDark
  static const Color inputFieldDark     = _tealSubtleDark; // intentional: see borderAccentDark
  static const Color accentDark = _accentDark;
  static const Color textPrimaryDark = _grey200;
  static const Color textSecondaryDark = _grey400;
  static const Color textInactiveDark = _grey600;
  static const Color dragHandleDark = _handleDark;

  // ── Light semantic aliases ────────────────────────────────────────────────────
  static const Color backgroundLight = _light100;
  static const Color surfaceLight = _light0;
  static const Color cardLight = _light200;
  static const Color cardExpandedLight = _tealFaintLight;
  static const Color cardExpandedHeaderLight = _tealLightMid;
  static const Color borderLight = _grey200;
  static const Color borderAccentLight = _tealLightMid;
  static const Color sliderTrackLight = _tealSubtleLight;
  static const Color inputFieldLight = _tealInputLight;
  static const Color accentLight = _accentLight;
  static const Color textPrimaryLight = _textPrimaryLight;
  static const Color textSecondaryLight = _accentLight;
  static const Color textInactiveLight = _accentLight;
  static const Color dragHandleLight = _handleLight;

  // ── Shared semantic aliases ───────────────────────────────────────────────────
  static const Color feedbackError = _error;
  static const Color feedbackAlert = _alert;
  static const Color feedbackSuccess = _success;

  // ── Legacy aliases (kept during migration — do not use in new code) ───────────
  @Deprecated('Use AppThemeColors.of(context).background')
  static const Color backgroundPrimary = _dark900;
  @Deprecated('Use AppThemeColors.of(context).card')
  static const Color surfaceSecondary = _dark700;
  @Deprecated('Use AppThemeColors.of(context).accent')
  static const Color neonCyan = _accentDark;
  @Deprecated('Use AppThemeColors.of(context).textPrimary')
  static const Color textPrimary = _grey200;
  @Deprecated('Use AppThemeColors.of(context).textSecondary')
  static const Color textSecondary = _grey400;
  @Deprecated('Use AppThemeColors.of(context).textInactive')
  static const Color textInactive = _grey600;
}