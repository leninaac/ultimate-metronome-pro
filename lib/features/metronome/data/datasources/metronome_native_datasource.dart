import 'package:ultimate_metronome_pro/features/metronome/domain/entities/beat_event.dart';

/// Contrato para comunicação com o engine nativo do metrônomo.
/// A implementação usa MethodChannel (comandos) e EventChannel (eventos de batida).
abstract interface class MetronomeNativeDataSource {
  /// Carrega os áudios de tick no engine nativo.
  /// Deve ser chamado antes de [start].
  Future<void> initialize({
    required String tick1Path,
    required String tick2Path,
  });

  /// Inicia o metrônomo com o intervalo em ms, o total de ticks por compasso
  /// e o padrão de mute por posição dentro de um beat.
  ///
  /// [mutePattern] é verificado no engine nativo (scheduling time) para
  /// garantir zero latência extra. true = soa, false = silêncio.
  Future<void> start({
    required int intervalMs,
    required int numerator,
    required List<bool> mutePattern,
  });

  /// Para o metrônomo e reseta a contagem de batidas.
  Future<void> stop();

  /// Pausa o metrônomo mantendo a posição atual.
  Future<void> pause();

  /// Retoma o metrônomo do ponto onde foi pausado.
  Future<void> resume();

  /// Atualiza o intervalo entre batidas sem reiniciar o engine.
  Future<void> updateBpm({required int intervalMs});

  /// Troca os áudios de tick sem parar o metrônomo.
  Future<void> updateSounds({
    required String tick1Path,
    required String tick2Path,
  });

  /// Stream de eventos emitidos pelo engine nativo a cada batida.
  Stream<BeatEvent> get beatEvents;
}