import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_repository.dart';

/// Retoma o metrônomo após pausa.
class ResumeMetronomeUseCase {
  const ResumeMetronomeUseCase(this._repository);

  final MetronomeRepository _repository;

  Future<void> call() => _repository.resume();
}