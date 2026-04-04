# Design System Refactor Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement a two-layer token design system (primitive palette + ThemeExtension) with working light and dark themes, proper M3 ColorScheme semantics, and a TextTheme replacing hardcoded styles.

**Architecture:** `AppColorPalette` holds deduplicated raw hex primitives and public semantic aliases. `AppThemeColors` (ThemeExtension) provides context-aware token access via `AppThemeColors.of(context)`. `AppThemes` wires both into `ThemeData` with correct `ColorScheme` and `TextTheme`.

**Tech Stack:** Flutter 3.x, Material 3, Riverpod (theme notifier already exists), flutter_test for widget tests.

---

## File Map

| Action | File |
|--------|------|
| Create | `lib/design_system/colors/app_color_palette.dart` |
| Create | `lib/design_system/colors/app_theme_colors.dart` |
| Create | `lib/design_system/typography/app_text_theme.dart` |
| Update | `lib/main/themes/app_theme.dart` |
| Update | `lib/design_system/colors/app_colors.dart` (deprecation redirect) |
| Update | `lib/features/presenter/widgets/styles/app_text_styles.dart` (deprecation redirect) |
| Create | `test/design_system/colors/app_theme_colors_test.dart` |

---

## Task 1: Create `AppColorPalette` (two-layer raw palette)

**Files:**
- Create: `lib/design_system/colors/app_color_palette.dart`

- [ ] **Step 1: Create the file with private primitives and public semantic aliases**

```dart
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
  static const Color _borderLight = Color(0xFFE0E0E0);
  static const Color _handleLight = Color(0xFFCCCCCC);

  // ── Shared primitives ────────────────────────────────────────────────────────
  static const Color _error = Color(0xFFB00020);
  static const Color _alert = Color(0xFFFFC107);
  static const Color _success = Color(0xFF28A745);

  // ── Dark semantic aliases ─────────────────────────────────────────────────────
  static const Color backgroundDark = _dark900;
  static const Color surfaceDark = _dark800;
  static const Color cardDark = _dark700;
  static const Color borderDark = _dark700;
  static const Color cardExpandedDark = _dark700teal;
  static const Color borderAccentDark = _tealSubtleDark;
  static const Color sliderTrackDark = _tealSubtleDark;
  static const Color inputFieldDark = _tealSubtleDark;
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
  static const Color borderLight = _borderLight;
  static const Color borderAccentLight = _tealLightMid;
  static const Color sliderTrackLight = _tealSubtleLight;
  static const Color inputFieldLight = _tealInputLight;
  static const Color accentLight = _accentLight;
  static const Color textPrimaryLight = _accentLight;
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
```

- [ ] **Step 2: Run analysis to confirm no issues**

```bash
dart analyze lib/design_system/colors/app_color_palette.dart
```
Expected: `No issues found!`

- [ ] **Step 3: Commit**

```bash
git add lib/design_system/colors/app_color_palette.dart
git commit -m "feat(design-system): add AppColorPalette with two-layer token system"
```

---

## Task 2: Create `AppThemeColors` (ThemeExtension)

**Files:**
- Create: `lib/design_system/colors/app_theme_colors.dart`
- Create: `test/design_system/colors/app_theme_colors_test.dart`

- [ ] **Step 1: Write failing tests first**

```dart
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
```

- [ ] **Step 2: Run tests to confirm they fail**

```bash
flutter test test/design_system/colors/app_theme_colors_test.dart
```
Expected: FAIL — `AppThemeColors` not found.

- [ ] **Step 3: Create the ThemeExtension**

```dart
// lib/design_system/colors/app_theme_colors.dart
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

  // ── Static instances ─────────────────────────────────────────────────────────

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
    textSecondary: AppColorPalette.accentLight,
    textInactive: AppColorPalette.accentLight,
    toggleActive: AppColorPalette.accentLight,
    toggleInactive: AppColorPalette.borderAccentLight,
  );

  // ── Convenience accessor ─────────────────────────────────────────────────────

  static AppThemeColors of(BuildContext context) =>
      Theme.of(context).extension<AppThemeColors>()!;

  // ── ThemeExtension overrides ─────────────────────────────────────────────────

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
```

Note: add `import 'dart:ui' show lerpDouble;` at the top.

- [ ] **Step 4: Run tests to confirm they pass**

```bash
flutter test test/design_system/colors/app_theme_colors_test.dart
```
Expected: All 3 tests PASS.

- [ ] **Step 5: Run full analysis**

```bash
dart analyze lib/design_system/colors/app_theme_colors.dart
```
Expected: `No issues found!`

- [ ] **Step 6: Commit**

```bash
git add lib/design_system/colors/app_theme_colors.dart test/design_system/colors/app_theme_colors_test.dart
git commit -m "feat(design-system): add AppThemeColors ThemeExtension with dark/light tokens"
```

---

## Task 3: Create `AppTextTheme` (TextTheme factory)

**Files:**
- Create: `lib/design_system/typography/app_text_theme.dart`

- [ ] **Step 1: Create the TextTheme factory**

```dart
// lib/design_system/typography/app_text_theme.dart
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
```

- [ ] **Step 2: Run analysis**

```bash
dart analyze lib/design_system/typography/app_text_theme.dart
```
Expected: `No issues found!`

- [ ] **Step 3: Commit**

```bash
git add lib/design_system/typography/app_text_theme.dart
git commit -m "feat(design-system): add AppTextTheme factory"
```

