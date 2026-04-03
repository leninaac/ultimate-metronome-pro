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

    testWidgets('lerp interpolates between dark and light', (tester) async {
      final result = AppThemeColors.dark.lerp(AppThemeColors.light, 0.5);
      expect(result, isA<AppThemeColors>());
      expect(result.accent, isNot(AppColorPalette.accentDark));
      expect(result.accent, isNot(AppColorPalette.accentLight));
    });
  });
}
