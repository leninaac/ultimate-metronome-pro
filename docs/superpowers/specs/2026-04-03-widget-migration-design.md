# Widget Design System Migration — Spec

**Date:** 2026-04-03
**Status:** Approved

## Context

After the design system refactor (AppColorPalette + AppThemeColors + AppTextTheme + AppThemes), widgets still have hardcoded values:
- 19 files with `Color(0xFF...)` / `Colors.` / static color constants
- 20 files with string literals (UI text not using AppStringsPortuguese)
- Hardcoded numeric dimensions (height, size, radius, fontSize) not in AppDimens
- Some spacing still raw numbers instead of AppSpacing

Goal: make every widget pull values from the design system so theme switching (dark/light) works correctly and all text/dimensions are centralized.

## What Already Exists

- `AppThemeColors.of(context)` — semantic color tokens
- `AppColorPalette` — raw palette (for const contexts)
- `AppSpacing` — responsive spacing (context-required)
- `AppDimens` — fixed dimensions (const)
- `AppFontSizes`, `AppFontWeights`, `AppFonts` — typography tokens
- `AppStringsPortuguese` — 40 string constants (partially used)
- `AppTextTheme` — TextTheme registered in ThemeData

## Migration Rules

### Colors
- `Color(0xFF...)` in widget → `AppThemeColors.of(context).<token>`
- Static `const Color _x = Color(...)` class fields → remove, use `AppThemeColors.of(context)`
- `Colors.transparent` → keep as-is (semantic, not theme-dependent)
- `Colors.white` / `Colors.black` → `AppThemeColors.of(context).onAccent` or `.background` as appropriate

### Strings
- UI text literals → `AppStringsPortuguese.<constant>`
- Missing constants → add to `app_strings_portuguese.dart` first
- New constants needed: `tapTempo`, `beat`, `bpmControl`, `autoBpm`, `autoBpmSubtitle`, `measuresBeforeChange`, `bpmIncrement`, `playing`, `contagem_regressiva`, `drag_to_close`, `slide_to_adjust`, `start`, `stop`, `pause`, `lap`, `previous_lap`, `hours`, `minutes`, `seconds`

### Dimensions (AppDimens)
- Fixed heights/widths/radii/icon sizes → add constants to `AppDimens` and reference them
- New constants needed: `appBarHeight` (52), `footerHeight` (60), `bottomSheetHandleWidth` (44), `bottomSheetHandleHeight` (5), `iconSizeSmall` (16), `iconSizeMedium` (22), `pillBorderRadius` (14/15), `beatIndicatorSize` (18), `playButtonSize` (26), `circularDisplayRadius` (90/110)

### Spacing
- Raw `SizedBox(height: X)` / `EdgeInsets.all(X)` → `AppSpacing.<name>(context)`
- Only where context is available (build methods)

## Files to Migrate

### Group A — Metronome presentation widgets (new path)
- `lib/features/metronome/presentation/widgets/metronome_auto_bpm_card.dart`
- `lib/features/metronome/presentation/widgets/metronome_beat_indicators.dart`
- `lib/features/metronome/presentation/widgets/metronome_bpm_control_card.dart`
- `lib/features/metronome/presentation/widgets/metronome_circular_display.dart`
- `lib/features/metronome/presentation/widgets/metronome_play_controls.dart`

### Group B — Metronome page
- `lib/features/metronome/presentation/pages/metronome_page.dart` (or presenter path)

### Group C — Modal content widgets
- `lib/features/presenter/widgets/modal_contents/custom_stopwatch_modal_content_widget.dart`
- `lib/features/presenter/widgets/modal_contents/custom_countdown_modal_content_widget.dart`
- `lib/features/presenter/widgets/modal_contents/custom_subdivision_modal_content_widget.dart`
- `lib/features/presenter/widgets/modal_contents/custom_time_signature_modal_content_widget.dart`

### Group D — Shared presenter widgets
- `lib/features/presenter/widgets/bottom_sheet/custom_bottom_sheet_widget.dart`
- `lib/features/presenter/widgets/tabbars/custom_tab_bar_widget.dart`
- Other widgets in `lib/features/presenter/widgets/`

### Group E — AppDimens + AppStringsPortuguese additions
- `lib/design_system/dimens/app_dimens.dart` — add dimension constants
- `lib/design_system/strings/app_strings_portuguese.dart` — add missing strings

## Out of Scope
- Logic/state changes
- Layout restructuring
- Home page (separate task)
- Settings page (separate task)

## Verification
1. `dart analyze lib/` — no errors, only expected deprecation infos
2. `flutter test` — all tests pass
3. No `Color(0xFF` literal remains in migrated files
4. No hardcoded string UI literals remain in migrated files
5. Theme toggle dark↔light renders correctly with new colors