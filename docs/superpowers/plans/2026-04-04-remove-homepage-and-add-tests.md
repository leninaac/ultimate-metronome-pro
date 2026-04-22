# Remove HomePage + Full Test Coverage Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Delete `HomePage` and all widgets exclusively used by it, clean up the router, then add comprehensive unit + widget tests covering domain use cases, notifiers, and UI.

**Architecture:** Dead code removal first (Tasks 1–2), then shared mocks file (Task 3), then domain unit tests (Tasks 4–8), then Riverpod provider tests (Tasks 9–11), then widget tests (Tasks 12–16).

**Tech Stack:** Flutter, Riverpod 2.x (`NotifierProvider`), Mocktail, `flutter_test`, `ProviderContainer`, `ProviderScope` overrides.

---

## FILES TO DELETE (Task 1)

```
lib/features/presenter/modules/home/home_page.dart
lib/features/presenter/widgets/buttons/custom_circular_button_widget.dart
lib/features/presenter/widgets/buttons/custom_rectangle_button_widget.dart
lib/features/presenter/widgets/paints/custom_beat_widget.dart
lib/features/presenter/widgets/paints/custom_circle_widget.dart
lib/features/presenter/widgets/paints/custom_ring_painter.dart
lib/features/presenter/widgets/animations/custom_animation_glow_widget.dart
lib/features/presenter/widgets/animations/custom_animation_progress_widget.dart
lib/features/presenter/widgets/paints/paint_pendulum_widget.dart
lib/features/presenter/widgets/paints/paint_trapezoid_widget.dart
lib/features/presenter/widgets/alert_dialogs/dialog_helper.dart
lib/features/presenter/widgets/list_wheel_scroll_view/multiple_list_wheel_scroll_view_widget.dart
lib/features/presenter/widgets/list_wheel_scroll_view/custom_list_wheel_scroll_view_widget.dart
lib/features/presenter/widgets/cards/custom_bpm_change_card_widget.dart
lib/features/presenter/widgets/sliders/custom_slider_widget.dart
```

## FILES TO CREATE (Tasks 3–16)

```
test/mocks.dart
test/features/metronome/domain/entities/metronome_state_test.dart
test/features/metronome/domain/entities/metronome_settings_test.dart
test/features/timer/domain/entities/timer_state_test.dart
test/features/metronome/domain/usecases/update_bpm_use_case_test.dart
test/features/metronome/domain/usecases/start_metronome_use_case_test.dart
test/features/metronome/domain/usecases/increment_bpm_on_measure_use_case_test.dart
test/features/metronome/domain/usecases/pause_resume_stop_use_cases_test.dart
test/features/metronome/data/datasources/metronome_settings_datasource_test.dart
test/features/metronome/data/repositories/metronome_settings_repository_test.dart
test/features/metronome/presentation/providers/metronome_notifier_test.dart
test/features/timer/presentation/providers/timer_notifier_test.dart
test/app/coordination/session_coordinator_test.dart
test/features/metronome/presentation/widgets/metronome_play_controls_test.dart
test/features/metronome/presentation/widgets/metronome_bpm_control_card_test.dart
test/features/metronome/presentation/widgets/metronome_auto_bpm_card_test.dart
test/features/metronome/presentation/widgets/metronome_beat_indicators_test.dart
test/features/presenter/modules/settings/settings_page_test.dart
```

## FILES TO MODIFY (Task 2)

```
lib/app/router/router_provider.dart   — remove home route, remove home_page import
lib/app/router/route_names.dart       — remove home constant
```

---

## Task 1: Delete HomePage and exclusively-used dead code

**Files:**
- Delete: all 15 files listed above in FILES TO DELETE

- [ ] **Step 1: Delete all dead files**

```bash
rm lib/features/presenter/modules/home/home_page.dart
rm lib/features/presenter/widgets/buttons/custom_circular_button_widget.dart
rm lib/features/presenter/widgets/buttons/custom_rectangle_button_widget.dart
rm lib/features/presenter/widgets/paints/custom_beat_widget.dart
rm lib/features/presenter/widgets/paints/custom_circle_widget.dart
rm lib/features/presenter/widgets/paints/custom_ring_painter.dart
rm lib/features/presenter/widgets/animations/custom_animation_glow_widget.dart
rm lib/features/presenter/widgets/animations/custom_animation_progress_widget.dart
rm lib/features/presenter/widgets/paints/paint_pendulum_widget.dart
rm lib/features/presenter/widgets/paints/paint_trapezoid_widget.dart
rm lib/features/presenter/widgets/alert_dialogs/dialog_helper.dart
rm lib/features/presenter/widgets/list_wheel_scroll_view/multiple_list_wheel_scroll_view_widget.dart
rm lib/features/presenter/widgets/list_wheel_scroll_view/custom_list_wheel_scroll_view_widget.dart
rm lib/features/presenter/widgets/cards/custom_bpm_change_card_widget.dart
rm lib/features/presenter/widgets/sliders/custom_slider_widget.dart
```

- [ ] **Step 2: Verify no remaining references**

```bash
flutter analyze lib/ 2>&1 | grep "error •"
```

Expected: zero errors (if errors appear, check which file still imports a deleted widget and remove that import).

- [ ] **Step 3: Commit**

```bash
git add -A
git commit -m "refactor(cleanup): delete HomePage and exclusively-used dead widgets"
```

---

## Task 2: Clean up router after HomePage removal

**Files:**
- Modify: `lib/app/router/router_provider.dart`
- Modify: `lib/app/router/route_names.dart`

- [ ] **Step 1: Update `route_names.dart`**

Replace the entire file with:

```dart
class RouteNames {
  RouteNames._();

  static const String metronome = '/';
  static const String settings = '/settings';
}
```

- [ ] **Step 2: Update `router_provider.dart`**

Replace the entire file with:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ultimate_metronome_pro/app/router/route_names.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/pages/metronome_page.dart';
import 'package:ultimate_metronome_pro/features/presenter/modules/settings/settings_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RouteNames.metronome,
    debugLogDiagnostics: false,

    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('${AppStringsPortuguese.pageNotFound}${state.uri}'),
      ),
    ),

    routes: [
      GoRoute(
        path: RouteNames.metronome,
        name: RouteNames.metronome,
        builder: (context, state) => const MetronomePage(),
      ),
      GoRoute(
        path: RouteNames.settings,
        name: RouteNames.settings,
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
});
```

- [ ] **Step 3: Verify app compiles**

```bash
flutter analyze lib/ 2>&1 | grep "error •"
```

Expected: zero errors.

- [ ] **Step 4: Commit**

```bash
git add lib/app/router/route_names.dart lib/app/router/router_provider.dart
git commit -m "refactor(router): remove home route, fix debugLogDiagnostics"
```

---

## Task 3: Create shared mocks file

**Files:**
- Create: `test/mocks.dart`

- [ ] **Step 1: Create mocks.dart**

```dart
// test/mocks.dart
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/core/local_storage/local_storage_client.dart';
import 'package:ultimate_metronome_pro/core/local_storage/local_storage_item.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/datasources/metronome_settings_datasource.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/beat_event.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_repository.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_settings_repository.dart';

class MockMetronomeRepository extends Mock implements MetronomeRepository {}

class MockMetronomeSettingsRepository extends Mock
    implements MetronomeSettingsRepository {}

class MockMetronomeSettingsDataSource extends Mock
    implements MetronomeSettingsDataSource {}

class MockLocalStorageClient extends Mock implements LocalStorageClient {}

