import 'package:ultimate_metronome_pro/features/metronome/data/datasources/metronome_native_datasource.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/beat_event.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_repository.dart';

/// Implementação do MetronomeRepository.
/// Único ponto do app que conhece o MetronomeNativeDataSource.
class MetronomeRepositoryImpl implements MetronomeRepository {
  const MetronomeRepositoryImpl(this._datasource);

  final MetronomeNativeDataSource _datasource;

  @override
  Future<void> initialize({
    required String tick1Path,
    required String tick2Path,
  }) =>
      _datasource.initialize(tick1Path: tick1Path, tick2Path: tick2Path);

  @override
  Future<void> start({
    required int intervalMs,
    required int numerator,
    required List<bool> mutePattern,
  }) =>
      _datasource.start(
        intervalMs: intervalMs,
        numerator: numerator,
        mutePattern: mutePattern,
      );

  @override
  Future<void> stop() => _datasource.stop();

  @override
  Future<void> pause() => _datasource.pause();

  @override
  Future<void> resume() => _datasource.resume();

  @override
  Future<void> updateBpm({required int intervalMs}) =>
      _datasource.updateBpm(intervalMs: intervalMs);

  @override
  Future<void> updateSounds({
    required String tick1Path,
    required String tick2Path,
  }) =>
      _datasource.updateSounds(tick1Path: tick1Path, tick2Path: tick2Path);

  @override
  Stream<BeatEvent> get beatEvents => _datasource.beatEvents;
}
