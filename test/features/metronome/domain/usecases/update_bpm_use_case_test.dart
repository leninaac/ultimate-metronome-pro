// test/features/metronome/domain/usecases/update_bpm_use_case_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/update_bpm_use_case.dart';
import '../../../../mocks.dart';

void main() {
  late MockMetronomeRepository repo;
  late UpdateBpmUseCase useCase;

  setUp(() {
    repo = MockMetronomeRepository();
    stubRepositoryDefaults(repo);
    useCase = UpdateBpmUseCase(repo);
  });

  group('UpdateBpmUseCase', () {
    test('clamps bpm below 20 to 20', () async {
      final result = await useCase(bpm: 5, isRunning: false, subdivisionFactor: 1);
      expect(result, 20.0);
    });

    test('clamps bpm above 300 to 300', () async {
      final result = await useCase(bpm: 500, isRunning: false, subdivisionFactor: 1);
      expect(result, 300.0);
    });

    test('returns exact bpm within range', () async {
      final result = await useCase(bpm: 140, isRunning: false, subdivisionFactor: 1);
      expect(result, 140.0);
    });

    test('calls updateBpm on repository when running', () async {
      await useCase(bpm: 120, isRunning: true, subdivisionFactor: 1);
      verify(() => repo.updateBpm(intervalMs: 500)).called(1);
    });

    test('does NOT call updateBpm on repository when stopped', () async {
      await useCase(bpm: 120, isRunning: false, subdivisionFactor: 1);
      verifyNever(() => repo.updateBpm(intervalMs: any(named: 'intervalMs')));
    });

    test('passes intervalMs accounting for subdivisionFactor', () async {
      // 120 BPM, factor 2 (colcheia) → 60000/120/2 = 250ms
      await useCase(bpm: 120, isRunning: true, subdivisionFactor: 2);
      verify(() => repo.updateBpm(intervalMs: 250)).called(1);
    });
  });
}
