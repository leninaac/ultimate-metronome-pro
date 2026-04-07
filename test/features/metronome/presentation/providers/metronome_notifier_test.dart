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
      // Ensure the notifier is built before waiting for settings
      c.read(metronomeNotifierProvider);
      // Wait for FutureProvider to complete and propagate to listener
      await c.read(metronomeInitialSettingsProvider.future);
      await Future.microtask(() {});
      expect(c.read(metronomeNotifierProvider).bpm, 180.0);
    });
  });
}

extension on ProviderContainer {
  Future<void> pump() => Future.microtask(() {});
}
