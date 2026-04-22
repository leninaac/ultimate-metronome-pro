// test/app/coordination/session_coordinator_test.dart
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/app/coordination/session_coordinator.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_settings_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/timer/domain/entities/timer_state.dart';
import 'package:ultimate_metronome_pro/features/timer/presentation/providers/timer_notifier.dart';

import '../../mocks.dart';

/// Fake notifier that allows programmatic state injection for testing
/// coordinator reactions without relying on timers.
class _SettableTimerNotifier extends TimerNotifier {
  void forceState(TimerState s) => state = s;
}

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

ProviderContainer makeSettableTimerContainer({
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
      timerNotifierProvider.overrideWith(() => _SettableTimerNotifier()),
    ],
  );

  c.read(sessionCoordinatorProvider);
  return c;
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Prevent MissingPluginException from the alarm MethodChannel in tests.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('br.com.lenin.canuto.ultimateMetronomePro'),
          (_) async => null,
        );
  });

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
      c
          .read(timerNotifierProvider.notifier)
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

    test('stopping metronome pauses a running countdown', () async {
      final c = makeCoordinatorContainer();
      addTearDown(c.dispose);

      await Future.microtask(() {});
      c
          .read(timerNotifierProvider.notifier)
          .startCountdown(const Duration(minutes: 5));
      await Future.microtask(() {});

      // Coordinator started the metronome; now stop it
      await c.read(metronomeNotifierProvider.notifier).stop();
      await Future.microtask(() {});

      expect(c.read(timerNotifierProvider).isRunning, isFalse);
    });
  });

  group('SessionCoordinator — timer reset stops metronome', () {
    test('resetting stopwatch stops the metronome', () async {
      final c = makeCoordinatorContainer();
      addTearDown(c.dispose);

      await Future.microtask(() {});
      c.read(timerNotifierProvider.notifier).startStopwatch();
      await Future.microtask(() {});
      expect(c.read(metronomeNotifierProvider).isRunning, isTrue);

      c.read(timerNotifierProvider.notifier).resetStopwatch();
      await Future.microtask(() {});

      expect(c.read(metronomeNotifierProvider).isRunning, isFalse);
    });
  });

  group('SessionCoordinator — countdown finished stops metronome', () {
    test('countdown reaching zero stops the metronome', () async {
      final c = makeSettableTimerContainer();
      addTearDown(c.dispose);

      await Future.microtask(() {});

      final timerNotifier =
          c.read(timerNotifierProvider.notifier) as _SettableTimerNotifier;

      // Simulate: countdown starts → coordinator starts metronome
      timerNotifier.forceState(
        const TimerState(
          mode: TimerMode.countdown,
          isRunning: true,
          remaining: Duration(seconds: 10),
          countdownTarget: Duration(seconds: 10),
        ),
      );
      await Future.microtask(() {});
      await Future.microtask(() {});

      expect(c.read(metronomeNotifierProvider).isRunning, isTrue);

      // Simulate: countdown expires → remaining = 0, isRunning = false
      timerNotifier.forceState(
        const TimerState(
          mode: TimerMode.countdown,
          isRunning: false,
          remaining: Duration.zero,
          countdownTarget: Duration(seconds: 10),
        ),
      );
      await Future.microtask(() {});
      await Future.microtask(() {});

      expect(c.read(metronomeNotifierProvider).isRunning, isFalse);
    });
  });

  group('SessionCoordinator — timer paused stops metronome', () {
    test('pausing a running stopwatch stops the metronome', () async {
      final c = makeCoordinatorContainer();
      addTearDown(c.dispose);

      await Future.microtask(() {});
      c.read(timerNotifierProvider.notifier).startStopwatch();
      await Future.microtask(() {});
      expect(c.read(metronomeNotifierProvider).isRunning, isTrue);

      c.read(timerNotifierProvider.notifier).pauseStopwatch();
      await Future.microtask(() {});

      expect(c.read(metronomeNotifierProvider).isRunning, isFalse);
    });
  });

  group('SessionCoordinator — no duplicate start', () {
    test(
      'starting timer when metronome is already running does not call start again',
      () async {
        final repo = MockMetronomeRepository();
        stubRepositoryDefaults(repo);
        final c = makeCoordinatorContainer(repo: repo);
        addTearDown(c.dispose);

        await Future.microtask(() {});

        // Manually start the metronome first
        await c.read(metronomeNotifierProvider.notifier).start();
        expect(c.read(metronomeNotifierProvider).isRunning, isTrue);

        // Now start the timer — coordinator should NOT call start again
        c.read(timerNotifierProvider.notifier).startStopwatch();
        await Future.microtask(() {});

        // start() called once (manually), NOT again by coordinator
        verify(
          () => repo.start(
            intervalMs: any(named: 'intervalMs'),
            numerator: any(named: 'numerator'),
            mutePattern: any(named: 'mutePattern'),
          ),
        ).called(1);
      },
    );
  });
}
