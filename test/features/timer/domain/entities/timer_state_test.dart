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
