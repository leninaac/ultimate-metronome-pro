import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_repository.dart';

/// Atualiza os sons de tick no engine nativo.
class UpdateSoundsUseCase {
  const UpdateSoundsUseCase(this._repository);

  final MetronomeRepository _repository;

  Future<void> call({
    required String tick1Path,
    required String tick2Path,
  }) => _repository.updateSounds(tick1Path: tick1Path, tick2Path: tick2Path);
}