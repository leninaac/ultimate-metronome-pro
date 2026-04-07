// test/features/metronome/domain/usecases/start_metronome_use_case_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/start_metronome_use_case.dart';
import '../../../../mocks.dart';

void main() {
  late MockMetronomeRepository repo;
  late StartMetronomeUseCase useCase;

  setUp(() {
    repo = MockMetronomeRepository();
    stubRepositoryDefaults(repo);
    useCase = StartMetronomeUseCase(repo);
  });

  group('StartMetronomeUseCase', () {
    test('delegates to repository with correct parameters', () async {
      await useCase(
        intervalMs: 500,
        numerator: 4,
        mutePattern: [true],
      );
      verify(() => repo.start(
            intervalMs: 500,
            numerator: 4,
            mutePattern: [true],
          )).called(1);
    });
  });
}
