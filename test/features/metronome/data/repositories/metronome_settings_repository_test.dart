// test/features/metronome/data/repositories/metronome_settings_repository_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/repositories/metronome_settings_repository_impl.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';
import '../../../../mocks.dart';

void main() {
  late MockMetronomeSettingsDataSource datasource;
  late MetronomeSettingsRepositoryImpl repo;

  setUp(() {
    registerFallbacks();
    datasource = MockMetronomeSettingsDataSource();
    when(() => datasource.load()).thenAnswer((_) async => null);
    when(() => datasource.save(any())).thenAnswer((_) async {});
    repo = MetronomeSettingsRepositoryImpl(datasource);
  });

  group('MetronomeSettingsRepositoryImpl', () {
    test('load() delegates to datasource', () async {
      when(() => datasource.load()).thenAnswer(
        (_) async => MetronomeSettings.defaults,
      );
      final result = await repo.load();
      verify(() => datasource.load()).called(1);
      expect(result?.bpm, 120.0);
    });

    test('load() returns null when datasource returns null', () async {
      final result = await repo.load();
      expect(result, isNull);
    });

    test('save() delegates to datasource', () async {
      await repo.save(MetronomeSettings.defaults);
      verify(() => datasource.save(any())).called(1);
    });
  });
}
