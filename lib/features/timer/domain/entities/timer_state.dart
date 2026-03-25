import 'package:freezed_annotation/freezed_annotation.dart';

part 'timer_state.freezed.dart';

enum TimerMode { indefinite, stopwatch, countdown }

@freezed
class TimerState with _$TimerState {
  const factory TimerState({
    @Default(TimerMode.indefinite) TimerMode mode,
    @Default(false) bool isRunning,

    /// Tempo decorrido (modo stopwatch).
    @Default(Duration.zero) Duration elapsed,

    /// Duração total configurada (modo countdown).
    @Default(Duration.zero) Duration countdownTarget,

    /// Tempo restante (modo countdown).
    @Default(Duration.zero) Duration remaining,
  }) = _TimerState;

  const TimerState._();

  bool get isStopwatch => mode == TimerMode.stopwatch;
  bool get isCountdown => mode == TimerMode.countdown;
  bool get isIndefinite => mode == TimerMode.indefinite;

  bool get isCountdownFinished =>
      isCountdown && remaining == Duration.zero && !isRunning;
}