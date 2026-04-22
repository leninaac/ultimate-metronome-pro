import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_repository.dart';

/// Inicializa o engine nativo com os sons configurados.
/// Deve ser chamado uma vez ao iniciar o app.
class InitializeMetronomeUseCase {
  const InitializeMetronomeUseCase(this._repository);

  final MetronomeRepository _repository;

  Future<void> call({
    required String tick1Path,
    required String tick2Path,
  }) =>
      _repository.initialize(tick1Path: tick1Path, tick2Path: tick2Path);
}
