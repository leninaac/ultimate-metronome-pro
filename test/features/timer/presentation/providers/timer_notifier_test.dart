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
