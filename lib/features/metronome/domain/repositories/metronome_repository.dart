import 'package:ultimate_metronome_pro/features/metronome/domain/entities/beat_event.dart';

/// Contrato de domínio para o engine de metrônomo.
/// A presentation layer depende desta abstração — nunca do datasource diretamente.
abstract interface class MetronomeRepository {
  /// Carrega os sons no engine nativo. Deve ser chamado antes de [start].
  Future<void> initialize({
    required String tick1Path,
    required String tick2Path,
  });

  /// Inicia o metrônomo com o intervalo em ms, o total de ticks por compasso
  /// e o padrão de mute por posição dentro de um beat.
  Future<void> start({
    required int intervalMs,
    required int numerator,
    required List<bool> mutePattern,
  });

  /// Para o metrônomo e reseta a posição.
  Future<void> stop();

  /// Pausa mantendo a posição atual.
  Future<void> pause();

  /// Retoma do ponto onde foi pausado.
  Future<void> resume();

  /// Atualiza o intervalo sem reiniciar o engine.
  Future<void> updateBpm({required int intervalMs});

  /// Troca os sons sem parar o metrônomo.
  Future<void> updateSounds({
    required String tick1Path,
    required String tick2Path,
  });

  /// Stream de eventos emitidos pelo engine a cada batida.
  Stream<BeatEvent> get beatEvents;
}
