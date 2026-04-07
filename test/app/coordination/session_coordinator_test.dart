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
