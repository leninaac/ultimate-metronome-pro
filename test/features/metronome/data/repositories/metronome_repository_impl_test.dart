// test/features/metronome/data/repositories/metronome_repository_impl_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/datasources/metronome_native_datasource.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/repositories/metronome_repository_impl.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/beat_event.dart';

class MockMetronomeNativeDataSource extends Mock
    implements MetronomeNativeDataSource {}

void main() {
  late MockMetronomeNativeDataSource datasource;
  late MetronomeRepositoryImpl repository;

  setUp(() {
    datasource = MockMetronomeNativeDataSource();
    repository = MetronomeRepositoryImpl(datasource);
    when(() => datasource.initialize(
          tick1Path: any(named: 'tick1Path'),
          tick2Path: any(named: 'tick2Path'),
        )).thenAnswer((_) async {});
    when(() => datasource.start(
          intervalMs: any(named: 'intervalMs'),
          numerator: any(named: 'numerator'),
          mutePattern: any(named: 'mutePattern'),
        )).thenAnswer((_) async {});
    when(() => datasource.stop()).thenAnswer((_) async {});
    when(() => datasource.pause()).thenAnswer((_) async {});
    when(() => datasource.resume()).thenAnswer((_) async {});
    when(() => datasource.updateBpm(intervalMs: any(named: 'intervalMs')))
        .thenAnswer((_) async {});
    when(() => datasource.updateSounds(
          tick1Path: any(named: 'tick1Path'),
          tick2Path: any(named: 'tick2Path'),
        )).thenAnswer((_) async {});
    when(() => datasource.beatEvents).thenAnswer((_) => const Stream.empty());
  });

  group('MetronomeRepositoryImpl — delegation', () {
    test('initialize delegates tick paths to datasource', () async {
      await repository.initialize(
        tick1Path: 'assets/tick1.wav',
        tick2Path: 'assets/tick2.wav',
      );
      verify(() => datasource.initialize(
            tick1Path: 'assets/tick1.wav',
            tick2Path: 'assets/tick2.wav',
          )).called(1);
    });

    test('start delegates intervalMs, numerator and mutePattern to datasource', () async {
      await repository.start(
        intervalMs: 500,
        numerator: 4,
        mutePattern: [true, false],
      );
      verify(() => datasource.start(
            intervalMs: 500,
            numerator: 4,
            mutePattern: [true, false],
          )).called(1);
    });

    test('stop delegates to datasource', () async {
      await repository.stop();
      verify(() => datasource.stop()).called(1);
    });

    test('pause delegates to datasource', () async {
      await repository.pause();
      verify(() => datasource.pause()).called(1);
    });

    test('resume delegates to datasource', () async {
      await repository.resume();
      verify(() => datasource.resume()).called(1);
    });

    test('updateBpm delegates intervalMs to datasource', () async {
      await repository.updateBpm(intervalMs: 250);
      verify(() => datasource.updateBpm(intervalMs: 250)).called(1);
    });

    test('updateSounds delegates tick paths to datasource', () async {
      await repository.updateSounds(
        tick1Path: 'a.wav',
        tick2Path: 'b.wav',
      );
      verify(() => datasource.updateSounds(
            tick1Path: 'a.wav',
            tick2Path: 'b.wav',
          )).called(1);
    });

    test('beatEvents exposes the datasource stream', () {
      final stream = Stream<BeatEvent>.fromIterable([
        const BeatMeasureEvent(),
        const BeatTickEvent(position: 1, isFirstBeat: true),
      ]);
      when(() => datasource.beatEvents).thenAnswer((_) => stream);
      expect(repository.beatEvents, same(stream));
    });
  });
}
