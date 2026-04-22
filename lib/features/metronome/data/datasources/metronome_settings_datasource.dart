import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';

abstract interface class MetronomeSettingsDataSource {
  Future<MetronomeSettings?> load();
  Future<void> save(MetronomeSettings settings);
}
