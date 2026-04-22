import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/core/services/notifications/alarm_notifier.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/timer/domain/entities/timer_state.dart';
import 'package:ultimate_metronome_pro/features/timer/presentation/providers/timer_notifier.dart';

/// Coordena a interação entre Timer e Metrônomo.
///
/// Nenhum dos dois notifiers se conhece mutuamente — a coordenação
/// centralizada aqui é a única ponte entre as duas features.
///
/// Regras:
/// - Timer inicia → Metrônomo inicia (se ainda não estiver rodando)
/// - Timer para/pausa → Metrônomo para
/// - Countdown finaliza → Metrônomo para + dispara alarme
final sessionCoordinatorProvider = Provider<void>((ref) {
  // Metrônomo parou → pausa o timer também.
  ref.listen(metronomeNotifierProvider, (previous, next) {
    if (previous?.isRunning == true && !next.isRunning) {
      final timerNotifier = ref.read(timerNotifierProvider.notifier);
      final timer = ref.read(timerNotifierProvider);
      if (timer.isRunning) {
        if (timer.isStopwatch) {
          timerNotifier.pauseStopwatch();
        } else if (timer.isCountdown) {
          timerNotifier.pauseCountdown();
        }
      }
    }
  });

  ref.listen<TimerState>(timerNotifierProvider, (previous, next) {
    final metronome = ref.read(metronomeNotifierProvider.notifier);

    // Timer começou a rodar → garante que metrônomo também inicia.
    if (previous?.isRunning == false && next.isRunning) {
      final metronomeState = ref.read(metronomeNotifierProvider);
      if (!metronomeState.isRunning) {
        metronome.start();
      }
      return;
    }

    // Countdown finalizou (estava rodando, agora parou com remaining = zero).
    if (previous?.isRunning == true &&
        !next.isRunning &&
        next.isCountdownFinished) {
      metronome.stop();
      AlarmNotifier.forPlatformSpecific(AppStringsPortuguese.alarmTitle, AppStringsPortuguese.alarmBody);
      return;
    }

    // Timer pausado manualmente → para o metrônomo.
    if (previous?.isRunning == true && !next.isRunning && !next.isCountdownFinished) {
      metronome.stop();
      return;
    }

    // Timer resetado (parado ou pausado) → para o metrônomo.
    if (previous?.isIndefinite == false && next.isIndefinite) {
      metronome.stop();
    }
  });
});
