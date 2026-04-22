// test/features/metronome/data/datasources/metronome_settings_datasource_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/constants/app_audios.dart';
import 'package:ultimate_metronome_pro/core/local_storage/local_storage_item.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/datasources/metronome_settings_local_storage_datasource_impl.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';
import '../../../../mocks.dart';

void main() {
  late MockLocalStorageClient storage;
  late MetronomeSettingsLocalStorageDataSourceImpl datasource;

  setUp(() {
    registerFallbacks();
    storage = MockLocalStorageClient();
    stubLocalStorageDefaults(storage);
    datasource = MetronomeSettingsLocalStorageDataSourceImpl(storage);
  });

  group('MetronomeSettingsLocalStorageDataSourceImpl.load', () {
    test('returns null when no data stored (first launch)', () async {
      when(() => storage.readData('metronome_bpm')).thenAnswer((_) async => null);
      final result = await datasource.load();
      expect(result, isNull);
    });

    test('returns MetronomeSettings with stored values', () async {
      when(() => storage.readData('metronome_bpm')).thenAnswer((_) async => '140.0');
      when(() => storage.readData('metronome_numerator')).thenAnswer((_) async => '3');
      when(() => storage.readData('metronome_denominator')).thenAnswer((_) async => '8');
      when(() => storage.readData('metronome_tick1')).thenAnswer((_) async => AppAudios.tick1Audio);
      when(() => storage.readData('metronome_tick2')).thenAnswer((_) async => AppAudios.tick2Audio);

      final result = await datasource.load();
      expect(result, isNotNull);
      expect(result!.bpm, 140.0);
      expect(result.numerator, 3);
      expect(result.denominator, 8);
    });

    test('uses defaults for corrupted numeric values', () async {
      when(() => storage.readData('metronome_bpm')).thenAnswer((_) async => '120.0');
      when(() => storage.readData('metronome_numerator')).thenAnswer((_) async => 'CORRUPT');
      when(() => storage.readData('metronome_denominator')).thenAnswer((_) async => 'CORRUPT');
      when(() => storage.readData('metronome_tick1')).thenAnswer((_) async => null);
      when(() => storage.readData('metronome_tick2')).thenAnswer((_) async => null);

      final result = await datasource.load();
      expect(result!.numerator, MetronomeSettings.defaults.numerator);
      expect(result.denominator, MetronomeSettings.defaults.denominator);
      expect(result.tick1Path, AppAudios.tick1Audio);
    });
  });

  group('MetronomeSettingsLocalStorageDataSourceImpl.save', () {
    test('writes all 5 keys to storage', () async {
      const settings = MetronomeSettings(
        bpm: 160.0,
        numerator: 5,
        denominator: 4,
        tick1Path: AppAudios.tick1Audio,
        tick2Path: AppAudios.tick2Audio,
      );
      await datasource.save(settings);
      verify(() => storage.writeData(any())).called(5);
    });

    test('writes bpm as string', () async {
      const settings = MetronomeSettings(
        bpm: 80.0,
        numerator: 4,
        denominator: 4,
        tick1Path: AppAudios.tick1Audio,
        tick2Path: AppAudios.tick2Audio,
      );
      await datasource.save(settings);
      verify(() => storage.writeData(
        any(
          that: predicate<LocalStorageItem>(
            (item) => item.key == 'metronome_bpm' && item.value == '80.0',
          ),
        ),
      )).called(1);
    });
  });
}
