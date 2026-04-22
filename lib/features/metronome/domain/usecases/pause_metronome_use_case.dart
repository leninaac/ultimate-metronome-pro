import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_repository.dart';

/// Pausa o metrônomo sem encerrar a sessão.
class PauseMetronomeUseCase {
  const PauseMetronomeUseCase(this._repository);

  final MetronomeRepository _repository;

  Future<void> call() => _repository.pause();
}