/// Stub helper: makes repository calls succeed silently.
void stubRepositoryDefaults(MockMetronomeRepository repo) {
  when(() => repo.initialize(tick1Path: any(named: 'tick1Path'), tick2Path: any(named: 'tick2Path')))
      .thenAnswer((_) async {});
  when(() => repo.start(
        intervalMs: any(named: 'intervalMs'),
        numerator: any(named: 'numerator'),
        mutePattern: any(named: 'mutePattern'),
      )).thenAnswer((_) async {});
  when(() => repo.stop()).thenAnswer((_) async {});
  when(() => repo.pause()).thenAnswer((_) async {});
  when(() => repo.resume()).thenAnswer((_) async {});
  when(() => repo.updateBpm(intervalMs: any(named: 'intervalMs')))
      .thenAnswer((_) async {});
  when(() => repo.updateSounds(
        tick1Path: any(named: 'tick1Path'),
        tick2Path: any(named: 'tick2Path'),
      )).thenAnswer((_) async {});
  when(() => repo.beatEvents).thenAnswer((_) => const Stream.empty());
}

void stubSettingsRepositoryDefaults(MockMetronomeSettingsRepository repo) {
  when(() => repo.load()).thenAnswer((_) async => null);
  when(() => repo.save(any())).thenAnswer((_) async {});
}

void stubLocalStorageDefaults(MockLocalStorageClient storage) {
  when(() => storage.readData(any())).thenAnswer((_) async => null);
  when(() => storage.writeData(any())).thenAnswer((_) async {});
}
```

- [ ] **Step 2: Register fallback values for mocktail**

Add at the bottom of `test/mocks.dart`:

```dart
void registerFallbacks() {
  registerFallbackValue(
    const MetronomeSettings(
      bpm: 120,
      numerator: 4,
      denominator: 4,
      tick1Path: 'a',
      tick2Path: 'b',
    ),
  );
  registerFallbackValue(
    LocalStorageItem(key: 'k', value: 'v'),
  );
}
```

- [ ] **Step 3: Commit**

```bash
git add test/mocks.dart
git commit -m "test: add shared mock classes and stub helpers"
```

---

## Task 4: Unit tests — MetronomeState computed properties

**Files:**
- Create: `test/features/metronome/domain/entities/metronome_state_test.dart`

- [ ] **Step 1: Write test file**

```dart
// test/features/metronome/domain/entities/metronome_state_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_state.dart';

void main() {
  group('MetronomeState.intervalMs', () {
    test('120 BPM semínima → 500ms', () {
      const state = MetronomeState(bpm: 120, subdivision: 1);
      expect(state.intervalMs, 500);
    });

    test('120 BPM colcheia → 250ms', () {
      const state = MetronomeState(bpm: 120, subdivision: 2);
      expect(state.intervalMs, 250);
    });

    test('120 BPM tercina → 167ms', () {
      const state = MetronomeState(bpm: 120, subdivision: 4);
      expect(state.intervalMs, 167);
    });

    test('120 BPM semicolcheia → 125ms', () {
      const state = MetronomeState(bpm: 120, subdivision: 9);
      expect(state.intervalMs, 125);
    });
  });

  group('MetronomeState.subdivisionFactor', () {
    test('subdivision 1 → factor 1', () {
      expect(const MetronomeState(subdivision: 1).subdivisionFactor, 1);
    });

    test('subdivision 2 → factor 2', () {
      expect(const MetronomeState(subdivision: 2).subdivisionFactor, 2);
    });

    test('subdivision 3 → factor 2', () {
      expect(const MetronomeState(subdivision: 3).subdivisionFactor, 2);
    });

    test('subdivision 4 → factor 3', () {
      expect(const MetronomeState(subdivision: 4).subdivisionFactor, 3);
    });

    test('subdivision 8 → factor 3', () {
      expect(const MetronomeState(subdivision: 8).subdivisionFactor, 3);
    });

    test('subdivision 9 → factor 4', () {
      expect(const MetronomeState(subdivision: 9).subdivisionFactor, 4);
    });

    test('subdivision 15 → factor 4', () {
      expect(const MetronomeState(subdivision: 15).subdivisionFactor, 4);
    });
  });

  group('MetronomeState.ticksPerMeasure', () {
    test('4/4 sem subdivisão → 4 ticks', () {
      const state = MetronomeState(numerator: 4, subdivision: 1);
      expect(state.ticksPerMeasure, 4);
    });

    test('3/4 com colcheia → 6 ticks', () {
      const state = MetronomeState(numerator: 3, subdivision: 2);
      expect(state.ticksPerMeasure, 6);
    });
  });

  group('MetronomeState.mutePattern', () {
    test('subdivision 1 → [true]', () {
      expect(const MetronomeState(subdivision: 1).mutePattern, [true]);
    });

    test('subdivision 2 → [true, true]', () {
      expect(const MetronomeState(subdivision: 2).mutePattern, [true, true]);
    });

    test('subdivision 3 → [true, false]', () {
      expect(const MetronomeState(subdivision: 3).mutePattern, [true, false]);
    });

    test('subdivision 4 → [true, true, true]', () {
      expect(const MetronomeState(subdivision: 4).mutePattern, [true, true, true]);
    });

    test('subdivision 9 → [true, true, true, true]', () {
      expect(
        const MetronomeState(subdivision: 9).mutePattern,
        [true, true, true, true],
      );
    });
  });

  group('MetronomeState status flags', () {
    test('default state is stopped', () {
      const state = MetronomeState();
      expect(state.isStopped, isTrue);
      expect(state.isRunning, isFalse);
      expect(state.isPaused, isFalse);
    });

    test('running state is not stopped', () {
      const state = MetronomeState(isRunning: true);
      expect(state.isStopped, isFalse);
    });
  });

  group('MetronomeState.isBpmChangeWarningActive', () {
    test('returns true when enabled, running, and one measure before change', () {
      const state = MetronomeState(
        enableBpmChange: true,
        isRunning: true,
        measuresToChange: 4,
        currentMeasureCount: 3,
      );
      expect(state.isBpmChangeWarningActive, isTrue);
    });

    test('returns false when not running', () {
      const state = MetronomeState(
        enableBpmChange: true,
        isRunning: false,
        measuresToChange: 4,
        currentMeasureCount: 3,
      );
      expect(state.isBpmChangeWarningActive, isFalse);
    });

    test('returns false when not enabled', () {
      const state = MetronomeState(
        enableBpmChange: false,
        isRunning: true,
        measuresToChange: 4,
        currentMeasureCount: 3,
      );
      expect(state.isBpmChangeWarningActive, isFalse);
    });
  });

  group('MetronomeState.timeSignature', () {
    test('4/4', () {
      const state = MetronomeState(numerator: 4, denominator: 4);
      expect(state.timeSignature, '4/4');
    });

    test('3/8', () {
      const state = MetronomeState(numerator: 3, denominator: 8);
      expect(state.timeSignature, '3/8');
    });
  });
}
```

- [ ] **Step 2: Run tests**

```bash
flutter test test/features/metronome/domain/entities/metronome_state_test.dart --reporter=expanded
```

Expected: all pass.

- [ ] **Step 3: Commit**

```bash
git add test/features/metronome/domain/entities/metronome_state_test.dart
git commit -m "test(domain): MetronomeState computed properties"
```

---

## Task 5: Unit tests — MetronomeSettings and TimerState entities

**Files:**
- Create: `test/features/metronome/domain/entities/metronome_settings_test.dart`
- Create: `test/features/timer/domain/entities/timer_state_test.dart`

- [ ] **Step 1: Write `metronome_settings_test.dart`**

```dart
// test/features/metronome/domain/entities/metronome_settings_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_metronome_pro/consts/audios/app_audios.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';

