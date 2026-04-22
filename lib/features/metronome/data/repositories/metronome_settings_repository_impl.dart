import 'package:ultimate_metronome_pro/features/metronome/data/datasources/metronome_settings_datasource.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_settings_repository.dart';

class MetronomeSettingsRepositoryImpl implements MetronomeSettingsRepository {
  const MetronomeSettingsRepositoryImpl(this._dataSource);

  final MetronomeSettingsDataSource _dataSource;

  @override
  Future<MetronomeSettings?> load() => _dataSource.load();

  @override
  Future<void> save(MetronomeSettings settings) => _dataSource.save(settings);
}