---

## Task 4: Update `AppThemes` (wire ColorScheme + extension + TextTheme)

**Files:**
- Modify: `lib/main/themes/app_theme.dart`

- [ ] **Step 1: Replace the file contents**

```dart
// lib/main/themes/app_theme.dart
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
      onPrimary: Color(0xFFFFFFFF),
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
      onPrimary: Color(0xFFFFFFFF),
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
```

- [ ] **Step 2: Run analysis**

```bash
dart analyze lib/main/themes/app_theme.dart
```
Expected: `No issues found!`

- [ ] **Step 3: Commit**

```bash
git add lib/main/themes/app_theme.dart
git commit -m "feat(design-system): wire AppThemeColors extension and TextTheme into AppThemes"
```

---

## Task 5: Add deprecation redirect to `app_colors.dart`

**Files:**
- Modify: `lib/design_system/colors/app_colors.dart`

- [ ] **Step 1: Replace the file with a redirect**

```dart
// lib/design_system/colors/app_colors.dart
//
// DEPRECATED — use AppThemeColors.of(context) for all color access.
// This file re-exports AppColorPalette aliases to avoid breaking existing code
// during the migration. Remove usages and delete this file once migration is complete.
//
// ignore_for_file: deprecated_member_use_from_same_package
export 'app_color_palette.dart' show AppColorPalette;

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

  // Legacy names — kept only to avoid compile errors during migration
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
```

- [ ] **Step 2: Run full lib analysis to confirm no compile errors from migration**

```bash
dart analyze lib/
```
Expected: Only `deprecated_member_use` infos (no errors).

- [ ] **Step 3: Commit**

```bash
git add lib/design_system/colors/app_colors.dart
git commit -m "chore(design-system): deprecate AppColors, redirect to AppColorPalette"
```

---

## Task 6: Add deprecation redirect to `AppTextStyles`

**Files:**
- Modify: `lib/features/presenter/widgets/styles/app_text_styles.dart`

- [ ] **Step 1: Add deprecation notice at the top of the file**

```dart
// lib/features/presenter/widgets/styles/app_text_styles.dart
//
// DEPRECATED — this file will be removed after widget migration is complete.
// New code should use Theme.of(context).textTheme.bodyMedium (etc.) directly,
// or AppThemeColors.of(context) for color access.
//
// ignore_for_file: deprecated_member_use_from_same_package

import 'package:flutter/material.dart';
import '../../../../design_system/typography/app_font_names.dart';
import '../../../../design_system/typography/app_font_sizes.dart';

@Deprecated('Use Theme.of(context).textTheme instead')
class AppTextStyles {
  AppTextStyles._();

  @Deprecated('Use Theme.of(context).textTheme.bodyMedium')
  static TextStyle appBarTitleTextStyle({required Color color}) {
    return TextStyle(
      fontFamily: AppFonts.montserratFont,
      fontWeight: FontWeight.w600,
      fontSize: AppFontSizes.bodyMedium,
      color: color,
    );
  }

  @Deprecated('Use Theme.of(context).textTheme.displaySmall')
  static TextStyle titleTextStyle({required Color color}) {
    return TextStyle(
      fontFamily: AppFonts.montserratFont,
      fontWeight: FontWeight.w600,
      fontSize: AppFontSizes.displaySmall,
      color: color,
    );
  }

  @Deprecated('Use Theme.of(context).textTheme.headlineMedium')
  static TextStyle subTitleTextStyle({required Color color}) {
    return TextStyle(
      fontFamily: AppFonts.montserratFont,
      fontWeight: FontWeight.w600,
      fontSize: AppFontSizes.headlineMedium,
      color: color,
    );
  }

  @Deprecated('Use Theme.of(context).textTheme.bodyMedium')
  static TextStyle regularTextStyle({required Color color}) {
    return TextStyle(
      fontFamily: AppFonts.montserratFont,
      fontWeight: FontWeight.w600,
      fontSize: AppFontSizes.bodyMedium,
      color: color,
    );
  }

  @Deprecated('Use Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: size)')
  static TextStyle regularTextStyleSizeCustomized({
    required Color color,
    required double size,
  }) {
    return TextStyle(
      fontFamily: AppFonts.montserratFont,
      fontWeight: FontWeight.w600,
      fontSize: size,
      color: color,
    );
  }
}
```

- [ ] **Step 2: Run full lib analysis**

```bash
dart analyze lib/
```
Expected: Only deprecation infos (no errors, no new warnings).

- [ ] **Step 3: Run all tests**

```bash
flutter test
```
Expected: All tests pass.

- [ ] **Step 4: Commit**

```bash
git add lib/features/presenter/widgets/styles/app_text_styles.dart
git commit -m "chore(design-system): deprecate AppTextStyles, point to TextTheme"
```

---

## Verification Checklist

After all tasks complete:

- [ ] `dart analyze lib/` → only deprecation infos, no errors
- [ ] `flutter test` → all tests pass
- [ ] `AppThemeColors.of(context).accent` → `#00E5E5` in dark, `#007A7A` in light
- [ ] `AppThemeColors.of(context).background` → `#0F0F0F` in dark, `#F2F2F2` in light
- [ ] `AppThemes.lightTheme` has `scaffoldBackgroundColor = #F2F2F2` (visually distinct from dark)
- [ ] Theme switch at runtime triggers smooth lerp (no hard cut)