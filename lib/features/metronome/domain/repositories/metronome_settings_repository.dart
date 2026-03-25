import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';

abstract interface class MetronomeSettingsRepository {
  /// Carrega as configurações salvas. Retorna null se nunca foram salvas.
  Future<MetronomeSettings?> load();

  /// Persiste as configurações atuais.
  Future<void> save(MetronomeSettings settings);
}
