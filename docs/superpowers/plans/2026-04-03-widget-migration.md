# Widget Design System Migration — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Migrate 15 widget files to use `AppThemeColors.of(context)` tokens, `AppStringsPortuguese` constants, and `AppDimens` values — eliminating all `AppColors` / `Color(0xFF*)` hardcodes so that dark↔light theme switching works correctly.

**Architecture:** Each widget's `build()` extracts `final colors = AppThemeColors.of(context)` once at the top and passes it down. `CustomPainter`s (which have no `BuildContext`) receive colors as constructor parameters. Static const color fields are removed from widget classes and replaced with local variables in `build()`.

**Tech Stack:** Flutter, Riverpod (`flutter_riverpod`), `AppThemeColors` ThemeExtension, `AppDimens`, `AppStringsPortuguese`, `AppThemes.darkTheme` / `lightTheme`.

---

## Color Token Reference

| Hardcoded value | Token |
|---|---|
| `AppColors.neonCyan` | `colors.accent` |
| `Color(0xFF0F0F0F)` | `colors.background` |
| `Color(0xFF141414)` | `colors.surface` |
| `Color(0xFF161616)` | `colors.surface` |
| `Color(0xFF1E1E1E)` | `colors.border` |
| `Color(0xFF1A3A3A)` | `colors.borderAccent` |
| `Color(0xFF1E3A3A)` | `colors.borderAccent` |
| `Color(0xFF444444)` | `colors.dragHandle` |
| `AppColors.darkCharcoalColor` | `colors.dragHandle` |
| `AppColors.darkCharcoalDeepColor` | `colors.surface` |
| slider `inactiveTrackColor: Color(0xFF1E3A3A)` | `colors.sliderTrackInactive` |
| slider `activeTrackColor: AppColors.neonCyan` | `colors.sliderTrackActive` |
| `Colors.white` (text) | `colors.textPrimary` |
| `Colors.white` (indicator) | `colors.accent` |

**`const` rule:** wherever `const` was used on a `TextStyle`, `BoxDecoration`, or `Container` that had `AppColors.neonCyan` as a color, remove the `const` keyword. Widget constructors may remain `const`.

---

## File Map

| File | Change |
|---|---|
| `lib/design_system/dimens/app_dimens.dart` | Add 8 new constants |
| `lib/design_system/strings/app_strings_portuguese.dart` | Add 12 new string constants |
| `lib/features/metronome/presentation/widgets/metronome_auto_bpm_card.dart` | Colors + strings |
| `lib/features/metronome/presentation/widgets/metronome_beat_indicators.dart` | Colors |
| `lib/features/metronome/presentation/widgets/metronome_bpm_control_card.dart` | Colors + strings + dims |
| `lib/features/metronome/presentation/widgets/metronome_circular_display.dart` | Colors + CustomPainter params + strings |
| `lib/features/metronome/presentation/widgets/metronome_play_controls.dart` | Colors + strings |
| `lib/features/metronome/presentation/widgets/buttons/pill_button_widget.dart` | Colors |
| `lib/features/metronome/presentation/pages/metronome_page.dart` | Remove static const Colors, use tokens + dims + strings |
| `lib/features/presenter/widgets/bottom_sheet/custom_bottom_sheet_widget.dart` | Colors |
| `lib/features/presenter/widgets/tabbars/custom_tab_bar_widget.dart` | Colors |
| `lib/features/presenter/widgets/modal_contents/custom_stopwatch_modal_content_widget.dart` | Replace AppTextStyles |
| `lib/features/presenter/widgets/modal_contents/custom_countdown_modal_content_widget.dart` | Replace AppTextStyles + strings |
| `lib/features/presenter/widgets/modal_contents/custom_subdivision_modal_content_widget.dart` | Replace AppTextStyles |
| `lib/features/presenter/widgets/modal_contents/custom_time_signature_modal_content_widget.dart` | Replace AppTextStyles |

---

## Task 0: Foundation — AppDimens + AppStrings

**Files:**
- Modify: `lib/design_system/dimens/app_dimens.dart`
- Modify: `lib/design_system/strings/app_strings_portuguese.dart`

- [ ] **Step 1: Add dimension constants to `app_dimens.dart`**

```dart
class AppDimens {
  AppDimens._();

  // Border
  static const double defaultBorderWidth = 2.0;
  static const double cardBorderRadius = 12.0;

  // Spacing Factors
  static const double playButtonMarginFactor = 0.05;
  static const double beatIndicatorHorizontalPaddingFactor = 0.02;
  static const double beatIndicatorItemPaddingFactor = 0.04;

  // Sizing Factors
  static const double activeBeatIndicatorSizeFactor = 0.75;
  static const double inactiveBeatIndicatorSizeFactor = 0.65;

  // BPM Values
  static const double minBpmSlider = 1.0;
  static const double maxBpmSlider = 300.0;
  static const int minBpmPicker = 20;
  static const int maxBpmPicker = 300;

  // Slider Values
  static const double minMeasuresToChange = 1.0;
  static const double maxMeasuresToChange = 32.0;
  static const double minBpmChangeValue = -20.0;
  static const double maxBpmChangeValue = 20.0;

  // Layout
  static const double appBarHeight = 52.0;
  static const double footerHeight = 60.0;
  static const double iconSizeSmall = 16.0;
  static const double iconSizeMedium = 22.0;
  static const double pillBorderRadius = 14.0;
  static const double beatIndicatorSize = 18.0;
  static const double circularDisplaySize = 220.0;
  static const double circularDisplayInnerSize = 180.0;
}
```

- [ ] **Step 2: Add string constants to `app_strings_portuguese.dart`**

```dart
class AppStringsPortuguese {
  AppStringsPortuguese._();

  static const String appName = 'Ultimate Metronome Pro';

  // Shared Preferences
  static const String storageTypeLocal = 'Local Storage';

  // Andamentos Musicais
  static const String largoTempoString = 'Largo';
  static const String adagioTempoString = 'Adagio';
  static const String andanteTempoString = 'Andante';
  static const String moderatoTempoString = 'Moderato';
  static const String allegroTempoString = 'Allegro';
  static const String prestoTempoString = 'Presto';
  static const String prestissimoTempoString = 'Prestissimo';

  // HomePage
  static const String undefined = 'Indefinido';
  static const String decrementBpm = '-5';
  static const String incrementBpm = '+5';
  static const String changeBpmLabel = 'Mudar BPM: ';
  static const String measuresToChangeLabel = 'Compassos antes da mudança: ';
  static const String bpmIncrementLabel = 'Incremento de BPM: ';
  static const String stopwatch = 'Cronômetro';
  static const String countdown = 'Countdown';

  // Modals
  static const String musicalSignature = 'Assinatura Musical';
  static const String subdivision = 'Subdivisão';
  static const String save = 'Salvar';
  static const String bpmLabel = 'BPM';

  // Settings
  static const String settings = 'Configurações';
  static const String appearance = 'Aparência';
  static const String sounds = 'Sons';
  static const String accentBeat = 'Batida de acento (tempo 1)';
  static const String normalBeat = 'Batidas normais';

  // Metronome Page
  static const String beat = 'BEAT';
  static const String playing = 'TOCANDO';
  static const String tapTempo = 'TAP';
  static const String bpmControl = 'CONTROLE DE BPM';
  static const String slideToAdjust = 'deslize ou toque no círculo para ajustar';
  static const String autoBpm = 'Auto BPM';
  static const String autoBpmSubtitle = 'Incremento automático por compasso';

  // Timer Modals
  static const String contagemRegressiva = 'Contagem Regressiva';
  static const String hours = 'Horas';
  static const String minutes = 'Minutos';
  static const String seconds = 'Segundos';
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/design_system/dimens/app_dimens.dart lib/design_system/strings/app_strings_portuguese.dart
git commit -m "feat(design-system): add AppDimens layout constants and AppStrings metronome/timer entries"
```

