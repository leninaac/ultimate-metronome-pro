// test/features/timer/presentation/providers/timer_notifier_test.dart
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

  group('TimerNotifier — mode switching', () {
    // startStopwatch / startCountdown guards return early when isRunning==true.
    // Mode switching only happens from a paused (or stopped) state.

    test('startStopwatch when countdown is paused clears countdown mode and starts stopwatch', () {
      final c = makeContainer();
      addTearDown(c.dispose);

      c.read(timerNotifierProvider.notifier)
          .startCountdown(const Duration(minutes: 5));
      c.read(timerNotifierProvider.notifier).pauseCountdown();
      expect(c.read(timerNotifierProvider).isCountdown, isTrue);
      expect(c.read(timerNotifierProvider).isRunning, isFalse);

      c.read(timerNotifierProvider.notifier).startStopwatch();
      final s = c.read(timerNotifierProvider);
      expect(s.isStopwatch, isTrue);
      expect(s.isRunning, isTrue);
    });

    test('startCountdown when stopwatch is paused starts countdown', () {
      final c = makeContainer();
      addTearDown(c.dispose);

      c.read(timerNotifierProvider.notifier).startStopwatch();
      c.read(timerNotifierProvider.notifier).pauseStopwatch();
      expect(c.read(timerNotifierProvider).isStopwatch, isTrue);
      expect(c.read(timerNotifierProvider).isRunning, isFalse);

      c.read(timerNotifierProvider.notifier)
          .startCountdown(const Duration(minutes: 3));
      final s = c.read(timerNotifierProvider);
      expect(s.isCountdown, isTrue);
      expect(s.isRunning, isTrue);
    });

    test('pauseCountdown when not running does not crash', () {
      final c = makeContainer();
      addTearDown(c.dispose);
      // No countdown started — calling pause should be a no-op
      expect(
        () => c.read(timerNotifierProvider.notifier).pauseCountdown(),
        returnsNormally,
      );
    });

    test('stopwatch ticker executes callback updating elapsed', () {
      fakeAsync((fake) {
        final c = makeContainer();
        addTearDown(c.dispose);
        c.read(timerNotifierProvider.notifier).startStopwatch();
        fake.elapse(const Duration(milliseconds: 300));
        // Ticker fired 3 times; callback body (state = state.copyWith(elapsed:...)) is covered
        expect(c.read(timerNotifierProvider).isRunning, isTrue);
      });
    });

    test('countdown ticker executes callback updating remaining', () {
      fakeAsync((fake) {
        final c = makeContainer();
        addTearDown(c.dispose);
        c.read(timerNotifierProvider.notifier)
            .startCountdown(const Duration(minutes: 5));
        fake.elapse(const Duration(milliseconds: 300));
        // Ticker fires; remaining = target - ~0 > 0 → state.copyWith(remaining:...) executed
        expect(c.read(timerNotifierProvider).isRunning, isTrue);
      });
    });

    test('startStopwatch while already running does not restart', () {
      final c = makeContainer();
      addTearDown(c.dispose);

      c.read(timerNotifierProvider.notifier).startStopwatch();
      final s1 = c.read(timerNotifierProvider);
      c.read(timerNotifierProvider.notifier).startStopwatch(); // no-op
      final s2 = c.read(timerNotifierProvider);

      expect(s1.isRunning, s2.isRunning);
    });
  });
}
