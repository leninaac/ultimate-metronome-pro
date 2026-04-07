// test/mocks.dart
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/core/local_storage/local_storage_client.dart';
import 'package:ultimate_metronome_pro/core/local_storage/local_storage_item.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/datasources/metronome_settings_datasource.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_repository.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_settings_repository.dart';

class MockMetronomeRepository extends Mock implements MetronomeRepository {}

class MockMetronomeSettingsRepository extends Mock
    implements MetronomeSettingsRepository {}

class MockMetronomeSettingsDataSource extends Mock
    implements MetronomeSettingsDataSource {}

class MockLocalStorageClient extends Mock implements LocalStorageClient {}

/// Stub helper: makes repository calls succeed silently.
void stubRepositoryDefaults(MockMetronomeRepository repo) {
  when(() => repo.initialize(tick1Path: any(named: 'tick1Path'), tick2Path: any(named: 'tick2Path')))
      .thenAnswer((_) async {});
  when(() => repo.start(
        intervalMs: any(named: 'intervalMs'),
        numerator: any(named: 'numerator'),
        mutePattern: any(named: 'mutePattern'),
      )).thenAnswer((_) async {});
  when(() => repo.stop()).thenAnswer((_) async {});
  when(() => repo.pause()).thenAnswer((_) async {});
  when(() => repo.resume()).thenAnswer((_) async {});
  when(() => repo.updateBpm(intervalMs: any(named: 'intervalMs')))
      .thenAnswer((_) async {});
  when(() => repo.updateSounds(
        tick1Path: any(named: 'tick1Path'),
        tick2Path: any(named: 'tick2Path'),
      )).thenAnswer((_) async {});
  when(() => repo.beatEvents).thenAnswer((_) => const Stream.empty());
}

void stubSettingsRepositoryDefaults(MockMetronomeSettingsRepository repo) {
  when(() => repo.load()).thenAnswer((_) async => null);
  when(() => repo.save(any())).thenAnswer((_) async {});
}

void stubLocalStorageDefaults(MockLocalStorageClient storage) {
  when(() => storage.readData(any())).thenAnswer((_) async => null);
  when(() => storage.writeData(any())).thenAnswer((_) async {});
}

void registerFallbacks() {
  registerFallbackValue(
    const MetronomeSettings(
      bpm: 120,
      numerator: 4,
      denominator: 4,
      tick1Path: 'a',
      tick2Path: 'b',
    ),
  );
  registerFallbackValue(
    LocalStorageItem(key: 'k', value: 'v'),
  );
}
