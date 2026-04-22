import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_repository.dart';

/// Atualiza o BPM com clamping de domínio (20–300) e atualiza o engine.
class UpdateBpmUseCase {
  const UpdateBpmUseCase(this._repository);

  final MetronomeRepository _repository;

  /// Retorna o BPM aplicado (após clamping).
  Future<double> call({
    required double bpm,
    required bool isRunning,
    required int subdivisionFactor,
  }) async {
    final clamped = bpm.clamp(20.0, 300.0);
    if (isRunning) {
      await _repository.updateBpm(
        intervalMs: (60000 / clamped / subdivisionFactor).round(),
      );
    }
    return clamped;
  }
}
