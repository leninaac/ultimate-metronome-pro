// test/design_system/colors/app_theme_colors_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_color_palette.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';

void main() {
  group('AppThemeColors.of', () {
    testWidgets('resolves dark accent from dark theme', (tester) async {
      late AppThemeColors colors;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: const [AppThemeColors.dark]),
          home: Builder(builder: (context) {
            colors = AppThemeColors.of(context);
            return const SizedBox();
          }),
        ),
      );
      expect(colors.accent, AppColorPalette.accentDark);
    });

    testWidgets('resolves light accent from light theme', (tester) async {
      late AppThemeColors colors;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: const [AppThemeColors.light]),
          home: Builder(builder: (context) {
            colors = AppThemeColors.of(context);
            return const SizedBox();
          }),
        ),
      );
      expect(colors.accent, AppColorPalette.accentLight);
    });

    test('lerp at t=0.5 produces midpoint accent', () {
      final result = AppThemeColors.dark.lerp(AppThemeColors.light, 0.5);
      expect(
        result.accent,
        Color.lerp(AppColorPalette.accentDark, AppColorPalette.accentLight, 0.5),
      );
    });

    test('lerp at t=0 returns dark values', () {
      final result = AppThemeColors.dark.lerp(AppThemeColors.light, 0.0);
      expect(result.accent, AppColorPalette.accentDark);
    });

    test('lerp at t=1 returns light values', () {
      final result = AppThemeColors.dark.lerp(AppThemeColors.light, 1.0);
      expect(result.accent, AppColorPalette.accentLight);
    });

    test('lerp with null returns this', () {
      final result = AppThemeColors.dark.lerp(null, 0.5);
      expect(result.accent, AppColorPalette.accentDark);
    });
  });

  group('AppThemeColors.copyWith', () {
    test('copyWith with no overrides returns equivalent colors', () {
      final result = AppThemeColors.dark.copyWith();
      expect(result.background, AppThemeColors.dark.background);
      expect(result.accent, AppThemeColors.dark.accent);
      expect(result.surface, AppThemeColors.dark.surface);
    });

    test('copyWith overrides only specified fields', () {
      const newAccent = Color(0xFFFF0000);
      final result = AppThemeColors.dark.copyWith(accent: newAccent);
      expect(result.accent, newAccent);
      // All other fields remain from original
      expect(result.background, AppThemeColors.dark.background);
      expect(result.surface, AppThemeColors.dark.surface);
      expect(result.card, AppThemeColors.dark.card);
    });

    test('copyWith from light theme overrides multiple fields', () {
      const newBackground = Color(0xFF001122);
      const newTextPrimary = Color(0xFFAABBCC);
      final result = AppThemeColors.light.copyWith(
        background: newBackground,
        textPrimary: newTextPrimary,
      );
      expect(result.background, newBackground);
      expect(result.textPrimary, newTextPrimary);
      // Untouched fields stay from light
      expect(result.accent, AppThemeColors.light.accent);
    });
  });
}