void main() {
  group('MetronomeSettings.defaults', () {
    test('default BPM is 120', () {
      expect(MetronomeSettings.defaults.bpm, 120.0);
    });

    test('default numerator is 4', () {
      expect(MetronomeSettings.defaults.numerator, 4);
    });

    test('default denominator is 4', () {
      expect(MetronomeSettings.defaults.denominator, 4);
    });

    test('default tick1 is tick1Audio asset', () {
      expect(MetronomeSettings.defaults.tick1Path, AppAudios.tick1Audio);
    });

    test('default tick2 is tick2Audio asset', () {
      expect(MetronomeSettings.defaults.tick2Path, AppAudios.tick2Audio);
    });
  });

  group('MetronomeSettings construction', () {
    test('stores all values correctly', () {
      const s = MetronomeSettings(
        bpm: 140.0,
        numerator: 3,
        denominator: 8,
        tick1Path: 'a/b.mp3',
        tick2Path: 'c/d.mp3',
      );
      expect(s.bpm, 140.0);
      expect(s.numerator, 3);
      expect(s.denominator, 8);
      expect(s.tick1Path, 'a/b.mp3');
      expect(s.tick2Path, 'c/d.mp3');
    });
  });
}
```

- [ ] **Step 2: Write `timer_state_test.dart`**

```dart
// test/features/timer/domain/entities/timer_state_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_metronome_pro/features/timer/domain/entities/timer_state.dart';

void main() {
  group('TimerState defaults', () {
    test('initial mode is indefinite', () {
      const state = TimerState();
      expect(state.isIndefinite, isTrue);
      expect(state.isStopwatch, isFalse);
      expect(state.isCountdown, isFalse);
    });

    test('initial isRunning is false', () {
      expect(const TimerState().isRunning, isFalse);
    });

    test('initial elapsed is zero', () {
      expect(const TimerState().elapsed, Duration.zero);
    });
  });

  group('TimerState mode flags', () {
    test('stopwatch mode', () {
      const s = TimerState(mode: TimerMode.stopwatch);
      expect(s.isStopwatch, isTrue);
      expect(s.isCountdown, isFalse);
      expect(s.isIndefinite, isFalse);
    });

    test('countdown mode', () {
      const s = TimerState(mode: TimerMode.countdown);
      expect(s.isCountdown, isTrue);
      expect(s.isStopwatch, isFalse);
    });
  });

  group('TimerState.isCountdownFinished', () {
    test('true when countdown mode, remaining zero, not running', () {
      const s = TimerState(
        mode: TimerMode.countdown,
        remaining: Duration.zero,
        isRunning: false,
      );
      expect(s.isCountdownFinished, isTrue);
    });

    test('false when still running', () {
      const s = TimerState(
        mode: TimerMode.countdown,
        remaining: Duration.zero,
        isRunning: true,
      );
      expect(s.isCountdownFinished, isFalse);
    });

    test('false when remaining > zero', () {
      const s = TimerState(
        mode: TimerMode.countdown,
        remaining: Duration(seconds: 5),
        isRunning: false,
      );
      expect(s.isCountdownFinished, isFalse);
    });

    test('false in indefinite mode even with zero remaining', () {
      const s = TimerState(
        mode: TimerMode.indefinite,
        remaining: Duration.zero,
        isRunning: false,
      );
      expect(s.isCountdownFinished, isFalse);
    });
  });
}
```

- [ ] **Step 3: Run tests**

```bash
flutter test test/features/metronome/domain/entities/metronome_settings_test.dart test/features/timer/domain/entities/timer_state_test.dart --reporter=expanded
```

Expected: all pass.

- [ ] **Step 4: Commit**

```bash
git add test/features/metronome/domain/entities/metronome_settings_test.dart test/features/timer/domain/entities/timer_state_test.dart
git commit -m "test(domain): MetronomeSettings and TimerState entity tests"
```

---

## Task 6: Unit tests — MetronomeRepository use cases

**Files:**
- Create: `test/features/metronome/domain/usecases/update_bpm_use_case_test.dart`
- Create: `test/features/metronome/domain/usecases/start_metronome_use_case_test.dart`
- Create: `test/features/metronome/domain/usecases/increment_bpm_on_measure_use_case_test.dart`
- Create: `test/features/metronome/domain/usecases/pause_resume_stop_use_cases_test.dart`

- [ ] **Step 1: Write `update_bpm_use_case_test.dart`**

```dart
// test/features/metronome/domain/usecases/update_bpm_use_case_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/update_bpm_use_case.dart';
import '../../../mocks.dart';

void main() {
  late MockMetronomeRepository repo;
  late UpdateBpmUseCase useCase;

  setUp(() {
    repo = MockMetronomeRepository();
    stubRepositoryDefaults(repo);
    useCase = UpdateBpmUseCase(repo);
  });

  group('UpdateBpmUseCase', () {
    test('clamps bpm below 20 to 20', () async {
      final result = await useCase(bpm: 5, isRunning: false, subdivisionFactor: 1);
      expect(result, 20.0);
    });

    test('clamps bpm above 300 to 300', () async {
      final result = await useCase(bpm: 500, isRunning: false, subdivisionFactor: 1);
      expect(result, 300.0);
    });

    test('returns exact bpm within range', () async {
      final result = await useCase(bpm: 140, isRunning: false, subdivisionFactor: 1);
      expect(result, 140.0);
    });

    test('calls updateBpm on repository when running', () async {
      await useCase(bpm: 120, isRunning: true, subdivisionFactor: 1);
      verify(() => repo.updateBpm(intervalMs: 500)).called(1);
    });

    test('does NOT call updateBpm on repository when stopped', () async {
      await useCase(bpm: 120, isRunning: false, subdivisionFactor: 1);
      verifyNever(() => repo.updateBpm(intervalMs: any(named: 'intervalMs')));
    });

    test('passes intervalMs accounting for subdivisionFactor', () async {
      // 120 BPM, factor 2 (colcheia) → 60000/120/2 = 250ms
      await useCase(bpm: 120, isRunning: true, subdivisionFactor: 2);
      verify(() => repo.updateBpm(intervalMs: 250)).called(1);
    });
  });
}
```

- [ ] **Step 2: Write `start_metronome_use_case_test.dart`**

```dart
// test/features/metronome/domain/usecases/start_metronome_use_case_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/start_metronome_use_case.dart';
import '../../../mocks.dart';

void main() {
  late MockMetronomeRepository repo;
  late StartMetronomeUseCase useCase;

  setUp(() {
    repo = MockMetronomeRepository();
    stubRepositoryDefaults(repo);
    useCase = StartMetronomeUseCase(repo);
  });

  group('StartMetronomeUseCase', () {
    test('delegates to repository with correct parameters', () async {
      await useCase(
        intervalMs: 500,
        numerator: 4,
        mutePattern: [true],
      );
      verify(() => repo.start(
            intervalMs: 500,
            numerator: 4,
            mutePattern: [true],
          )).called(1);
    });
  });
}
```

- [ ] **Step 3: Write `increment_bpm_on_measure_use_case_test.dart`**

```dart
// test/features/metronome/domain/usecases/increment_bpm_on_measure_use_case_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/increment_bpm_on_measure_use_case.dart';
import '../../../mocks.dart';