---

## Task 1: MetronomeAutoBpmCard + MetronomeBeatIndicators

**Files:**
- Modify: `lib/features/metronome/presentation/widgets/metronome_auto_bpm_card.dart`
- Modify: `lib/features/metronome/presentation/widgets/metronome_beat_indicators.dart`
- Create: `test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart`

- [ ] **Step 1: Write smoke tests (regression guard)**

Create `test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_state.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_auto_bpm_card.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_beat_indicators.dart';
import 'package:ultimate_metronome_pro/main/themes/app_theme.dart';

class _StubMetronomeNotifier extends MetronomeNotifier {
  @override
  MetronomeState build() => const MetronomeState();
}

final _override = metronomeNotifierProvider.overrideWith(() => _StubMetronomeNotifier());

Widget _wrap(Widget child, ThemeData theme) => ProviderScope(
      overrides: [_override],
      child: MaterialApp(theme: theme, home: Scaffold(body: child)),
    );

void main() {
  group('MetronomeAutoBpmCard smoke', () {
    testWidgets('renders with dark theme', (t) async {
      await t.pumpWidget(_wrap(const MetronomeAutoBpmCard(), AppThemes.darkTheme));
      expect(find.byType(MetronomeAutoBpmCard), findsOneWidget);
    });
    testWidgets('renders with light theme', (t) async {
      await t.pumpWidget(_wrap(const MetronomeAutoBpmCard(), AppThemes.lightTheme));
      expect(find.byType(MetronomeAutoBpmCard), findsOneWidget);
    });
  });

  group('MetronomeBeatIndicators smoke', () {
    testWidgets('renders with dark theme', (t) async {
      await t.pumpWidget(_wrap(const MetronomeBeatIndicators(), AppThemes.darkTheme));
      expect(find.byType(MetronomeBeatIndicators), findsOneWidget);
    });
    testWidgets('renders with light theme', (t) async {
      await t.pumpWidget(_wrap(const MetronomeBeatIndicators(), AppThemes.lightTheme));
      expect(find.byType(MetronomeBeatIndicators), findsOneWidget);
    });
  });
}
```

- [ ] **Step 2: Run tests to confirm baseline**

```bash
cd /Users/lenincanuto/src/pessoais/metronomo/code/ultimate-metronome-pro
flutter test test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart
```

Expected: PASS (existing deprecated code still compiles and runs).

- [ ] **Step 3: Migrate `metronome_auto_bpm_card.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/design_system/typography/app_font_names.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';

/// Auto BPM card — toggle to enable automatic BPM increment per measure.
///
/// SVG reference:
///   - Dark card rect (x=186, y=572, w=308, h=56, rx=12)
///   - "Auto BPM" label (12 px, w500)
///   - "Incremento automático por compasso" subtitle (10 px, 50 % opacity)
///   - Toggle switch (rect x=446 y=587 w=36 h=20 rx=10)
class MetronomeAutoBpmCard extends ConsumerWidget {
  const MetronomeAutoBpmCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppThemeColors.of(context);
    final metronome = ref.watch(metronomeNotifierProvider);
    final notifier = ref.read(metronomeNotifierProvider.notifier);
    final enabled = metronome.enableBpmChange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderAccent, width: 1),
      ),
      child: Row(
        children: [
          // Text column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStringsPortuguese.autoBpm,
                  style: TextStyle(
                    fontFamily: AppFonts.modernSansFont,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: colors.accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppStringsPortuguese.autoBpmSubtitle,
                  style: TextStyle(
                    fontFamily: AppFonts.modernSansFont,
                    fontSize: 10,
                    color: colors.accent.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),

          // Toggle
          GestureDetector(
            onTap: () => notifier.configureBpmChange(enabled: !enabled),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 36,
              height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: enabled
                    ? colors.toggleActive.withValues(alpha: 0.25)
                    : colors.toggleInactive,
                border: Border.all(color: colors.accent, width: 1),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                alignment:
                    enabled ? Alignment.centerRight : Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: enabled ? colors.accent : colors.dragHandle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: Migrate `metronome_beat_indicators.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';

/// Row of beat indicator circles matching the SVG design.
/// Beat 1 (downbeat) shows a filled inner circle; remaining beats are hollow.
class MetronomeBeatIndicators extends ConsumerWidget {
  const MetronomeBeatIndicators({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppThemeColors.of(context);
    final metronome = ref.watch(metronomeNotifierProvider);
    final numerator = metronome.numerator;
    final currentBeat = metronome.currentBeat; // -1 when stopped

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label "BEAT  4/4"
        Text(
          '${AppStringsPortuguese.beat}  $numerator/${metronome.denominator}',
          style: TextStyle(
            color: colors.accent,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        // Beat circles
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(numerator, (index) {
            final beat = index + 1;
            final isActive = currentBeat == beat;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: _BeatCircle(
                isActive: isActive,
                accentColor: colors.accent,
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _BeatCircle extends StatelessWidget {
  const _BeatCircle({required this.isActive, required this.accentColor});

  final bool isActive;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    const outerRadius = 18.0;
    const innerRadius = 12.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 80),
      width: outerRadius * 2,
      height: outerRadius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: accentColor.withValues(alpha: isActive ? 1.0 : 0.5),
          width: isActive ? 2.0 : 1.5,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.35),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          width: innerRadius * 2,
          height: innerRadius * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive
                ? accentColor.withValues(alpha: 0.9)
                : Colors.transparent,
          ),
        ),
      ),
    );
  }
}
```

Note: `isDownbeat` parameter removed — it was unused in the original rendering logic.

- [ ] **Step 5: Run tests to confirm migration didn't break anything**

```bash
flutter test test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart
```

Expected: all 4 tests PASS.

- [ ] **Step 6: Commit**

```bash
git add \
  lib/features/metronome/presentation/widgets/metronome_auto_bpm_card.dart \
  lib/features/metronome/presentation/widgets/metronome_beat_indicators.dart \
  test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart
git commit -m "refactor(metronome): migrate AutoBpmCard + BeatIndicators to AppThemeColors tokens"
```

---

## Task 2: MetronomeBpmControlCard + MetronomeCircularDisplay

**Files:**
- Modify: `lib/features/metronome/presentation/widgets/metronome_bpm_control_card.dart`
- Modify: `lib/features/metronome/presentation/widgets/metronome_circular_display.dart`
- Modify: `test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart` (add tests)

- [ ] **Step 1: Add smoke tests for BpmControlCard + CircularDisplay**

Append to `test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart`:

```dart
// Add these imports at the top:
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_bpm_control_card.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_circular_display.dart';

// Add these groups inside main():

