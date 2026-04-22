import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/features/timer/domain/entities/timer_state.dart';

final timerNotifierProvider =
    NotifierProvider<TimerNotifier, TimerState>(TimerNotifier.new);

/// Gerencia o estado do timer (stopwatch e countdown).
///
/// NÃO conhece o MetronomeNotifier — a coordenação entre timer e metrônomo
/// é responsabilidade do SessionCoordinator (lib/app/coordination/).
class TimerNotifier extends Notifier<TimerState> {
  final _stopwatch = Stopwatch();
  Timer? _ticker;

  @override
  TimerState build() {
    ref.onDispose(_cleanup);
    return const TimerState();
  }

  // ─── Stopwatch ────────────────────────────────────────────────────────────

  void startStopwatch() {
    if (state.isRunning) return;
    if (state.isCountdown) _stopCountdown();

    _stopwatch.start();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      state = state.copyWith(elapsed: _stopwatch.elapsed);
    });
    state = state.copyWith(mode: TimerMode.stopwatch, isRunning: true);
  }

  void pauseStopwatch() {
    _stopwatch.stop();
    _ticker?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void resetStopwatch() {
    _cleanup();
    state = const TimerState();
  }

  // ─── Countdown ────────────────────────────────────────────────────────────

  void startCountdown(Duration target) {
    if (state.isRunning) return;
    if (state.isStopwatch) pauseStopwatch();

    final effective = target == Duration.zero ? state.countdownTarget : target;
    if (effective == Duration.zero) return;

    _stopwatch.reset();
    _stopwatch.start();

    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final remaining = effective - _stopwatch.elapsed;
      if (remaining <= Duration.zero) {
        _finishCountdown();
      } else {
        state = state.copyWith(remaining: remaining);
      }
    });

    state = state.copyWith(
      mode: TimerMode.countdown,
      countdownTarget: effective,
      remaining: effective,
      isRunning: true,
    );
  }

  void pauseCountdown() {
    _stopwatch.stop();
    _ticker?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void resetCountdown() {
    _cleanup();
    state = const TimerState();
  }

  void setCountdownTarget(Duration target) {
    state = state.copyWith(countdownTarget: target, remaining: target);
  }

  // ─── Internals ────────────────────────────────────────────────────────────

  void _finishCountdown() {
    _cleanup();
    // Sinaliza finalização — SessionCoordinator reage parando o metrônomo e disparando alarme.
    state = state.copyWith(isRunning: false, remaining: Duration.zero);
  }

  void _stopCountdown() {
    _cleanup();
    state = state.copyWith(isRunning: false);
  }

  void _cleanup() {
    _ticker?.cancel();
    _ticker = null;
    _stopwatch
      ..stop()
      ..reset();
  }
}