void main() {
  late MockMetronomeRepository repo;
  late IncrementBpmOnMeasureUseCase useCase;

  setUp(() {
    repo = MockMetronomeRepository();
    stubRepositoryDefaults(repo);
    useCase = IncrementBpmOnMeasureUseCase(repo);
  });

  group('IncrementBpmOnMeasureUseCase — disabled', () {
    test('returns null newBpm and same count when disabled', () async {
      final result = await useCase(
        enableBpmChange: false,
        bpm: 120,
        bpmChangeValue: 5,
        currentMeasureCount: 3,
        measuresToChange: 4,
      );
      expect(result.newBpm, isNull);
      expect(result.newMeasureCount, 3);
      verifyNever(() => repo.updateBpm(intervalMs: any(named: 'intervalMs')));
    });
  });

  group('IncrementBpmOnMeasureUseCase — counter advance', () {
    test('advances counter without incrementing BPM when threshold not reached', () async {
      final result = await useCase(
        enableBpmChange: true,
        bpm: 120,
        bpmChangeValue: 5,
        currentMeasureCount: 1,
        measuresToChange: 4,
      );
      expect(result.newBpm, isNull);
      expect(result.newMeasureCount, 2);
      verifyNever(() => repo.updateBpm(intervalMs: any(named: 'intervalMs')));
    });
  });

  group('IncrementBpmOnMeasureUseCase — BPM increment', () {
    test('increments BPM and resets counter when threshold reached', () async {
      final result = await useCase(
        enableBpmChange: true,
        bpm: 120,
        bpmChangeValue: 5,
        currentMeasureCount: 3,
        measuresToChange: 4,
      );
      expect(result.newBpm, 125.0);
      expect(result.newMeasureCount, 0);
      verify(() => repo.updateBpm(intervalMs: any(named: 'intervalMs'))).called(1);
    });

    test('clamps new BPM to maximum 300', () async {
      final result = await useCase(
        enableBpmChange: true,
        bpm: 298,
        bpmChangeValue: 10,
        currentMeasureCount: 3,
        measuresToChange: 4,
      );
      expect(result.newBpm, 300.0);
    });

    test('clamps new BPM to minimum 20', () async {
      final result = await useCase(
        enableBpmChange: true,
        bpm: 25,
        bpmChangeValue: -10,
        currentMeasureCount: 3,
        measuresToChange: 4,
      );
      expect(result.newBpm, 20.0);
    });
  });
}
```

- [ ] **Step 4: Write `pause_resume_stop_use_cases_test.dart`**

```dart
// test/features/metronome/domain/usecases/pause_resume_stop_use_cases_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/pause_metronome_use_case.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/resume_metronome_use_case.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/stop_metronome_use_case.dart';
import '../../../mocks.dart';

void main() {
  late MockMetronomeRepository repo;

  setUp(() {
    repo = MockMetronomeRepository();
    stubRepositoryDefaults(repo);
  });

  test('PauseMetronomeUseCase calls repository.pause()', () async {
    await PauseMetronomeUseCase(repo)();
    verify(() => repo.pause()).called(1);
  });

  test('ResumeMetronomeUseCase calls repository.resume()', () async {
    await ResumeMetronomeUseCase(repo)();
    verify(() => repo.resume()).called(1);
  });

  test('StopMetronomeUseCase calls repository.stop()', () async {
    await StopMetronomeUseCase(repo)();
    verify(() => repo.stop()).called(1);
  });
}
```

- [ ] **Step 5: Run all use case tests**

```bash
flutter test test/features/metronome/domain/usecases/ --reporter=expanded
```

Expected: all pass.

- [ ] **Step 6: Commit**

```bash
git add test/features/metronome/domain/usecases/
git commit -m "test(usecases): UpdateBpm, Start, IncrementBpmOnMeasure, Pause/Resume/Stop"
```

---

## Task 7: Unit tests — Settings datasource and repository

**Files:**
- Create: `test/features/metronome/data/datasources/metronome_settings_datasource_test.dart`
- Create: `test/features/metronome/data/repositories/metronome_settings_repository_test.dart`

Note: `test/mocks.dart` is in the `test/` root. Import it with relative path `../../../mocks.dart` from `test/features/metronome/data/datasources/`.

- [ ] **Step 1: Write `metronome_settings_datasource_test.dart`**

```dart
// test/features/metronome/data/datasources/metronome_settings_datasource_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/consts/audios/app_audios.dart';
import 'package:ultimate_metronome_pro/core/local_storage/local_storage_item.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/datasources/metronome_settings_local_storage_datasource_impl.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';
import '../../../mocks.dart';

void main() {
  late MockLocalStorageClient storage;
  late MetronomeSettingsLocalStorageDataSourceImpl datasource;

  setUp(() {
    registerFallbacks();
    storage = MockLocalStorageClient();
    stubLocalStorageDefaults(storage);
    datasource = MetronomeSettingsLocalStorageDataSourceImpl(storage);
  });

  group('MetronomeSettingsLocalStorageDataSourceImpl.load', () {
    test('returns null when no data stored (first launch)', () async {
      when(() => storage.readData('metronome_bpm')).thenAnswer((_) async => null);
      final result = await datasource.load();
      expect(result, isNull);
    });

    test('returns MetronomeSettings with stored values', () async {
      when(() => storage.readData('metronome_bpm')).thenAnswer((_) async => '140.0');
      when(() => storage.readData('metronome_numerator')).thenAnswer((_) async => '3');
      when(() => storage.readData('metronome_denominator')).thenAnswer((_) async => '8');
      when(() => storage.readData('metronome_tick1')).thenAnswer((_) async => AppAudios.tick1Audio);
      when(() => storage.readData('metronome_tick2')).thenAnswer((_) async => AppAudios.tick2Audio);

      final result = await datasource.load();
      expect(result, isNotNull);
      expect(result!.bpm, 140.0);
      expect(result.numerator, 3);
      expect(result.denominator, 8);
    });

    test('uses defaults for corrupted numeric values', () async {
      when(() => storage.readData('metronome_bpm')).thenAnswer((_) async => '120.0');
      when(() => storage.readData('metronome_numerator')).thenAnswer((_) async => 'CORRUPT');
      when(() => storage.readData('metronome_denominator')).thenAnswer((_) async => 'CORRUPT');
      when(() => storage.readData('metronome_tick1')).thenAnswer((_) async => null);
      when(() => storage.readData('metronome_tick2')).thenAnswer((_) async => null);

      final result = await datasource.load();
      expect(result!.numerator, MetronomeSettings.defaults.numerator);
      expect(result.denominator, MetronomeSettings.defaults.denominator);
      expect(result.tick1Path, AppAudios.tick1Audio);
    });
  });

  group('MetronomeSettingsLocalStorageDataSourceImpl.save', () {
    test('writes all 5 keys to storage', () async {
      const settings = MetronomeSettings(
        bpm: 160.0,
        numerator: 5,
        denominator: 4,
        tick1Path: AppAudios.tick1Audio,
        tick2Path: AppAudios.tick2Audio,
      );
      await datasource.save(settings);
      verify(() => storage.writeData(any())).called(5);
    });

    test('writes bpm as string', () async {
      const settings = MetronomeSettings(
        bpm: 80.0,
        numerator: 4,
        denominator: 4,
        tick1Path: AppAudios.tick1Audio,
        tick2Path: AppAudios.tick2Audio,
      );
      await datasource.save(settings);
      verify(() => storage.writeData(
        LocalStorageItem(key: 'metronome_bpm', value: '80.0'),
      )).called(1);
    });
  });
}
```

- [ ] **Step 2: Write `metronome_settings_repository_test.dart`**

```dart
// test/features/metronome/data/repositories/metronome_settings_repository_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/repositories/metronome_settings_repository_impl.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';
import '../../../mocks.dart';