  group('MetronomeBpmControlCard smoke', () {
    testWidgets('renders with dark theme', (t) async {
      await t.pumpWidget(_wrap(const MetronomeBpmControlCard(), AppThemes.darkTheme));
      expect(find.byType(MetronomeBpmControlCard), findsOneWidget);
    });
    testWidgets('renders with light theme', (t) async {
      await t.pumpWidget(_wrap(const MetronomeBpmControlCard(), AppThemes.lightTheme));
      expect(find.byType(MetronomeBpmControlCard), findsOneWidget);
    });
  });

  group('MetronomeCircularDisplay smoke', () {
    testWidgets('renders with dark theme', (t) async {
      await t.pumpWidget(_wrap(
        MetronomeCircularDisplay(onTap: () {}),
        AppThemes.darkTheme,
      ));
      expect(find.byType(MetronomeCircularDisplay), findsOneWidget);
    });
    testWidgets('renders with light theme', (t) async {
      await t.pumpWidget(_wrap(
        MetronomeCircularDisplay(onTap: () {}),
        AppThemes.lightTheme,
      ));
      expect(find.byType(MetronomeCircularDisplay), findsOneWidget);
    });
  });
```

- [ ] **Step 2: Run to confirm baseline**

```bash
flutter test test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart
```

Expected: all 8 tests PASS.

- [ ] **Step 3: Migrate `metronome_bpm_control_card.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/design_system/typography/app_font_names.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';

/// BPM control card — slider + ±5 buttons matching the SVG section 4/5.
///
/// SVG reference:
///   - Dark card rect (x=186, y=470, w=308, h=88, rx=12, fill=#161616, stroke=#1e3a3a)
///   - Label "CONTROLE DE BPM" (10px, letter-spacing 1.5)
///   - Circle buttons −5 / +5 (r=18)
///   - Slider track (40–220 BPM) with active segment and thumb circle
///   - Hint text "deslize ou toque no círculo para ajustar"
class MetronomeBpmControlCard extends ConsumerWidget {
  const MetronomeBpmControlCard({super.key});

