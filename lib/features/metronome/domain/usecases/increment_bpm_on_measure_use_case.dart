import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_repository.dart';

/// Resultado do incremento de BPM por compasso.
typedef BpmIncrementResult = ({double? newBpm, int newMeasureCount});

/// Regra de negócio: ao completar N compassos, incrementa o BPM em X.
/// Encapsula a lógica que antes estava em MetronomeNotifier._handleMeasureCompletion.
class IncrementBpmOnMeasureUseCase {
  const IncrementBpmOnMeasureUseCase(this._repository);

  final MetronomeRepository _repository;

  /// Avalia se o compasso completado dispara incremento de BPM.
  ///
  /// Retorna [newBpm] com o novo valor se houve incremento (e já atualizou
  /// o engine), ou `null` se apenas o contador de compassos avançou.
  Future<BpmIncrementResult> call({
    required bool enableBpmChange,
    required double bpm,
    required double bpmChangeValue,
    required int currentMeasureCount,
    required int measuresToChange,
  }) async {
    if (!enableBpmChange) {
      return (newBpm: null, newMeasureCount: currentMeasureCount);
    }

    final next = currentMeasureCount + 1;
    if (next >= measuresToChange) {
      final newBpm = (bpm + bpmChangeValue).clamp(20.0, 300.0);
      await _repository.updateBpm(intervalMs: (60000 / newBpm).round());
      return (newBpm: newBpm, newMeasureCount: 0);
    }

    return (newBpm: null, newMeasureCount: next);
  }
}