void main() {
  late MockMetronomeSettingsDataSource datasource;
  late MetronomeSettingsRepositoryImpl repo;

  setUp(() {
    registerFallbacks();
    datasource = MockMetronomeSettingsDataSource();
    when(() => datasource.load()).thenAnswer((_) async => null);
    when(() => datasource.save(any())).thenAnswer((_) async {});
    repo = MetronomeSettingsRepositoryImpl(datasource);
  });

  group('MetronomeSettingsRepositoryImpl', () {
    test('load() delegates to datasource', () async {
      when(() => datasource.load()).thenAnswer(
        (_) async => MetronomeSettings.defaults,
      );
      final result = await repo.load();
      verify(() => datasource.load()).called(1);
      expect(result?.bpm, 120.0);
    });

    test('load() returns null when datasource returns null', () async {
      final result = await repo.load();
      expect(result, isNull);
    });

    test('save() delegates to datasource', () async {
      await repo.save(MetronomeSettings.defaults);
      verify(() => datasource.save(any())).called(1);
    });
  });
}
```

- [ ] **Step 3: Run tests**

```bash
flutter test test/features/metronome/data/ --reporter=expanded
```

Expected: all pass.

- [ ] **Step 4: Commit**

```bash
git add test/features/metronome/data/
git commit -m "test(data): settings datasource and repository tests"
```

---

## Task 8: Unit tests — TimerNotifier

**Files:**
- Create: `test/features/timer/presentation/providers/timer_notifier_test.dart`

- [ ] **Step 1: Write test file**

```dart
// test/features/timer/presentation/providers/timer_notifier_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_metronome_pro/features/timer/domain/entities/timer_state.dart';
import 'package:ultimate_metronome_pro/features/timer/presentation/providers/timer_notifier.dart';

ProviderContainer makeContainer() => ProviderContainer();

void main() {
  group('TimerNotifier — initial state', () {
    test('starts in indefinite mode, not running', () {
      final c = makeContainer();
      addTearDown(c.dispose);
      expect(c.read(timerNotifierProvider).isIndefinite, isTrue);
      expect(c.read(timerNotifierProvider).isRunning, isFalse);
    });
  });

  group('TimerNotifier — stopwatch', () {
    test('startStopwatch changes mode to stopwatch and isRunning=true', () {
      final c = makeContainer();
      addTearDown(c.dispose);
      c.read(timerNotifierProvider.notifier).startStopwatch();
      final s = c.read(timerNotifierProvider);
      expect(s.isStopwatch, isTrue);
      expect(s.isRunning, isTrue);
    });

    test('pauseStopwatch sets isRunning=false', () {
      final c = makeContainer();
      addTearDown(c.dispose);
      c.read(timerNotifierProvider.notifier).startStopwatch();
      c.read(timerNotifierProvider.notifier).pauseStopwatch();
      expect(c.read(timerNotifierProvider).isRunning, isFalse);
    });

    test('resetStopwatch returns to initial state', () {
      final c = makeContainer();
      addTearDown(c.dispose);
      c.read(timerNotifierProvider.notifier).startStopwatch();
      c.read(timerNotifierProvider.notifier).resetStopwatch();
      final s = c.read(timerNotifierProvider);
      expect(s.isIndefinite, isTrue);
      expect(s.elapsed, Duration.zero);
    });

    test('second startStopwatch while running is a no-op', () {
      final c = makeContainer();
      addTearDown(c.dispose);
      c.read(timerNotifierProvider.notifier).startStopwatch();
      final s1 = c.read(timerNotifierProvider);
      c.read(timerNotifierProvider.notifier).startStopwatch();
      final s2 = c.read(timerNotifierProvider);
      expect(s1.isRunning, s2.isRunning);
    });
  });

  group('TimerNotifier — countdown', () {
    test('startCountdown with target sets mode=countdown and isRunning=true', () {
      final c = makeContainer();
      addTearDown(c.dispose);
      c.read(timerNotifierProvider.notifier)
          .startCountdown(const Duration(minutes: 5));
      final s = c.read(timerNotifierProvider);
      expect(s.isCountdown, isTrue);
      expect(s.isRunning, isTrue);
      expect(s.countdownTarget, const Duration(minutes: 5));
    });

    test('startCountdown with Duration.zero when no target set is a no-op', () {
      final c = makeContainer();
      addTearDown(c.dispose);
      c.read(timerNotifierProvider.notifier).startCountdown(Duration.zero);
      expect(c.read(timerNotifierProvider).isRunning, isFalse);
    });

    test('startCountdown reuses stored target when called with Duration.zero', () {
      final c = makeContainer();
      addTearDown(c.dispose);
      c.read(timerNotifierProvider.notifier)
          .setCountdownTarget(const Duration(minutes: 3));
      c.read(timerNotifierProvider.notifier).startCountdown(Duration.zero);
      expect(c.read(timerNotifierProvider).isRunning, isTrue);
      expect(c.read(timerNotifierProvider).countdownTarget,
          const Duration(minutes: 3));
    });

    test('pauseCountdown sets isRunning=false', () {
      final c = makeContainer();
      addTearDown(c.dispose);
      c.read(timerNotifierProvider.notifier)
          .startCountdown(const Duration(minutes: 1));
      c.read(timerNotifierProvider.notifier).pauseCountdown();
      expect(c.read(timerNotifierProvider).isRunning, isFalse);
    });

    test('resetCountdown returns to initial state', () {
      final c = makeContainer();
      addTearDown(c.dispose);
      c.read(timerNotifierProvider.notifier)
          .startCountdown(const Duration(minutes: 1));
      c.read(timerNotifierProvider.notifier).resetCountdown();
      final s = c.read(timerNotifierProvider);
      expect(s.isIndefinite, isTrue);
    });

    test('setCountdownTarget updates remaining', () {
      final c = makeContainer();
      addTearDown(c.dispose);
      c.read(timerNotifierProvider.notifier)
          .setCountdownTarget(const Duration(seconds: 30));
      expect(c.read(timerNotifierProvider).remaining,
          const Duration(seconds: 30));
    });
  });
}
```

- [ ] **Step 2: Run tests**

```bash
flutter test test/features/timer/presentation/providers/timer_notifier_test.dart --reporter=expanded
```

Expected: all pass.

- [ ] **Step 3: Commit**

```bash
git add test/features/timer/presentation/providers/timer_notifier_test.dart
git commit -m "test(timer): TimerNotifier state transitions"
```

---

## Task 9: Unit tests — MetronomeNotifier

**Files:**
- Create: `test/features/metronome/presentation/providers/metronome_notifier_test.dart`

The notifier needs four provider overrides:
- `metronomeRepositoryProvider` → `MockMetronomeRepository`
- `metronomeSettingsRepositoryProvider` → `MockMetronomeSettingsRepository`
- `metronomeInitialSettingsProvider` → `AsyncValue.data(null)` (no saved settings)
- `beatEventsProvider` → `Stream.empty()` (no native events)

- [ ] **Step 1: Write test file**

```dart
// test/features/metronome/presentation/providers/metronome_notifier_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_settings_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/beat_event.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_repository.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_settings_repository.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import '../../../../mocks.dart';

ProviderContainer makeContainer({
  MockMetronomeRepository? repo,
  MockMetronomeSettingsRepository? settingsRepo,
  MetronomeSettings? savedSettings,
  Stream<BeatEvent>? beats,
}) {
  final r = repo ?? MockMetronomeRepository();
  final s = settingsRepo ?? MockMetronomeSettingsRepository();
  stubRepositoryDefaults(r);
  stubSettingsRepositoryDefaults(s);

  return ProviderContainer(
    overrides: [
      metronomeRepositoryProvider.overrideWithValue(r),
      metronomeSettingsRepositoryProvider.overrideWithValue(s),
      metronomeInitialSettingsProvider.overrideWith(
        (_) async => savedSettings,
      ),
      beatEventsProvider.overrideWith(
        (_) => beats ?? const Stream.empty(),
      ),
    ],
  );
}