  static const double _minBpm = 40;
  static const double _maxBpm = 220;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppThemeColors.of(context);
    final metronome = ref.watch(metronomeNotifierProvider);
    final notifier = ref.read(metronomeNotifierProvider.notifier);
    final bpm = metronome.bpm.clamp(_minBpm, _maxBpm);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderAccent, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Section label
          Text(
            AppStringsPortuguese.bpmControl,
            style: TextStyle(
              fontFamily: AppFonts.modernSansFont,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.5,
              color: colors.accent.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 10),

          // ±5 buttons + slider row
          Row(
            children: [
              // −5 button
              _BpmStepButton(
                label: '−5',
                accentColor: colors.accent,
                onPressed: () => notifier.setBpm((bpm - 5).clamp(_minBpm, _maxBpm)),
              ),

              const SizedBox(width: 8),

              // Slider with range labels
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Range labels
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '40',
                          style: TextStyle(
                            fontSize: 9,
                            color: colors.accent.withValues(alpha: 0.4),
                          ),
                        ),
                        Text(
                          '220',
                          style: TextStyle(
                            fontSize: 9,
                            color: colors.accent.withValues(alpha: 0.4),
                          ),
                        ),
                      ],
                    ),
                    // Slider
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3,
                        activeTrackColor: colors.sliderTrackActive,
                        inactiveTrackColor: colors.sliderTrackInactive,
                        thumbColor: colors.accent,
                        thumbShape:
                            const RoundSliderThumbShape(enabledThumbRadius: 8),
                        overlayColor: colors.accent.withValues(alpha: 0.15),
                        overlayShape:
                            const RoundSliderOverlayShape(overlayRadius: 16),
                      ),
                      child: Slider(
                        value: bpm,
                        min: _minBpm,
                        max: _maxBpm,
                        onChanged: (value) => notifier.setBpm(value),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // +5 button
              _BpmStepButton(
                label: '+5',
                accentColor: colors.accent,
                onPressed: () => notifier.setBpm((bpm + 5).clamp(_minBpm, _maxBpm)),
              ),
            ],
          ),

          const SizedBox(height: 4),

          // Gesture hint
          Center(
            child: Text(
              AppStringsPortuguese.slideToAdjust,
              style: TextStyle(
                fontSize: 9,
                color: colors.accent.withValues(alpha: 0.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── ±5 circular step button ──────────────────────────────────────────────────

class _BpmStepButton extends StatelessWidget {
  const _BpmStepButton({
    required this.label,
    required this.accentColor,
    required this.onPressed,
  });

  final String label;
  final Color accentColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: accentColor, width: 1.2),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: accentColor,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Migrate `metronome_circular_display.dart`**

Key changes:
- `_CircularProgressPainter` receives `trackColor` and `arcColor` as constructor params (no `BuildContext` in `paint()`).
- `_TocandoPill` (StatefulWidget) gets colors from `AppThemeColors.of(context)` in `build()`.
- Inner circle color and all accent uses replaced with tokens.

```dart
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_dimens.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/design_system/typography/app_font_names.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';

/// The central circular BPM display with an animated progress arc,
/// BPM value, musical tempo name, time-signature and "TOCANDO" pill.
///
/// Visual mapping from the SVG:
///   - Outer track ring (#1a3a3a)
///   - Animated progress arc (#00E5E5), dash-array ≈ 250/441 → ~57 %
///   - Inner filled circle (#141414 + #00E5E5 border)
///   - BPM number (36 px bold)
///   - "BPM" label (14 px)
///   - Tempo name (13 px, e.g. "Allegro")
///   - Time-signature (11 px, 50 % opacity)
///   - "TOCANDO" pill shown while playing
class MetronomeCircularDisplay extends ConsumerStatefulWidget {
  const MetronomeCircularDisplay({
    super.key,
    required this.onTap,
  });

  /// Called when the circle is tapped (e.g. to open BPM keyboard).
  final VoidCallback onTap;

  @override
  ConsumerState<MetronomeCircularDisplay> createState() =>
      _MetronomeCircularDisplayState();
}

class _MetronomeCircularDisplayState
    extends ConsumerState<MetronomeCircularDisplay>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _doPulse() {
    _pulseController
      ..reset()
      ..forward().then((_) => _pulseController.reverse());
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);
    final metronome = ref.watch(metronomeNotifierProvider);
    final bpm = metronome.bpm;
    final timeSignature = metronome.timeSignature;
    final tempoLabel = metronome.musicalTempo.label;
    final isRunning = metronome.isRunning;

    ref.listen(metronomeNotifierProvider, (prev, next) {
      if (prev?.currentBeat != next.currentBeat && next.isRunning) {
        _doPulse();
      }
    });

    const minBpm = 40.0;
    const maxBpm = 220.0;
    const totalSweep = 2 * math.pi;
    final progress = ((bpm - minBpm) / (maxBpm - minBpm)).clamp(0.0, 1.0);
    final sweepAngle = progress * totalSweep;

    return GestureDetector(
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _pulseAnimation,
        child: SizedBox(
          width: AppDimens.circularDisplaySize,
          height: AppDimens.circularDisplaySize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Track ring + animated arc
              CustomPaint(
                size: const Size(AppDimens.circularDisplaySize, AppDimens.circularDisplaySize),
                painter: _CircularProgressPainter(
                  sweepAngle: sweepAngle,
                  trackColor: colors.borderAccent,
                  arcColor: colors.accent,
                ),
              ),

              // Inner filled circle
              Container(
                width: AppDimens.circularDisplayInnerSize,
                height: AppDimens.circularDisplayInnerSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.surface,
                  border: Border.all(
                    color: colors.accent,
                    width: 2,
                  ),
                ),
              ),

              // BPM + labels inside circle
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // BPM value
                  Text(
                    bpm.toInt().toString(),
                    style: TextStyle(
                      fontFamily: AppFonts.modernSansFont,
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      color: colors.accent,
                    ),
                  ),
                  // "BPM" label
                  Text(
                    AppStringsPortuguese.bpmLabel,
                    style: TextStyle(
                      fontFamily: AppFonts.modernSansFont,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: colors.accent,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // Tempo name
                  Text(
                    tempoLabel,
                    style: TextStyle(
                      fontFamily: AppFonts.modernSansFont,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: colors.accent,
                    ),
                  ),
                  // Time signature
                  Text(
                    timeSignature.replaceAll('/', ' / '),
                    style: TextStyle(
                      fontFamily: AppFonts.modernSansFont,
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: colors.accent.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // "TOCANDO" pill – shown only while running
                  AnimatedOpacity(
                    opacity: isRunning ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: _TocandoPill(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── "TOCANDO" status pill ────────────────────────────────────────────────────

class _TocandoPill extends StatefulWidget {
  @override
  State<_TocandoPill> createState() => _TocandoPillState();
}

class _TocandoPillState extends State<_TocandoPill>
    with SingleTickerProviderStateMixin {
  late AnimationController _dotController;

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _dotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: colors.accent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _dotController,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: colors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            AppStringsPortuguese.playing,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: colors.accent,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Circular progress arc painter ───────────────────────────────────────────

class _CircularProgressPainter extends CustomPainter {
  const _CircularProgressPainter({
    required this.sweepAngle,
    required this.trackColor,
    required this.arcColor,
  });

  final double sweepAngle;
  final Color trackColor;
  final Color arcColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Track ring
    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    // Animated progress arc — starts from top (-π/2)
    if (sweepAngle > 0) {
      final arcPaint = Paint()
        ..color = arcColor
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, arcPaint);
    }
  }

  @override
  bool shouldRepaint(_CircularProgressPainter old) =>
      old.sweepAngle != sweepAngle ||
      old.trackColor != trackColor ||
      old.arcColor != arcColor;
}
```

- [ ] **Step 5: Run tests**

```bash
flutter test test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart
```

Expected: all 8 tests PASS.

- [ ] **Step 6: Commit**

```bash
git add \
  lib/features/metronome/presentation/widgets/metronome_bpm_control_card.dart \
  lib/features/metronome/presentation/widgets/metronome_circular_display.dart \
  test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart
git commit -m "refactor(metronome): migrate BpmControlCard + CircularDisplay to AppThemeColors tokens"
```

---

## Task 3: MetronomePlayControls + PillButtonWidget

**Files:**
- Modify: `lib/features/metronome/presentation/widgets/metronome_play_controls.dart`
- Modify: `lib/features/metronome/presentation/widgets/buttons/pill_button_widget.dart`
- Modify: `test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart` (add tests)

- [ ] **Step 1: Add smoke tests for PlayControls + PillButton**

Append to `test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart`:

```dart
// Add imports at top:
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_play_controls.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/buttons/pill_button_widget.dart';

// Add groups inside main():

  group('MetronomePlayControls smoke', () {
    testWidgets('renders with dark theme', (t) async {
      await t.pumpWidget(_wrap(const MetronomePlayControls(), AppThemes.darkTheme));
      expect(find.byType(MetronomePlayControls), findsOneWidget);
    });
    testWidgets('renders with light theme', (t) async {
      await t.pumpWidget(_wrap(const MetronomePlayControls(), AppThemes.lightTheme));
      expect(find.byType(MetronomePlayControls), findsOneWidget);
    });
  });

  group('PillButtonWidget smoke', () {
    testWidgets('renders with dark theme', (t) async {
      await t.pumpWidget(_wrap(
        PillButtonWidget(onTap: () {}, child: const Text('TEST')),
        AppThemes.darkTheme,
      ));
      expect(find.byType(PillButtonWidget), findsOneWidget);
    });
    testWidgets('renders with light theme', (t) async {
      await t.pumpWidget(_wrap(
        PillButtonWidget(onTap: () {}, child: const Text('TEST')),
        AppThemes.lightTheme,
      ));
      expect(find.byType(PillButtonWidget), findsOneWidget);
    });
  });
```

- [ ] **Step 2: Run to confirm baseline**

```bash
flutter test test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart
```

Expected: all 12 tests PASS.

- [ ] **Step 3: Migrate `metronome_play_controls.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';

/// Play / Stop button and TAP TEMPO button — central action row.
///
/// SVG reference:
///   - Circle border button with a play triangle (cx=340, cy=430, r=26)
///   - TAP rounded rect to the right (x=390, y=416, w=70, h=28, rx=14)
class MetronomePlayControls extends ConsumerWidget {
  const MetronomePlayControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppThemeColors.of(context);
    final metronome = ref.watch(metronomeNotifierProvider);
    final notifier = ref.read(metronomeNotifierProvider.notifier);
    final isRunning = metronome.isRunning;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Play / Stop button
        GestureDetector(
          onTap: isRunning ? notifier.stop : notifier.start,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isRunning
                  ? colors.accent.withValues(alpha: 0.15)
                  : Colors.transparent,
              border: Border.all(
                color: colors.accent,
                width: 1.5,
              ),
              boxShadow: isRunning
                  ? [
                      BoxShadow(
                        color: colors.accent.withValues(alpha: 0.3),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: isRunning
                    ? Icon(
                        Icons.stop_rounded,
                        key: const ValueKey('stop'),
                        color: colors.accent,
                        size: 28,
                      )
                    : Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          key: const ValueKey('play'),
                          color: colors.accent,
                          size: 28,
                        ),
                      ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 24),

        // TAP TEMPO button
        _TapTempoButton(),
      ],
    );
  }
}

// ── Tap Tempo Button ─────────────────────────────────────────────────────────

class _TapTempoButton extends ConsumerStatefulWidget {
  @override
  ConsumerState<_TapTempoButton> createState() => _TapTempoButtonState();
}

class _TapTempoButtonState extends ConsumerState<_TapTempoButton> {
  final List<DateTime> _taps = [];

  void _onTap() {
    final now = DateTime.now();
    _taps.add(now);
    _taps.removeWhere(
      (t) => now.difference(t).inMilliseconds > 3000,
    );

    if (_taps.length >= 2) {
      double totalMs = 0;
      for (int i = 1; i < _taps.length; i++) {
        totalMs += _taps[i].difference(_taps[i - 1]).inMilliseconds;
      }
      final avgMs = totalMs / (_taps.length - 1);
      final bpm = (60000 / avgMs).clamp(40.0, 220.0);
      ref.read(metronomeNotifierProvider.notifier).setBpm(bpm);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);
    return GestureDetector(
      onTap: _onTap,
      child: Container(
        width: 70,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: colors.accent.withValues(alpha: 0.6),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            AppStringsPortuguese.tapTempo,
            style: TextStyle(
              color: colors.accent.withValues(alpha: 0.8),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Migrate `pill_button_widget.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_dimens.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';

class PillButtonWidget extends StatelessWidget {
  const PillButtonWidget({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 28,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.medium(context)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimens.pillBorderRadius),
          border: Border.all(
            color: colors.accent.withValues(alpha: 0.6),
            width: 1,
          ),
        ),
        child: Center(child: child),
      ),
    );
  }
}
```

- [ ] **Step 5: Run tests**

```bash
flutter test test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart
```

Expected: all 12 tests PASS.

- [ ] **Step 6: Commit**

```bash
git add \
  lib/features/metronome/presentation/widgets/metronome_play_controls.dart \
  lib/features/metronome/presentation/widgets/buttons/pill_button_widget.dart \
  test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart
git commit -m "refactor(metronome): migrate PlayControls + PillButton to AppThemeColors tokens"
```

---

## Task 4: MetronomePage

**Files:**
- Modify: `lib/features/metronome/presentation/pages/metronome_page.dart`

Key changes:
- Remove `static const Color _bg`, `_headerBg`, `_divider`, `_cyan` from `MetronomePage`
- Remove `static const Color _cyan` from `_MetronomeSignatureRow`
- Each private widget class reads `AppThemeColors.of(context)` directly in `build()`

- [ ] **Step 1: Migrate `metronome_page.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:ultimate_metronome_pro/consts/musical_signatures/app_musical_signatures.dart';
import 'package:ultimate_metronome_pro/core/enums/musical_notes_enum.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_dimens.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/design_system/typography/app_font_names.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/buttons/pill_button_widget.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_auto_bpm_card.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_beat_indicators.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_bpm_control_card.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_circular_display.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_play_controls.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/bottom_sheet/custom_bottom_sheet_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_countdown_modal_content_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_stopwatch_modal_content_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_subdivision_modal_content_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_time_signature_modal_content_widget.dart';

import '../../../../app/router/route_names.dart';

/// Main metronome screen — pixel-faithful translation of `metronome_screen1_main.svg`.
///
/// Layout (top → bottom):
///   AppBar  : hamburger | "Ultimate Metronome Pro" | settings ⚙
///   Beats   : BEAT 4/4 row of N circles
///   Display : Central circular BPM ring with arc, tempo, TOCANDO pill
///   Actions : Play/Stop circle + TAP button
///   BPM Card: slider + ±5 buttons + range labels
///   Auto BPM: toggle card
///   Footer  : ⏱ Cronômetro  |  ⏳ Countdown tab buttons
class MetronomePage extends ConsumerWidget {
  const MetronomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppThemeColors.of(context);
    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: [
          // ── App Bar ───────────────────────────────────────────────────────
          _MetronomeAppBar(),

          // ── Scrollable body ───────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.medium(context),
              ),
              child: Column(
                children: [
                  SizedBox(height: AppSpacing.medium(context)),
                  const MetronomeBeatIndicators(),
                  SizedBox(height: AppSpacing.medium(context)),
                  const _MetronomeSignatureRow(),
                  SizedBox(height: AppSpacing.medium(context)),
                  MetronomeCircularDisplay(
                    onTap: () => _showTimeSignatureDialog(context),
                  ),
                  SizedBox(height: AppSpacing.large(context)),
                  const MetronomePlayControls(),
                  SizedBox(height: AppSpacing.medium(context)),
                  const MetronomeBpmControlCard(),
                  SizedBox(height: AppSpacing.small(context)),
                  const MetronomeAutoBpmCard(),
                  SizedBox(height: AppSpacing.medium(context)),
                ],
              ),
            ),
          ),

          // ── Footer Divider ────────────────────────────────────────────────
          Divider(color: colors.border, height: 1, thickness: 1),

          // ── Footer nav bar ────────────────────────────────────────────────
          _MetronomeFooterNav(),
        ],
      ),
    );
  }

  void _showTimeSignatureDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (_) => const Dialog(child: CustomTimeSignatureModalContentWidget()),
    );
  }
}

