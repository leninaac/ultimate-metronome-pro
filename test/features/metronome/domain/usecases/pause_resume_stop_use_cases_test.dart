// test/features/metronome/domain/usecases/pause_resume_stop_use_cases_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/pause_metronome_use_case.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/resume_metronome_use_case.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/stop_metronome_use_case.dart';
import '../../../../mocks.dart';

void main() {
  late MockMetronomeRepository repo;

  setUp(() {
    repo = MockMetronomeRepository();
    stubRepositoryDefaults(repo);
  });

  test('PauseMetronomeUseCase calls repository.pause()', () async {
    await PauseMetronomeUseCase(repo)();
    verify(() => repo.pause()).called(1);
  });

  test('ResumeMetronomeUseCase calls repository.resume()', () async {
    await ResumeMetronomeUseCase(repo)();
    verify(() => repo.resume()).called(1);
  });

  test('StopMetronomeUseCase calls repository.stop()', () async {
    await StopMetronomeUseCase(repo)();
    verify(() => repo.stop()).called(1);
  });
}