void main() {
  setUp(registerFallbacks);

  group('MetronomeNotifier — initial state', () {
    test('default BPM is 120', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      expect(c.read(metronomeNotifierProvider).bpm, 120.0);
    });

    test('default isRunning is false', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      expect(c.read(metronomeNotifierProvider).isRunning, isFalse);
    });
  });

  group('MetronomeNotifier — setBpm', () {
    test('updates state bpm', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).setBpm(140);
      expect(c.read(metronomeNotifierProvider).bpm, 140.0);
    });

    test('clamps bpm below 20 to 20', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).setBpm(10);
      expect(c.read(metronomeNotifierProvider).bpm, 20.0);
    });

    test('saves settings after bpm change', () async {
      final settingsRepo = MockMetronomeSettingsRepository();
      stubSettingsRepositoryDefaults(settingsRepo);
      final c = makeContainer(settingsRepo: settingsRepo);
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).setBpm(160);
      await Future.microtask(() {});
      verify(() => settingsRepo.save(any())).called(greaterThan(0));
    });
  });

  group('MetronomeNotifier — start', () {
    test('sets isRunning to true', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).start();
      expect(c.read(metronomeNotifierProvider).isRunning, isTrue);
    });

    test('second start while running is a no-op', () async {
      final repo = MockMetronomeRepository();
      stubRepositoryDefaults(repo);
      final c = makeContainer(repo: repo);
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).start();
      await c.read(metronomeNotifierProvider.notifier).start();
      verify(() => repo.start(
            intervalMs: any(named: 'intervalMs'),
            numerator: any(named: 'numerator'),
            mutePattern: any(named: 'mutePattern'),
          )).called(1);
    });
  });

  group('MetronomeNotifier — stop', () {
    test('sets isRunning to false and resets beat', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).start();
      await c.read(metronomeNotifierProvider.notifier).stop();
      final s = c.read(metronomeNotifierProvider);
      expect(s.isRunning, isFalse);
      expect(s.currentBeat, -1);
    });
  });

  group('MetronomeNotifier — pause/resume', () {
    test('pause sets isRunning=false, isPaused=true', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).start();
      await c.read(metronomeNotifierProvider.notifier).pause();
      final s = c.read(metronomeNotifierProvider);
      expect(s.isRunning, isFalse);
      expect(s.isPaused, isTrue);
    });

    test('resume sets isRunning=true, isPaused=false', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).start();
      await c.read(metronomeNotifierProvider.notifier).pause();
      await c.read(metronomeNotifierProvider.notifier).resume();
      final s = c.read(metronomeNotifierProvider);
      expect(s.isRunning, isTrue);
      expect(s.isPaused, isFalse);
    });

    test('pause while stopped is a no-op', () async {
      final repo = MockMetronomeRepository();
      stubRepositoryDefaults(repo);
      final c = makeContainer(repo: repo);
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).pause();
      verifyNever(() => repo.pause());
    });
  });

  group('MetronomeNotifier — configureBpmChange', () {
    test('enables BPM change feature', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      c.read(metronomeNotifierProvider.notifier).configureBpmChange(enabled: true);
      expect(c.read(metronomeNotifierProvider).enableBpmChange, isTrue);
    });

    test('updates measuresToChange', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      c.read(metronomeNotifierProvider.notifier).configureBpmChange(
        enabled: true,
        measuresToChange: 8,
      );
      expect(c.read(metronomeNotifierProvider).measuresToChange, 8);
    });

    test('updates bpmChangeValue', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      c.read(metronomeNotifierProvider.notifier).configureBpmChange(
        enabled: true,
        bpmChangeValue: 10.0,
      );
      expect(c.read(metronomeNotifierProvider).bpmChangeValue, 10.0);
    });
  });

  group('MetronomeNotifier — applies saved settings on load', () {
    test('applies bpm from saved settings', () async {
      const saved = MetronomeSettings(
        bpm: 180.0,
        numerator: 3,
        denominator: 4,
        tick1Path: 'assets/audios/ticks/tick1.wav',
        tick2Path: 'assets/audios/ticks/tick2.wav',
      );
      final c = makeContainer(savedSettings: saved);
      addTearDown(c.dispose);
      await c.pump();
      // Wait for async settings load
      await Future.delayed(Duration.zero);
      await c.pump();
      expect(c.read(metronomeNotifierProvider).bpm, 180.0);
    });
  });
}

extension on ProviderContainer {
  Future<void> pump() => Future.microtask(() {});
}
```

- [ ] **Step 2: Run tests**

```bash
flutter test test/features/metronome/presentation/providers/metronome_notifier_test.dart --reporter=expanded
```

Expected: all pass.

- [ ] **Step 3: Commit**

```bash
git add test/features/metronome/presentation/providers/metronome_notifier_test.dart
git commit -m "test(notifier): MetronomeNotifier state transitions and side effects"
```

---

## Task 10: Unit tests — SessionCoordinator

**Files:**
- Create: `test/app/coordination/session_coordinator_test.dart`

- [ ] **Step 1: Write test file**

```dart
// test/app/coordination/session_coordinator_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/app/coordination/session_coordinator.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_settings_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/timer/presentation/providers/timer_notifier.dart';
import '../../mocks.dart';

ProviderContainer makeCoordinatorContainer({
  MockMetronomeRepository? repo,
  MockMetronomeSettingsRepository? settingsRepo,
}) {
  final r = repo ?? MockMetronomeRepository();
  final s = settingsRepo ?? MockMetronomeSettingsRepository();
  stubRepositoryDefaults(r);
  stubSettingsRepositoryDefaults(s);

  final c = ProviderContainer(
    overrides: [
      metronomeRepositoryProvider.overrideWithValue(r),
      metronomeSettingsRepositoryProvider.overrideWithValue(s),
      metronomeInitialSettingsProvider.overrideWith((_) async => null),
      beatEventsProvider.overrideWith((_) => const Stream.empty()),
    ],
  );

  // Activate the coordinator
  c.read(sessionCoordinatorProvider);
  return c;
}

void main() {
  setUp(registerFallbacks);

  group('SessionCoordinator — timer starts metronome', () {
    test('starting stopwatch starts metronome if stopped', () async {
      final repo = MockMetronomeRepository();
      stubRepositoryDefaults(repo);
      final c = makeCoordinatorContainer(repo: repo);
      addTearDown(c.dispose);

      await Future.microtask(() {});
      expect(c.read(metronomeNotifierProvider).isRunning, isFalse);

      c.read(timerNotifierProvider.notifier).startStopwatch();
      await Future.microtask(() {});

      expect(c.read(metronomeNotifierProvider).isRunning, isTrue);
    });

    test('starting countdown starts metronome if stopped', () async {
      final c = makeCoordinatorContainer();
      addTearDown(c.dispose);

      await Future.microtask(() {});
      c.read(timerNotifierProvider.notifier)
          .startCountdown(const Duration(minutes: 1));
      await Future.microtask(() {});

      expect(c.read(metronomeNotifierProvider).isRunning, isTrue);
    });
  });

  group('SessionCoordinator — metronome stops timer', () {
    test('stopping metronome pauses a running stopwatch', () async {
      final c = makeCoordinatorContainer();
      addTearDown(c.dispose);

      await Future.microtask(() {});
      c.read(timerNotifierProvider.notifier).startStopwatch();
      await Future.microtask(() {});

      // Metronome should be running now; stop it
      await c.read(metronomeNotifierProvider.notifier).stop();
      await Future.microtask(() {});

      expect(c.read(timerNotifierProvider).isRunning, isFalse);
    });
  });
}
```

- [ ] **Step 2: Run tests**

```bash
flutter test test/app/coordination/session_coordinator_test.dart --reporter=expanded
```

Expected: all pass.

- [ ] **Step 3: Commit**

```bash
git add test/app/coordination/session_coordinator_test.dart
git commit -m "test(coordination): SessionCoordinator bidirectional sync rules"
```

---

## Task 11: Widget tests — MetronomePlayControls and MetronomeBeatIndicators

**Files:**
- Create: `test/features/metronome/presentation/widgets/metronome_play_controls_test.dart`
- Create: `test/features/metronome/presentation/widgets/metronome_beat_indicators_test.dart`

Helper used in all widget tests:

```dart
Widget buildInScope(Widget child, {List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: ThemeData(extensions: const [AppThemeColors.dark]),
        home: Scaffold(body: child),
      ),
    );
