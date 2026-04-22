// test/features/metronome/domain/usecases/increment_bpm_on_measure_use_case_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/increment_bpm_on_measure_use_case.dart';
import '../../../../mocks.dart';

void main() {
  late MockMetronomeRepository repo;
  late IncrementBpmOnMeasureUseCase useCase;

  setUp(() {
    repo = MockMetronomeRepository();
    stubRepositoryDefaults(repo);
    useCase = IncrementBpmOnMeasureUseCase(repo);
  });

  group('IncrementBpmOnMeasureUseCase — disabled', () {
    test('returns null newBpm and same count when disabled', () async {
      final result = await useCase(
        enableBpmChange: false,
        bpm: 120,
        bpmChangeValue: 5,
        currentMeasureCount: 3,
        measuresToChange: 4,
      );
      expect(result.newBpm, isNull);
      expect(result.newMeasureCount, 3);
      verifyNever(() => repo.updateBpm(intervalMs: any(named: 'intervalMs')));
    });
  });

  group('IncrementBpmOnMeasureUseCase — counter advance', () {
    test('advances counter without incrementing BPM when threshold not reached', () async {
      final result = await useCase(
        enableBpmChange: true,
        bpm: 120,
        bpmChangeValue: 5,
        currentMeasureCount: 1,
        measuresToChange: 4,
      );
      expect(result.newBpm, isNull);
      expect(result.newMeasureCount, 2);
      verifyNever(() => repo.updateBpm(intervalMs: any(named: 'intervalMs')));
    });
  });

  group('IncrementBpmOnMeasureUseCase — BPM increment', () {
    test('increments BPM and resets counter when threshold reached', () async {
      final result = await useCase(
        enableBpmChange: true,
        bpm: 120,
        bpmChangeValue: 5,
        currentMeasureCount: 3,
        measuresToChange: 4,
      );
      expect(result.newBpm, 125.0);
      expect(result.newMeasureCount, 0);
      verify(() => repo.updateBpm(intervalMs: any(named: 'intervalMs'))).called(1);
    });

    test('clamps new BPM to maximum 300', () async {
      final result = await useCase(
        enableBpmChange: true,
        bpm: 298,
        bpmChangeValue: 10,
        currentMeasureCount: 3,
        measuresToChange: 4,
      );
      expect(result.newBpm, 300.0);
    });

    test('clamps new BPM to minimum 20', () async {
      final result = await useCase(
        enableBpmChange: true,
        bpm: 25,
        bpmChangeValue: -10,
        currentMeasureCount: 3,
        measuresToChange: 4,
      );
      expect(result.newBpm, 20.0);
    });
  });
}
