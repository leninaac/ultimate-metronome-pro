# Design System Refactor — Spec

**Date:** 2026-04-03
**Status:** Approved

## Context

The current design system has several critical problems:
- `lightTheme` and `darkTheme` in `app_theme.dart` are identical — both use dark colors. Light theme does not exist.
- `AppColors` mixes legacy names (`darkCharcoalColor`, `primaryWhiteColor`) with semantic names (`backgroundPrimary`, `textPrimary`).
- `ColorScheme` is semantically wrong: `onPrimary = neonCyan`, `onTertiary = textInactive`, `secondary = backgroundPrimary`.
- `AppTextStyles` lives in `features/presenter/widgets/styles/` (outside design system) and requires a `color` parameter — it fights the theme instead of using it.
- No `TextTheme` defined in `ThemeData` — all text uses hardcoded styles.
- `ThemeData` has no custom token extension — widgets hardcode colors via `MetronomePage._bg`, `MetronomePage._cyan`, etc.

The app has a futuristic aesthetic: neon cyan on near-black (dark), deep teal on near-white (light). Four screens were designed in light theme and a complete token mapping was extracted.

## Approach: ThemeExtension + Proper ColorScheme

Three files change/are created in `lib/design_system/`:

### 1. `lib/design_system/colors/app_color_palette.dart` (replaces `app_colors.dart`)

Two-layer system: **primitive tokens** (raw hex, no duplicates) and **semantic aliases** (map primitives to roles). Existing names (`backgroundPrimary`, `neonCyan`, etc.) kept as aliases during migration.

#### Layer 1 — Primitives (no duplicate hex values)

```
Dark primitives:
  _dark900       #0F0F0F   — near-black background
  _dark800       #141414   — header / surface
  _dark700       #1E1E1E   — card / neutral border
  _dark700teal   #0D2A2A   — expanded card (deep teal dark)
  _tealSubtleDark#1E3A3A   — muted teal: borders, slider track, input field  ← unified from #1E3A3A + #1A3A3A
  _accentDark    #00E5E5   — neon cyan
  _grey600       #606060   — inactive text
  _grey400       #A0A0A0   — secondary text
  _grey200       #E0E0E0   — primary text (dark)
  _handleDark    #333333   — drag handle

Light primitives:
  _light100      #F2F2F2   — near-white background
  _light0        #FFFFFF   — pure white surface
  _light200      #EBEBEB   — card
  _tealFaintLight#E8F5F5   — expanded card body
  _tealLightMid  #B2DFDF   — expanded card header / border accent / toggle off
  _tealSubtleLight#C8E6E6  — slider track inactive
  _tealInputLight#D4EEEE   — input field chip
  _accentLight   #007A7A   — deep teal
  _borderLight   #E0E0E0   — neutral border / divider
  _handleLight   #CCCCCC   — drag handle

Shared:
  _error         #B00020
  _alert         #FFC107
  _success       #28A745
```

#### Layer 2 — Semantic aliases (public, used by AppThemeColors)

```
Dark:
  backgroundDark      → _dark900
  surfaceDark         → _dark800
  cardDark            → _dark700       (same primitive as borderDark — different role)
  borderDark          → _dark700
  cardExpandedDark    → _dark700teal
  borderAccentDark    → _tealSubtleDark (same primitive as sliderTrackInactiveDark)
  sliderTrackDark     → _tealSubtleDark
  inputFieldDark      → _tealSubtleDark
  accentDark          → _accentDark
  textPrimaryDark     → _grey200
  textSecondaryDark   → _grey400
  textInactiveDark    → _grey600
  dragHandleDark      → _handleDark

Light:
  backgroundLight         → _light100
  surfaceLight            → _light0
  cardLight               → _light200
  cardExpandedLight       → _tealFaintLight
  cardExpandedHeaderLight → _tealLightMid
  borderLight             → _borderLight
  borderAccentLight       → _tealLightMid
  sliderTrackLight        → _tealSubtleLight
  inputFieldLight         → _tealInputLight
  accentLight             → _accentLight
  textPrimaryLight        → _accentLight   (all text uses accent at various opacities)
  dragHandleLight         → _handleLight

Shared:
  feedbackError     → _error
  feedbackAlert     → _alert
  feedbackSuccess   → _success
```

### 2. `lib/design_system/colors/app_theme_colors.dart` (new)

A `ThemeExtension<AppThemeColors>` with all semantic tokens. Both `darkColors` and `lightColors` are static factory instances registered in `ThemeData`.

