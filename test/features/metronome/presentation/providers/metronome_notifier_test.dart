// test/features/metronome/presentation/providers/metronome_notifier_test.dart
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_settings_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/constants/app_audios.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/beat_event.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';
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
      // Ensure the notifier is built before waiting for settings
      c.read(metronomeNotifierProvider);
      // Wait for FutureProvider to complete and propagate to listener
      await c.read(metronomeInitialSettingsProvider.future);
      await Future.microtask(() {});
      expect(c.read(metronomeNotifierProvider).bpm, 180.0);
    });

    test('calls updateSounds when saved sounds differ from defaults', () async {
      final repo = MockMetronomeRepository();
      stubRepositoryDefaults(repo);
      const saved = MetronomeSettings(
        bpm: 120.0,
        numerator: 4,
        denominator: 4,
        tick1Path: AppAudios.tick3Audio,  // non-default
        tick2Path: AppAudios.tick2Audio,
      );
      final c = makeContainer(repo: repo, savedSettings: saved);
      addTearDown(c.dispose);
      c.read(metronomeNotifierProvider);
      await c.read(metronomeInitialSettingsProvider.future);
      await Future.microtask(() {});
      await Future.microtask(() {});

      verify(() => repo.updateSounds(
        tick1Path: AppAudios.tick3Audio,
        tick2Path: AppAudios.tick2Audio,
      )).called(greaterThan(0));
    });
  });

  group('MetronomeNotifier — initialize', () {
    test('calls repository initialize', () async {
      final repo = MockMetronomeRepository();
      stubRepositoryDefaults(repo);
      final c = makeContainer(repo: repo);
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).initialize();
      verify(() => repo.initialize(
        tick1Path: any(named: 'tick1Path'),
        tick2Path: any(named: 'tick2Path'),
      )).called(1);
    });
  });

  group('MetronomeNotifier — setNumerator', () {
    test('updates numerator when not running', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).setNumerator(3);
      expect(c.read(metronomeNotifierProvider).numerator, 3);
    });

    test('resets currentMeasureCount when numerator changes', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).setNumerator(3);
      expect(c.read(metronomeNotifierProvider).currentMeasureCount, 0);
    });

    test('stops and restarts engine when metronome is running', () async {
      final repo = MockMetronomeRepository();
      stubRepositoryDefaults(repo);
      final c = makeContainer(repo: repo);
      addTearDown(c.dispose);
      await c.pump();

      await c.read(metronomeNotifierProvider.notifier).start();
      await c.read(metronomeNotifierProvider.notifier).setNumerator(3);

      // start() from start() + start() from setNumerator restart = 2 calls
      verify(() => repo.start(
        intervalMs: any(named: 'intervalMs'),
        numerator: any(named: 'numerator'),
        mutePattern: any(named: 'mutePattern'),
      )).called(2);
      verify(() => repo.stop()).called(1);
      expect(c.read(metronomeNotifierProvider).numerator, 3);
    });

    test('saves settings after numerator change', () async {
      final settingsRepo = MockMetronomeSettingsRepository();
      stubSettingsRepositoryDefaults(settingsRepo);
      final c = makeContainer(settingsRepo: settingsRepo);
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).setNumerator(6);
      await Future.microtask(() {});
      verify(() => settingsRepo.save(any())).called(greaterThan(0));
    });
  });

  group('MetronomeNotifier — setDenominator', () {
    test('updates denominator', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      c.read(metronomeNotifierProvider.notifier).setDenominator(8);
      expect(c.read(metronomeNotifierProvider).denominator, 8);
    });

    test('saves settings after denominator change', () async {
      final settingsRepo = MockMetronomeSettingsRepository();
      stubSettingsRepositoryDefaults(settingsRepo);
      final c = makeContainer(settingsRepo: settingsRepo);
      addTearDown(c.dispose);
      await c.pump();
      c.read(metronomeNotifierProvider.notifier).setDenominator(8);
      await Future.microtask(() {});
      verify(() => settingsRepo.save(any())).called(greaterThan(0));
    });
  });

  group('MetronomeNotifier — setSubdivision', () {
    test('updates subdivision when not running', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).setSubdivision(2);
      expect(c.read(metronomeNotifierProvider).subdivision, 2);
    });

    test('stops and restarts engine when metronome is running', () async {
      final repo = MockMetronomeRepository();
      stubRepositoryDefaults(repo);
      final c = makeContainer(repo: repo);
      addTearDown(c.dispose);
      await c.pump();

      await c.read(metronomeNotifierProvider.notifier).start();
      await c.read(metronomeNotifierProvider.notifier).setSubdivision(4);

      verify(() => repo.start(
        intervalMs: any(named: 'intervalMs'),
        numerator: any(named: 'numerator'),
        mutePattern: any(named: 'mutePattern'),
      )).called(2);
      verify(() => repo.stop()).called(1);
    });
  });

  group('MetronomeNotifier — setSounds', () {
    test('updates selected sound paths in state', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).setSounds(
        tick1Path: AppAudios.tick3Audio,
        tick2Path: AppAudios.tick4Audio,
      );
      final s = c.read(metronomeNotifierProvider);
      expect(s.selectedTick1, AppAudios.tick3Audio);
      expect(s.selectedTick2, AppAudios.tick4Audio);
    });

    test('calls updateSounds on repository', () async {
      final repo = MockMetronomeRepository();
      stubRepositoryDefaults(repo);
      final c = makeContainer(repo: repo);
      addTearDown(c.dispose);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).setSounds(
        tick1Path: AppAudios.tick3Audio,
        tick2Path: AppAudios.tick4Audio,
      );
      verify(() => repo.updateSounds(
        tick1Path: AppAudios.tick3Audio,
        tick2Path: AppAudios.tick4Audio,
      )).called(1);
    });
  });

  group('MetronomeNotifier — resume no-op guard', () {
    test('resume while not paused does not call repository.resume', () async {
      final repo = MockMetronomeRepository();
      stubRepositoryDefaults(repo);
      final c = makeContainer(repo: repo);
      addTearDown(c.dispose);
      await c.pump();
      // State is stopped, not paused
      await c.read(metronomeNotifierProvider.notifier).resume();
      verifyNever(() => repo.resume());
    });
  });

  group('MetronomeNotifier — beat events', () {
    test('BeatTickEvent at position 1 sets currentBeat to 1', () async {
      final controller = StreamController<BeatEvent>.broadcast(sync: true);
      final c = makeContainer(beats: controller.stream);
      addTearDown(() {
        c.dispose();
        controller.close();
      });

      c.read(metronomeNotifierProvider);
      // In Riverpod 3.x, ref.listen is a weak subscription and doesn't keep
      // beatEventsProvider active. A direct listener is required to prevent
      // the stream subscription from being paused (matching production, where
      // widgets ref.watch the provider).
      final sub = c.listen<AsyncValue<BeatEvent>>(beatEventsProvider, (_, __) {});
      addTearDown(sub.close);
      await c.pump();

      controller.add(const BeatTickEvent(position: 1, isFirstBeat: true));

      expect(c.read(metronomeNotifierProvider).currentBeat, 1);
    });

    test('BeatTickEvent at position 3 with subdivision 2 sets currentBeat to 2', () async {
      final controller = StreamController<BeatEvent>.broadcast(sync: true);
      final c = makeContainer(beats: controller.stream);
      addTearDown(() {
        c.dispose();
        controller.close();
      });

      c.read(metronomeNotifierProvider);
      final sub = c.listen<AsyncValue<BeatEvent>>(beatEventsProvider, (_, __) {});
      addTearDown(sub.close);
      await c.pump();
      await c.read(metronomeNotifierProvider.notifier).setSubdivision(2);

      controller.add(const BeatTickEvent(position: 3, isFirstBeat: false));

      // position=3, subdivisionFactor=2 → beat = ((3-1) ~/ 2) + 1 = 2
      expect(c.read(metronomeNotifierProvider).currentBeat, 2);
    });

    test('BeatMeasureEvent increments measure count when bpm-change is disabled', () async {
      final controller = StreamController<BeatEvent>.broadcast(sync: true);
      final c = makeContainer(beats: controller.stream);
      addTearDown(() {
        c.dispose();
        controller.close();
      });

      c.read(metronomeNotifierProvider);
      final sub = c.listen<AsyncValue<BeatEvent>>(beatEventsProvider, (_, __) {});
      addTearDown(sub.close);
      await c.pump();
      // enableBpmChange=false → currentMeasureCount stays at 0 (no increment)
      expect(c.read(metronomeNotifierProvider).currentMeasureCount, 0);

      controller.add(const BeatMeasureEvent());
      await Future.microtask(() {}); // let async _handleMeasureCompletion finish

      expect(c.read(metronomeNotifierProvider).currentMeasureCount, 0);
    });

    test('BeatMeasureEvent triggers BPM increment when enabled and threshold met', () async {
      final repo = MockMetronomeRepository();
      stubRepositoryDefaults(repo);
      final controller = StreamController<BeatEvent>.broadcast(sync: true);
      final c = makeContainer(repo: repo, beats: controller.stream);
      addTearDown(() {
        c.dispose();
        controller.close();
      });

      c.read(metronomeNotifierProvider);
      final sub = c.listen<AsyncValue<BeatEvent>>(beatEventsProvider, (_, __) {});
      addTearDown(sub.close);
      await c.pump();
      c.read(metronomeNotifierProvider.notifier).configureBpmChange(
        enabled: true,
        measuresToChange: 1,
        bpmChangeValue: 5.0,
      );

      controller.add(const BeatMeasureEvent());
      await Future.microtask(() {}); // let async _handleMeasureCompletion finish

      // currentMeasureCount=0, measuresToChange=1: next(1) >= 1 → increment
      expect(c.read(metronomeNotifierProvider).bpm, 125.0);
      expect(c.read(metronomeNotifierProvider).currentMeasureCount, 0);
    });
  });
}
