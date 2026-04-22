import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_repository.dart';

/// Para o metrônomo.
class StopMetronomeUseCase {
  const StopMetronomeUseCase(this._repository);

  final MetronomeRepository _repository;

  Future<void> call() => _repository.stop();
}