Semantic tokens:
```
background        — app background
surface           — header, bottom sheet background
card              — BPM control card, Auto BPM card
cardExpanded      — expanded Auto BPM card body
cardExpandedHeader— expanded Auto BPM card header strip
accent            — primary interactive color (cyan/teal)
onAccent          — text/icons on accent-filled surfaces (white in dark, white in light)
border            — dividers, neutral borders
borderAccent      — teal-tinted borders and slider tracks
sliderTrackActive — filled portion of slider
sliderTrackInactive— unfilled portion of slider
inputField        — numeric value display chip
dragHandle        — bottom sheet drag pill
overlayColor      — backdrop behind bottom sheets
overlayOpacity    — backdrop opacity (0.4 dark / 0.75 light)
pickerFade        — CupertinoPicker gradient fade color
textPrimary       — primary text
textSecondary     — secondary/hint text
textInactive      — disabled text
toggleActive      — toggle switch ON track
toggleInactive    — toggle switch OFF track
```

Access pattern: `AppThemeColors.of(context).accent`

Convenience static method:
```dart
static AppThemeColors of(BuildContext context) =>
    Theme.of(context).extension<AppThemeColors>()!;
```

Implements `lerp()` for smooth theme transition animations.

### 3. `lib/design_system/typography/app_text_theme.dart` (new)

A `TextTheme` factory using `AppFontSizes`, `AppFontWeights`, and `AppFonts`. The font family and weights are defined here; color is NOT set (Flutter's ThemeData injects foreground color from ColorScheme).

Styles defined:
```
displaySmall  → 45px, w300, Montserrat   (large timer display)
headlineMedium→ 32px, w600, Montserrat   (BPM number)
titleLarge    → 24px, w600, Montserrat   (section headers)
titleSmall    → 20px, w600, Montserrat
bodyLarge     → 18px, w400, Montserrat
bodyMedium    → 16px, w400, Montserrat   (default body)
bodySmall     → 14px, w400, Montserrat
labelSmall    → 12px, w500, Modern Sans  (caps labels: "BEAT 4/4", "CONTROLE DE BPM")
```

### 4. `lib/main/themes/app_theme.dart` (update)

Wire everything together:
- `colorScheme` with correct M3 semantics:
  - `primary` = accent color
  - `onPrimary` = white (text on accent buttons)
  - `surface` = surface color
  - `onSurface` = textPrimary
  - `surfaceContainerHighest` = card color
  - `error` = feedbackError
- Register `AppThemeColors` extension
- Apply `AppTextTheme.build()` as `textTheme`
- `CardTheme`, `SliderTheme`, `AppBarTheme` use tokens from the palette

### 5. `lib/features/presenter/widgets/styles/app_text_styles.dart` (deprecate)

`AppTextStyles` is relocated to `lib/design_system/typography/app_text_styles.dart` and refactored to not require a color parameter — styles use `Theme.of(context).colorScheme` or `AppThemeColors.of(context)`.

The original file is kept during migration with a deprecation comment pointing to the new location.

## File Changes Summary

| File | Action |
|---|---|
| `lib/design_system/colors/app_colors.dart` | Rename → `app_color_palette.dart`, keep aliases |
| `lib/design_system/colors/app_theme_colors.dart` | Create — ThemeExtension |
| `lib/design_system/typography/app_text_theme.dart` | Create — TextTheme factory |
| `lib/design_system/typography/app_text_styles.dart` | Create — refactored styles (no color param) |
| `lib/main/themes/app_theme.dart` | Update — wire ColorScheme + extension + TextTheme |
| `lib/features/presenter/widgets/styles/app_text_styles.dart` | Deprecation comment + redirect |

## Out of Scope

- `AppSpacing` refactor (already in use, separate concern)
- Widget-level migration (replacing hardcoded colors in individual widgets — follow-on task)
- `AppDimens` cleanup

## Verification

1. `dart analyze lib/` — no errors
2. Hot reload with `ThemeMode.light` → app renders correctly with light palette
3. Hot reload with `ThemeMode.dark` → app renders correctly with dark palette
4. Toggle theme at runtime → smooth lerp transition visible
5. `AppThemeColors.of(context).accent` resolves to `#007A7A` in light, `#00E5E5` in dark
6. No widget uses `Theme.of(context).colorScheme.onPrimary` expecting neon cyan (old misuse eliminated)