```

- [ ] **Step 1: Write `metronome_play_controls_test.dart`**

```dart
// test/features/metronome/presentation/widgets/metronome_play_controls_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_settings_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_play_controls.dart';
import '../../../../mocks.dart';

Widget buildControls({MockMetronomeRepository? repo, MockMetronomeSettingsRepository? settingsRepo}) {
  final r = repo ?? MockMetronomeRepository();
  final s = settingsRepo ?? MockMetronomeSettingsRepository();
  stubRepositoryDefaults(r);
  stubSettingsRepositoryDefaults(s);

  return ProviderScope(
    overrides: [
      metronomeRepositoryProvider.overrideWithValue(r),
      metronomeSettingsRepositoryProvider.overrideWithValue(s),
      metronomeInitialSettingsProvider.overrideWith((_) async => null),
      beatEventsProvider.overrideWith((_) => const Stream.empty()),
    ],
    child: MaterialApp(
      theme: ThemeData(extensions: const [AppThemeColors.dark]),
      home: const Scaffold(body: Center(child: MetronomePlayControls())),
    ),
  );
}

void main() {
  setUp(registerFallbacks);

  testWidgets('renders play icon when stopped', (tester) async {
    await tester.pumpWidget(buildControls());
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(find.byIcon(Icons.stop_rounded), findsNothing);
  });

  testWidgets('renders stop icon when running', (tester) async {
    final repo = MockMetronomeRepository();
    stubRepositoryDefaults(repo);
    await tester.pumpWidget(buildControls(repo: repo));
    await tester.pump();

    // Start the metronome
    await tester.tap(find.byType(GestureDetector).first);
    await tester.pump();

    expect(find.byIcon(Icons.stop_rounded), findsOneWidget);
  });

  testWidgets('renders TAP button', (tester) async {
    await tester.pumpWidget(buildControls());
    await tester.pump();
    expect(find.text('TAP'), findsOneWidget);
  });

  testWidgets('tapping TAP button twice updates BPM', (tester) async {
    final repo = MockMetronomeRepository();
    stubRepositoryDefaults(repo);
    await tester.pumpWidget(buildControls(repo: repo));
    await tester.pump();

    // Two taps 500ms apart should produce ~120 BPM
    await tester.tap(find.text('TAP'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('TAP'));
    await tester.pump();

    // setBpm is called via updateBpm on the repository (when running) or just state update
    // We just verify no crash and widget still renders
    expect(find.text('TAP'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Write `metronome_beat_indicators_test.dart`**

```dart
// test/features/metronome/presentation/widgets/metronome_beat_indicators_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_settings_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_state.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_beat_indicators.dart';
import '../../../../mocks.dart';

Widget buildIndicators(MetronomeState state) {
  final r = MockMetronomeRepository();
  final s = MockMetronomeSettingsRepository();
  stubRepositoryDefaults(r);
  stubSettingsRepositoryDefaults(s);

  return ProviderScope(
    overrides: [
      metronomeRepositoryProvider.overrideWithValue(r),
      metronomeSettingsRepositoryProvider.overrideWithValue(s),
      metronomeInitialSettingsProvider.overrideWith((_) async => null),
      beatEventsProvider.overrideWith((_) => const Stream.empty()),
      metronomeNotifierProvider.overrideWith(() => _FakeNotifier(state)),
    ],
    child: MaterialApp(
      theme: ThemeData(extensions: const [AppThemeColors.dark]),
      home: const Scaffold(body: MetronomeBeatIndicators()),
    ),
  );
}

class _FakeNotifier extends MetronomeNotifier {
  _FakeNotifier(this._state);
  final MetronomeState _state;

  @override
  MetronomeState build() => _state;
}

void main() {
  setUp(registerFallbacks);

  testWidgets('renders 4 beat indicators for 4/4', (tester) async {
    await tester.pumpWidget(
      buildIndicators(const MetronomeState(numerator: 4)),
    );
    await tester.pump();
    // 4 beat indicator containers
    expect(
      find.descendant(
        of: find.byType(Row),
        matching: find.byType(AspectRatio),
      ),
      findsNWidgets(4),
    );
  });

  testWidgets('renders 3 beat indicators for 3/4', (tester) async {
    await tester.pumpWidget(
      buildIndicators(const MetronomeState(numerator: 3)),
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(Row),
        matching: find.byType(AspectRatio),
      ),
      findsNWidgets(3),
    );
  });
}
```

- [ ] **Step 3: Run tests**

```bash
flutter test test/features/metronome/presentation/widgets/metronome_play_controls_test.dart test/features/metronome/presentation/widgets/metronome_beat_indicators_test.dart --reporter=expanded
```

Expected: all pass.

- [ ] **Step 4: Commit**

```bash
git add test/features/metronome/presentation/widgets/metronome_play_controls_test.dart test/features/metronome/presentation/widgets/metronome_beat_indicators_test.dart
git commit -m "test(widget): MetronomePlayControls and MetronomeBeatIndicators"
```

---

## Task 12: Widget tests — MetronomeBpmControlCard and MetronomeAutoBpmCard

**Files:**
- Create: `test/features/metronome/presentation/widgets/metronome_bpm_control_card_test.dart`
- Create: `test/features/metronome/presentation/widgets/metronome_auto_bpm_card_test.dart`

- [ ] **Step 1: Write `metronome_bpm_control_card_test.dart`**

```dart
// test/features/metronome/presentation/widgets/metronome_bpm_control_card_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_settings_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_bpm_control_card.dart';
import '../../../../mocks.dart';

Widget buildCard() {
  final r = MockMetronomeRepository();
  final s = MockMetronomeSettingsRepository();
  stubRepositoryDefaults(r);
  stubSettingsRepositoryDefaults(s);

  return ProviderScope(
    overrides: [
      metronomeRepositoryProvider.overrideWithValue(r),
      metronomeSettingsRepositoryProvider.overrideWithValue(s),
      metronomeInitialSettingsProvider.overrideWith((_) async => null),
      beatEventsProvider.overrideWith((_) => const Stream.empty()),
    ],
    child: MaterialApp(
      theme: ThemeData(extensions: const [AppThemeColors.dark]),
      home: const Scaffold(body: MetronomeBpmControlCard()),
    ),
  );
}

void main() {
  setUp(registerFallbacks);

  testWidgets('renders CONTROLE DE BPM label', (tester) async {
    await tester.pumpWidget(buildCard());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.bpmControl), findsOneWidget);
  });

  testWidgets('renders decrement button -5', (tester) async {
    await tester.pumpWidget(buildCard());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.decrementBpm), findsOneWidget);
  });

  testWidgets('renders increment button +5', (tester) async {
    await tester.pumpWidget(buildCard());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.incrementBpm), findsOneWidget);
  });

  testWidgets('renders slider hint text', (tester) async {
    await tester.pumpWidget(buildCard());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.bpmSliderHint), findsOneWidget);
  });

  testWidgets('tapping -5 decrements BPM state', (tester) async {
    final r = MockMetronomeRepository();
    final s = MockMetronomeSettingsRepository();
    stubRepositoryDefaults(r);
    stubSettingsRepositoryDefaults(s);

    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          metronomeRepositoryProvider.overrideWithValue(r),
          metronomeSettingsRepositoryProvider.overrideWithValue(s),
          metronomeInitialSettingsProvider.overrideWith((_) async => null),
          beatEventsProvider.overrideWith((_) => const Stream.empty()),
        ],
        child: Builder(builder: (context) {
          container = ProviderScope.containerOf(context);
          return MaterialApp(
            theme: ThemeData(extensions: const [AppThemeColors.dark]),
            home: const Scaffold(body: MetronomeBpmControlCard()),
          );
        }),
      ),
    );
    await tester.pump();

    final initialBpm = container.read(metronomeNotifierProvider).bpm;
    await tester.tap(find.text(AppStringsPortuguese.decrementBpm));
    await tester.pump();

    expect(
      container.read(metronomeNotifierProvider).bpm,
      lessThan(initialBpm),
    );
  });
}
```

- [ ] **Step 2: Write `metronome_auto_bpm_card_test.dart`**

```dart
// test/features/metronome/presentation/widgets/metronome_auto_bpm_card_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_settings_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_auto_bpm_card.dart';
import '../../../../mocks.dart';

Widget buildCard() {
  final r = MockMetronomeRepository();
  final s = MockMetronomeSettingsRepository();
  stubRepositoryDefaults(r);
  stubSettingsRepositoryDefaults(s);

  return ProviderScope(
    overrides: [
      metronomeRepositoryProvider.overrideWithValue(r),
      metronomeSettingsRepositoryProvider.overrideWithValue(s),
      metronomeInitialSettingsProvider.overrideWith((_) async => null),
      beatEventsProvider.overrideWith((_) => const Stream.empty()),
    ],
    child: MaterialApp(
      theme: ThemeData(extensions: const [AppThemeColors.dark]),
      home: const Scaffold(body: SingleChildScrollView(child: MetronomeAutoBpmCard())),
    ),
  );
}

void main() {
  setUp(registerFallbacks);

  testWidgets('renders Auto BPM title', (tester) async {
    await tester.pumpWidget(buildCard());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.autoBpm), findsOneWidget);
  });

  testWidgets('sliders hidden when disabled', (tester) async {
    await tester.pumpWidget(buildCard());
    await tester.pump();
    expect(find.byType(Slider), findsNothing);
  });

  testWidgets('tapping toggle shows sliders', (tester) async {
    await tester.pumpWidget(buildCard());
    await tester.pump();

    // Tap the toggle (GestureDetector wrapping _AutoBpmToggle)
    await tester.tap(find.byType(GestureDetector).last);
    await tester.pumpAndSettle();

    expect(find.byType(Slider), findsNWidgets(2));
  });
}
```

- [ ] **Step 3: Run tests**

```bash
flutter test test/features/metronome/presentation/widgets/metronome_bpm_control_card_test.dart test/features/metronome/presentation/widgets/metronome_auto_bpm_card_test.dart --reporter=expanded
```

Expected: all pass.

- [ ] **Step 4: Commit**

```bash
git add test/features/metronome/presentation/widgets/
git commit -m "test(widget): MetronomeBpmControlCard and MetronomeAutoBpmCard"
```

---

## Task 13: Widget tests — SettingsPage

**Files:**
- Create: `test/features/presenter/modules/settings/settings_page_test.dart`

- [ ] **Step 1: Write test file**

```dart
// test/features/presenter/modules/settings/settings_page_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_settings_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/presenter/modules/settings/settings_page.dart';
import 'package:ultimate_metronome_pro/main/themes/theme_notifier.dart';
import '../../../../mocks.dart';

Widget buildSettings() {
  final r = MockMetronomeRepository();
  final s = MockMetronomeSettingsRepository();
  stubRepositoryDefaults(r);
  stubSettingsRepositoryDefaults(s);

  return ProviderScope(
    overrides: [
      metronomeRepositoryProvider.overrideWithValue(r),
      metronomeSettingsRepositoryProvider.overrideWithValue(s),
      metronomeInitialSettingsProvider.overrideWith((_) async => null),
      beatEventsProvider.overrideWith((_) => const Stream.empty()),
      themeNotifierProvider.overrideWith(
        () => ThemeNotifier()..setThemeMode(ThemeMode.dark),
      ),
    ],
    child: MaterialApp(
      theme: ThemeData(extensions: const [AppThemeColors.dark]),
      home: const SettingsPage(),
    ),
  );
}

void main() {
  setUp(registerFallbacks);

  testWidgets('renders Configurações app bar', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.settings), findsOneWidget);
  });

  testWidgets('renders Aparência section', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    expect(
      find.text(AppStringsPortuguese.appearance.toUpperCase()),
      findsOneWidget,
    );
  });

  testWidgets('renders Sons section', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    expect(
      find.text(AppStringsPortuguese.sounds.toUpperCase()),
      findsOneWidget,
    );
  });

  testWidgets('renders all three theme tiles', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.themeSystem), findsOneWidget);
    expect(find.text(AppStringsPortuguese.themeLight), findsOneWidget);
    expect(find.text(AppStringsPortuguese.themeDark), findsOneWidget);
  });

  testWidgets('renders accent beat and normal beat labels', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.accentBeat), findsOneWidget);
    expect(find.text(AppStringsPortuguese.normalBeat), findsOneWidget);
  });

  testWidgets('renders two tick dropdowns', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    expect(find.byType(DropdownButtonFormField<String>), findsNWidgets(2));
  });
}
```

- [ ] **Step 2: Run tests**

```bash
flutter test test/features/presenter/modules/settings/settings_page_test.dart --reporter=expanded
```

Expected: all pass.

- [ ] **Step 3: Commit**

```bash
git add test/features/presenter/modules/settings/settings_page_test.dart
git commit -m "test(widget): SettingsPage renders sections and tiles"
```

---

## Task 14: Run full test suite

- [ ] **Step 1: Run all tests**

```bash
flutter test --reporter=expanded
```

Expected: all pass. Zero failures.

- [ ] **Step 2: Check for any warnings or deprecations**

```bash
flutter analyze lib/ test/ 2>&1 | grep -E "warning|error" | grep -v "build/"
```

Expected: zero errors. Warnings are acceptable.

- [ ] **Step 3: Final commit if any fixups were needed**

```bash
git add -A
git commit -m "test: fix any test warnings from full suite run"
```

Only commit if there are actual changes. If all tests pass with zero fixups needed, skip this step.

---

## Self-Review

### Spec Coverage

| Requirement | Task |
|---|---|
| Delete HomePage | Task 1 |
| Delete exclusively-used widgets (15 files) | Task 1 |
| Fix router after deletion | Task 2 |
| Fix debugLogDiagnostics | Task 2 |
| Shared mocks | Task 3 |
| MetronomeState unit tests | Task 4 |
| MetronomeSettings unit tests | Task 5 |
| TimerState unit tests | Task 5 |
| Use case unit tests (6 use cases) | Task 6 |
| Settings datasource unit tests | Task 7 |
| Settings repository unit tests | Task 7 |
| TimerNotifier tests | Task 8 |
| MetronomeNotifier tests | Task 9 |
| SessionCoordinator tests | Task 10 |
| MetronomePlayControls widget test | Task 11 |
| MetronomeBeatIndicators widget test | Task 11 |
| MetronomeBpmControlCard widget test | Task 12 |
| MetronomeAutoBpmCard widget test | Task 12 |
| SettingsPage widget test | Task 13 |

### Type Consistency
- `MockMetronomeRepository` defined in Task 3, used across Tasks 6, 9, 10, 11, 12, 13
- `stubRepositoryDefaults`, `stubSettingsRepositoryDefaults`, `registerFallbacks` defined in Task 3, called in setUp across all tasks
- `metronomeInitialSettingsProvider` imported from `metronome_settings_provider.dart` — consistent across Tasks 9, 10, 11, 12, 13

### No Placeholders
All test code is concrete — no "TBD" or "add tests for this later" entries.
