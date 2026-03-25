import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_repository.dart';

/// Inicia o metrônomo validando os parâmetros de domínio.
class StartMetronomeUseCase {
  const StartMetronomeUseCase(this._repository);

  final MetronomeRepository _repository;

  Future<void> call({
    required int intervalMs,
    required int numerator,
    required List<bool> mutePattern,
  }) {
    assert(intervalMs > 0, 'intervalMs deve ser positivo');
    assert(numerator > 0, 'numerator deve ser positivo');
    assert(mutePattern.isNotEmpty, 'mutePattern não pode ser vazio');
    return _repository.start(
      intervalMs: intervalMs,
      numerator: numerator,
      mutePattern: mutePattern,
    );
  }
}
