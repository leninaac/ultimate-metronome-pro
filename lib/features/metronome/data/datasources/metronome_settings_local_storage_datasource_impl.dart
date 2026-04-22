import 'package:ultimate_metronome_pro/features/metronome/domain/constants/app_audios.dart';
import 'package:ultimate_metronome_pro/core/local_storage/local_storage_client.dart';
import 'package:ultimate_metronome_pro/core/local_storage/local_storage_item.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/datasources/metronome_settings_datasource.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';

class MetronomeSettingsLocalStorageDataSourceImpl
    implements MetronomeSettingsDataSource {
  const MetronomeSettingsLocalStorageDataSourceImpl(this._storage);

  final LocalStorageClient _storage;

  static const _keyBpm = 'metronome_bpm';
  static const _keyNumerator = 'metronome_numerator';
  static const _keyDenominator = 'metronome_denominator';
  static const _keyTick1 = 'metronome_tick1';
  static const _keyTick2 = 'metronome_tick2';

  @override
  Future<MetronomeSettings?> load() async {
    final bpmStr = await _storage.readData(_keyBpm);
    // Se nunca foi salvo, retorna null para usar os defaults do MetronomeState.
    if (bpmStr == null) return null;

    return MetronomeSettings(
      bpm: double.tryParse(bpmStr) ?? MetronomeSettings.defaults.bpm,
      numerator: int.tryParse(
            await _storage.readData(_keyNumerator) ?? '',
          ) ??
          MetronomeSettings.defaults.numerator,
      denominator: int.tryParse(
            await _storage.readData(_keyDenominator) ?? '',
          ) ??
          MetronomeSettings.defaults.denominator,
      tick1Path: await _storage.readData(_keyTick1) ?? AppAudios.tick1Audio,
      tick2Path: await _storage.readData(_keyTick2) ?? AppAudios.tick2Audio,
    );
  }

  @override
  Future<void> save(MetronomeSettings settings) async {
    await Future.wait([
      _storage.writeData(LocalStorageItem(key: _keyBpm, value: settings.bpm.toString())),
      _storage.writeData(LocalStorageItem(key: _keyNumerator, value: settings.numerator.toString())),
      _storage.writeData(LocalStorageItem(key: _keyDenominator, value: settings.denominator.toString())),
      _storage.writeData(LocalStorageItem(key: _keyTick1, value: settings.tick1Path)),
      _storage.writeData(LocalStorageItem(key: _keyTick2, value: settings.tick2Path)),
    ]);
  }
}