// ── App Bar ──────────────────────────────────────────────────────────────────

class _MetronomeAppBar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppThemeColors.of(context);
    return SafeArea(
      bottom: false,
      child: Container(
        height: AppDimens.appBarHeight,
        color: colors.surface,
        child: Row(
          children: [
            IconButton(
              icon: Icon(
                Icons.menu,
                color: colors.accent,
                size: AppDimens.iconSizeMedium,
              ),
              onPressed: () => Scaffold.of(context).openDrawer(),
              tooltip: 'Menu',
            ),
            Expanded(
              child: Text(
                AppStringsPortuguese.appName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppFonts.modernSansFont,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.accent,
                ),
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.settings_outlined,
                color: colors.accent,
                size: AppDimens.iconSizeMedium,
              ),
              onPressed: () => context.push(RouteNames.settings),
              tooltip: AppStringsPortuguese.settings,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Footer Navigation ────────────────────────────────────────────────────────

class _MetronomeFooterNav extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppThemeColors.of(context);
    return SafeArea(
      top: false,
      child: Container(
        height: AppDimens.footerHeight,
        color: colors.background,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.large(context)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _FooterNavButton(
              icon: Icons.timer_outlined,
              label: AppStringsPortuguese.stopwatch,
              isActive: true,
              onTap: () => showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                builder: (context) => const CustomBottomSheetWidget(
                  content: CustomStopwatchModalContentWidget(),
                ),
              ),
            ),
            _FooterNavButton(
              icon: Icons.hourglass_bottom_outlined,
              label: AppStringsPortuguese.countdown,
              isActive: false,
              onTap: () => showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                builder: (context) => const CustomBottomSheetWidget(
                  content: CustomCountdownModalContentWidget(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterNavButton extends StatelessWidget {
  const _FooterNavButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);
    final color = colors.accent.withValues(alpha: isActive ? 1.0 : 0.5);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.medium(context),
          vertical: AppSpacing.extraSmall(context),
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: AppDimens.iconSizeSmall),
            SizedBox(width: AppSpacing.extraSmall(context)),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppFonts.modernSansFont,
                fontSize: 12,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Time Signature + Subdivision pill buttons ────────────────────────────────

/// Row with two pill-shaped buttons matching the TAP button style.
/// Left  → opens Time Signature dialog (shows current numerator/denominator).
/// Right → opens Subdivision dialog (shows current subdivision note icon).
class _MetronomeSignatureRow extends ConsumerWidget {
  const _MetronomeSignatureRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppThemeColors.of(context);
    final metronome = ref.watch(metronomeNotifierProvider);

    final subdivisionIndex = AppMusicalSignatures
        .kAppSubdivisionMusicalSignature
        .indexOf(metronome.subdivision)
        .clamp(0, kSubdivisionNoteIcons.length - 1);
    final subdivisionIcon = musicalNoteIconString(
      kSubdivisionNoteIcons[subdivisionIndex],
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // ── Compasso / Time Signature ──────────────────────────────────────
        PillButtonWidget(
          onTap: () => showDialog(
            context: context,
            builder: (_) => const Dialog(
              child: CustomTimeSignatureModalContentWidget(),
            ),
          ),
          child: Text(
            metronome.timeSignature,
            style: TextStyle(
              fontFamily: AppFonts.modernSansFont,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colors.accent,
            ),
          ),
        ),

        SizedBox(width: AppSpacing.medium(context)),

        // ── Subdivisão ────────────────────────────────────────────────────
        PillButtonWidget(
          onTap: () => showDialog(
            context: context,
            builder: (_) => const Dialog(
              child: CustomSubdivisionModalContentWidget(),
            ),
          ),
          child: subdivisionIcon.isNotEmpty
              ? SvgPicture.asset(
                  subdivisionIcon,
                  width: 22,
                  height: 22,
                  colorFilter: ColorFilter.mode(colors.accent, BlendMode.srcIn),
                )
              : Icon(Icons.music_note, color: colors.accent, size: 18),
        ),
      ],
    );
  }
}
```

- [ ] **Step 2: Run all smoke tests**

```bash
flutter test test/features/metronome/presentation/widgets/metronome_widgets_smoke_test.dart
```

Expected: all 12 tests PASS.

- [ ] **Step 3: Commit**

```bash
git add lib/features/metronome/presentation/pages/metronome_page.dart
git commit -m "refactor(metronome): migrate MetronomePage to AppThemeColors, AppDimens, AppStrings"
```

---

## Task 5: CustomBottomSheetWidget + CustomTabBarWidget

**Files:**
- Modify: `lib/features/presenter/widgets/bottom_sheet/custom_bottom_sheet_widget.dart`
- Modify: `lib/features/presenter/widgets/tabbars/custom_tab_bar_widget.dart`
- Create: `test/features/presenter/widgets/presenter_widgets_smoke_test.dart`

- [ ] **Step 1: Write smoke tests**

Create `test/features/presenter/widgets/presenter_widgets_smoke_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/bottom_sheet/custom_bottom_sheet_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/tabbars/custom_tab_bar_widget.dart';
import 'package:ultimate_metronome_pro/main/themes/app_theme.dart';

Widget _wrap(Widget child, ThemeData theme) => MaterialApp(
      theme: theme,
      home: Scaffold(body: child),
    );

void main() {
  group('CustomBottomSheetWidget smoke', () {
    testWidgets('renders with dark theme', (t) async {
      await t.pumpWidget(_wrap(
        const CustomBottomSheetWidget(content: Text('test')),
        AppThemes.darkTheme,
      ));
      expect(find.byType(CustomBottomSheetWidget), findsOneWidget);
    });
    testWidgets('renders with light theme', (t) async {
      await t.pumpWidget(_wrap(
        const CustomBottomSheetWidget(content: Text('test')),
        AppThemes.lightTheme,
      ));
      expect(find.byType(CustomBottomSheetWidget), findsOneWidget);
    });
  });

  group('CustomTabBarWidget smoke', () {
    testWidgets('renders with dark theme', (t) async {
      await t.pumpWidget(_wrap(
        SizedBox(
          height: 300,
          child: CustomTabBarWidget(
            title: 'Test',
            tabLength: 2,
            firstTabTitle: 'Tab 1',
            secondTabTitle: 'Tab 2',
            firstTabContent: const Text('Content 1'),
            secondTabContent: const Text('Content 2'),
          ),
        ),
        AppThemes.darkTheme,
      ));
      expect(find.byType(CustomTabBarWidget), findsOneWidget);
    });
    testWidgets('renders with light theme', (t) async {
      await t.pumpWidget(_wrap(
        SizedBox(
          height: 300,
          child: CustomTabBarWidget(
            title: 'Test',
            tabLength: 2,
            firstTabTitle: 'Tab 1',
            secondTabTitle: 'Tab 2',
            firstTabContent: const Text('Content 1'),
            secondTabContent: const Text('Content 2'),
          ),
        ),
        AppThemes.lightTheme,
      ));
      expect(find.byType(CustomTabBarWidget), findsOneWidget);
    });
  });
}
```

- [ ] **Step 2: Run to confirm baseline**

```bash
flutter test test/features/presenter/widgets/presenter_widgets_smoke_test.dart
```

Expected: all 4 tests PASS.

- [ ] **Step 3: Migrate `custom_bottom_sheet_widget.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';

class CustomBottomSheetWidget extends StatelessWidget {
  final Widget content;

  const CustomBottomSheetWidget({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);
    return Padding(
      padding: const EdgeInsets.all(10),
      child: SingleChildScrollView(
        child: Container(
          width: MediaQuery.of(context).size.width,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.3,
          ),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: content,
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Migrate `custom_tab_bar_widget.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';

class CustomTabBarWidget extends StatefulWidget {
  final String title;
  final int tabLength;
  final Widget firstTabContent;
  final Widget secondTabContent;
  final Widget? thirdTabContent;
  final String firstTabTitle;
  final String secondTabTitle;
  final String? thirdTabTitle;

  const CustomTabBarWidget({
    super.key,
    required this.title,
    required this.tabLength,
    required this.firstTabContent,
    required this.secondTabContent,
    required this.firstTabTitle,
    required this.secondTabTitle,
    this.thirdTabTitle,
    this.thirdTabContent,
  });

  @override
  State<CustomTabBarWidget> createState() => _CustomTabBarWidgetState();
}

class _CustomTabBarWidgetState extends State<CustomTabBarWidget>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;

  @override
  void initState() {
    _tabController = TabController(length: widget.tabLength, vsync: this);
    super.initState();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TabBar(
          dividerColor: colors.surface,
          indicatorColor: colors.accent,
          indicatorSize: TabBarIndicatorSize.tab,
          dividerHeight: 2,
          controller: _tabController,
          tabs: [
            Tab(
              child: Text(
                widget.firstTabTitle,
                style: TextStyle(color: colors.textPrimary),
              ),
            ),
            Tab(
              child: Text(
                widget.secondTabTitle,
                style: TextStyle(color: colors.textPrimary),
              ),
            ),
          ],
          onTap: (index) {
            setState(() {
              _tabController?.index = index;
            });
          },
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              widget.firstTabContent,
              widget.secondTabContent,
            ],
          ),
        ),
      ],
    );
  }
}
```

- [ ] **Step 5: Run tests**

```bash
flutter test test/features/presenter/widgets/presenter_widgets_smoke_test.dart
```

Expected: all 4 tests PASS.

- [ ] **Step 6: Commit**

```bash
git add \
  lib/features/presenter/widgets/bottom_sheet/custom_bottom_sheet_widget.dart \
  lib/features/presenter/widgets/tabbars/custom_tab_bar_widget.dart \
  test/features/presenter/widgets/presenter_widgets_smoke_test.dart
git commit -m "refactor(presenter): migrate BottomSheet + TabBar to AppThemeColors tokens"
```

---

## Task 6: Modal Content Widgets — Replace AppTextStyles

**Files:**
- Modify: `lib/features/presenter/widgets/modal_contents/custom_stopwatch_modal_content_widget.dart`
- Modify: `lib/features/presenter/widgets/modal_contents/custom_countdown_modal_content_widget.dart`
- Modify: `lib/features/presenter/widgets/modal_contents/custom_subdivision_modal_content_widget.dart`
- Modify: `lib/features/presenter/widgets/modal_contents/custom_time_signature_modal_content_widget.dart`

**Replacement rule for all modals:**
- `AppTextStyles.regularTextStyle(color: Theme.of(context).colorScheme.onPrimary)` → `Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppThemeColors.of(context).textPrimary)`
- `AppTextStyles.appBarTitleTextStyle(color: Theme.of(context).colorScheme.onPrimary)` → `Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppThemeColors.of(context).textPrimary)`
- Remove `import 'app_text_styles.dart'`
- Add `import 'app_theme_colors.dart'`

- [ ] **Step 1: Migrate `custom_stopwatch_modal_content_widget.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/core/utils/duration_extension.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/timer/presentation/providers/timer_notifier.dart';

class CustomStopwatchModalContentWidget extends ConsumerWidget {
  const CustomStopwatchModalContentWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppThemeColors.of(context);
    final textStyle = Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: colors.textPrimary);

    final timer = ref.watch(timerNotifierProvider);
    final notifier = ref.read(timerNotifierProvider.notifier);
    final elapsed = timer.elapsed;
    final isRunning = timer.isStopwatch && timer.isRunning;

    return Padding(
      padding: EdgeInsets.all(AppSpacing.medium(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(AppStringsPortuguese.stopwatch, style: textStyle),
          SizedBox(height: AppSpacing.medium(context)),
          Text(elapsed.toCounterString(), style: textStyle),
          SizedBox(height: AppSpacing.medium(context)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(
                  isRunning ? Icons.pause : Icons.play_arrow,
                  color: colors.textPrimary,
                ),
                onPressed: () {
                  if (isRunning) {
                    notifier.pauseStopwatch();
                  } else {
                    notifier.startStopwatch();
                    Navigator.pop(context);
                  }
                },
              ),
              SizedBox(width: AppSpacing.medium(context)),
              IconButton(
                icon: Icon(Icons.stop, color: colors.textPrimary),
                onPressed: notifier.resetStopwatch,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Migrate `custom_countdown_modal_content_widget.dart`**

```dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/core/utils/duration_extension.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/timer/presentation/providers/timer_notifier.dart';

class CustomCountdownModalContentWidget extends ConsumerStatefulWidget {
  const CustomCountdownModalContentWidget({super.key});

  @override
  ConsumerState<CustomCountdownModalContentWidget> createState() =>
      _CustomCountdownModalContentWidgetState();
}

class _CustomCountdownModalContentWidgetState
    extends ConsumerState<CustomCountdownModalContentWidget> {
  int _hours = 0;
  int _minutes = 0;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    final target = ref.read(timerNotifierProvider).countdownTarget;
    _hours = target.inHours;
    _minutes = target.inMinutes % 60;
    _seconds = target.inSeconds % 60;
  }

  void _updateTarget() {
    ref.read(timerNotifierProvider.notifier).setCountdownTarget(
      Duration(hours: _hours, minutes: _minutes, seconds: _seconds),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);
    final textStyle = Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: colors.textPrimary);

    final timer = ref.watch(timerNotifierProvider);
    final timerNotifier = ref.read(timerNotifierProvider.notifier);
    final isRunning = timer.isCountdown && timer.isRunning;

    return Padding(
      padding: EdgeInsets.all(AppSpacing.medium(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(AppStringsPortuguese.contagemRegressiva, style: textStyle),
          SizedBox(height: AppSpacing.medium(context)),
          Text(
            isRunning
                ? timer.remaining.toCounterString()
                : Duration(hours: _hours, minutes: _minutes, seconds: _seconds)
                    .toCounterString(),
            style: textStyle,
          ),
          SizedBox(height: AppSpacing.medium(context)),
          SizedBox(
            height: 150,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildPicker(
                  context: context,
                  textStyle: textStyle,
                  label: AppStringsPortuguese.hours,
                  itemCount: 24,
                  initialValue: _hours,
                  onSelectedItemChanged: (v) {
                    setState(() => _hours = v);
                    _updateTarget();
                  },
                ),
                _buildPicker(
                  context: context,
                  textStyle: textStyle,
                  label: AppStringsPortuguese.minutes,
                  itemCount: 60,
                  initialValue: _minutes,
                  onSelectedItemChanged: (v) {
                    setState(() => _minutes = v);
                    _updateTarget();
                  },
                ),
                _buildPicker(
                  context: context,
                  textStyle: textStyle,
                  label: AppStringsPortuguese.seconds,
                  itemCount: 60,
                  initialValue: _seconds,
                  onSelectedItemChanged: (v) {
                    setState(() => _seconds = v);
                    _updateTarget();
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.medium(context)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(
                  isRunning ? Icons.pause : Icons.play_arrow,
                  color: colors.textPrimary,
                ),
                onPressed: () {
                  if (isRunning) {
                    timerNotifier.pauseCountdown();
                  } else {
                    timerNotifier.startCountdown(Duration.zero);
                    Navigator.pop(context);
                  }
                },
              ),
              SizedBox(width: AppSpacing.medium(context)),
              IconButton(
                icon: Icon(Icons.stop, color: colors.textPrimary),
                onPressed: timerNotifier.resetCountdown,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPicker({
    required BuildContext context,
    required TextStyle textStyle,
    required String label,
    required int itemCount,
    required int initialValue,
    required ValueChanged<int> onSelectedItemChanged,
  }) {
    return Column(
      children: [
        Text(label, style: textStyle),
        SizedBox(
          width: 80,
          height: 100,
          child: CupertinoPicker(
            scrollController:
                FixedExtentScrollController(initialItem: initialValue),
            itemExtent: 32,
            onSelectedItemChanged: onSelectedItemChanged,
            children: List.generate(itemCount, (index) {
              return Center(
                child: Text(
                  index.toString().padLeft(2, '0'),
                  style: textStyle,
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
```

- [ ] **Step 3: Migrate `custom_subdivision_modal_content_widget.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/consts/musical_signatures/app_musical_signatures.dart';
import 'package:ultimate_metronome_pro/core/enums/musical_notes_enum.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/list_wheel_scroll_view/custom_image_list_wheel_scroll_view_widget.dart';

class CustomSubdivisionModalContentWidget extends ConsumerStatefulWidget {
  const CustomSubdivisionModalContentWidget({super.key});

  @override
  ConsumerState<CustomSubdivisionModalContentWidget> createState() =>
      _CustomSubdivisionModalContentWidgetState();
}

class _CustomSubdivisionModalContentWidgetState
    extends ConsumerState<CustomSubdivisionModalContentWidget> {
  static final List<String> _subdivisionIcons =
      kSubdivisionNoteIcons.map(musicalNoteIconString).toList();

  late FixedExtentScrollController _controller;

  @override
  void initState() {
    super.initState();
    final subdivision = ref.read(metronomeNotifierProvider).subdivision;
    _controller = FixedExtentScrollController(
      initialItem: AppMusicalSignatures.kAppSubdivisionMusicalSignature
          .indexOf(subdivision)
          .clamp(0, _subdivisionIcons.length - 1),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);
    final notifier = ref.read(metronomeNotifierProvider.notifier);

    return Padding(
      padding: EdgeInsets.all(AppSpacing.medium(context)),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStringsPortuguese.subdivision,
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: colors.textPrimary),
            ),
            SizedBox(height: AppSpacing.medium(context)),
            SizedBox(
              height: 216,
              child: CustomImageListWheelScrollViewWidget(
                controller: _controller,
                items: _subdivisionIcons,
                onSelectedItemChanged: (index) => notifier.setSubdivision(
                  AppMusicalSignatures.kAppSubdivisionMusicalSignature[index],
                ),
              ),
            ),
            SizedBox(height: AppSpacing.medium(context)),
            SizedBox(
              width: double.maxFinite,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  AppStringsPortuguese.save,
                  style: Theme.of(context).textTheme.bodyMedium!
                      .copyWith(color: colors.textPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Migrate `custom_time_signature_modal_content_widget.dart`**

```dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';

class CustomTimeSignatureModalContentWidget extends ConsumerStatefulWidget {
  const CustomTimeSignatureModalContentWidget({super.key});

  @override
  ConsumerState<CustomTimeSignatureModalContentWidget> createState() =>
      _CustomTimeSignatureModalContentWidgetState();
}

class _CustomTimeSignatureModalContentWidgetState
    extends ConsumerState<CustomTimeSignatureModalContentWidget> {
  static const List<int> _denominatorOptions = [1, 2, 4, 8];

  late FixedExtentScrollController _numeratorController;
  late FixedExtentScrollController _denominatorController;

  @override
  void initState() {
    super.initState();
    final metronome = ref.read(metronomeNotifierProvider);
    final numeratorInitial = metronome.numerator.clamp(1, 16);
    final denominatorInitial = _denominatorOptions.contains(metronome.denominator)
        ? metronome.denominator
        : 4;
    _numeratorController =
        FixedExtentScrollController(initialItem: numeratorInitial - 1);
    _denominatorController = FixedExtentScrollController(
      initialItem: _denominatorOptions.indexOf(denominatorInitial),
    );
  }

  @override
  void dispose() {
    _numeratorController.dispose();
    _denominatorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);
    final textStyle = Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: colors.textPrimary);

    final metronome = ref.watch(metronomeNotifierProvider);
    final notifier = ref.read(metronomeNotifierProvider.notifier);

    return Padding(
      padding: EdgeInsets.all(AppSpacing.medium(context)),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStringsPortuguese.musicalSignature, style: textStyle),
            SizedBox(height: AppSpacing.medium(context)),
            Text(metronome.timeSignature, style: textStyle),
            SizedBox(height: AppSpacing.medium(context)),
            SizedBox(
              height: 70,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SizedBox(
                    width: 80,
                    height: 70,
                    child: CupertinoPicker(
                      scrollController: _numeratorController,
                      itemExtent: 32,
                      onSelectedItemChanged: (index) =>
                          notifier.setNumerator(index + 1),
                      children: List.generate(16, (index) {
                        return Center(
                          child: Text('${index + 1}', style: textStyle),
                        );
                      }),
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    height: 70,
                    child: CupertinoPicker(
                      scrollController: _denominatorController,
                      itemExtent: 32,
                      onSelectedItemChanged: (index) =>
                          notifier.setDenominator(_denominatorOptions[index]),
                      children: _denominatorOptions.map((d) {
                        return Center(
                          child: Text('$d', style: textStyle),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.medium(context)),
            SizedBox(
              width: double.maxFinite,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(AppStringsPortuguese.save, style: textStyle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 5: Run all tests**

```bash
flutter test
```

Expected: all tests in `test/` PASS (6 design_system + 12 metronome widgets smoke + 4 presenter widgets smoke = 22 total).

- [ ] **Step 6: Commit**

```bash
git add \
  lib/features/presenter/widgets/modal_contents/custom_stopwatch_modal_content_widget.dart \
  lib/features/presenter/widgets/modal_contents/custom_countdown_modal_content_widget.dart \
  lib/features/presenter/widgets/modal_contents/custom_subdivision_modal_content_widget.dart \
  lib/features/presenter/widgets/modal_contents/custom_time_signature_modal_content_widget.dart
git commit -m "refactor(modals): replace deprecated AppTextStyles with Theme.textTheme + AppThemeColors"
```

---

## Task 7: Verify

- [ ] **Step 1: Run dart analyze**

```bash
dart analyze lib/
```

Expected: no errors. Only `INFO` about remaining `@Deprecated` usages in **other** files not in scope (e.g., `home_page.dart`). None of the 15 migrated files should show deprecated member warnings.

- [ ] **Step 2: Confirm no `AppColors` imports remain in migrated files**

```bash
grep -r "app_colors.dart\|AppColors\." \
  lib/features/metronome/presentation/widgets/ \
  lib/features/metronome/presentation/pages/ \
  lib/features/presenter/widgets/bottom_sheet/ \
  lib/features/presenter/widgets/tabbars/ \
  lib/features/presenter/widgets/modal_contents/
```

Expected: no matches.

- [ ] **Step 3: Confirm no `AppTextStyles` imports remain in migrated files**

```bash
grep -r "app_text_styles\|AppTextStyles" \
  lib/features/presenter/widgets/modal_contents/
```

Expected: no matches.

- [ ] **Step 4: Confirm no raw `Color(0xFF` remain in migrated files**

```bash
grep -r "Color(0xFF" \
  lib/features/metronome/presentation/widgets/ \
  lib/features/metronome/presentation/pages/ \
  lib/features/presenter/widgets/bottom_sheet/ \
  lib/features/presenter/widgets/tabbars/ \
  lib/features/presenter/widgets/modal_contents/
```

Expected: no matches.

- [ ] **Step 5: Run full test suite**

```bash
flutter test
```

Expected: all 22 tests PASS.

- [ ] **Step 6: Final commit for verification artifacts**

```bash
git add -A
git commit -m "chore: verify widget migration complete — all AppColors + AppTextStyles removed from migrated files"
```

---

## Spec Coverage Check

| Spec requirement | Covered by task |
|---|---|
| `Color(0xFF...)` → `AppThemeColors` tokens | Tasks 1–5 |
| `AppColors.*` → `AppThemeColors` tokens | Tasks 1–5 |
| `AppTextStyles` → `Theme.textTheme` | Task 6 |
| Missing AppDimens constants | Task 0 |
| Missing AppStrings constants | Task 0 |
| `CustomPainter` receives colors as params | Task 2 |
| `const` removed from token-dependent widgets | Tasks 1–5 |
| Static const Color fields removed | Task 4 |
| `dart analyze lib/` passes | Task 7 |
| `flutter test` passes | Task 7 |
| No `Color(0xFF` in migrated files | Task 7 |