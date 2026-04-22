// test/features/metronome/domain/entities/metronome_state_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_state.dart';

void main() {
  group('MetronomeState.intervalMs', () {
    test('120 BPM semínima → 500ms', () {
      const state = MetronomeState(bpm: 120, subdivision: 1);
      expect(state.intervalMs, 500);
    });

    test('120 BPM colcheia → 250ms', () {
      const state = MetronomeState(bpm: 120, subdivision: 2);
      expect(state.intervalMs, 250);
    });

    test('120 BPM tercina → 167ms', () {
      const state = MetronomeState(bpm: 120, subdivision: 4);
      expect(state.intervalMs, 167);
    });

    test('120 BPM semicolcheia → 125ms', () {
      const state = MetronomeState(bpm: 120, subdivision: 9);
      expect(state.intervalMs, 125);
    });
  });

  group('MetronomeState.subdivisionFactor', () {
    test('subdivision 1 → factor 1', () {
      expect(const MetronomeState(subdivision: 1).subdivisionFactor, 1);
    });

    test('subdivision 2 → factor 2', () {
      expect(const MetronomeState(subdivision: 2).subdivisionFactor, 2);
    });

    test('subdivision 3 → factor 2', () {
      expect(const MetronomeState(subdivision: 3).subdivisionFactor, 2);
    });

    test('subdivision 4 → factor 3', () {
      expect(const MetronomeState(subdivision: 4).subdivisionFactor, 3);
    });

    test('subdivision 8 → factor 3', () {
      expect(const MetronomeState(subdivision: 8).subdivisionFactor, 3);
    });

    test('subdivision 9 → factor 4', () {
      expect(const MetronomeState(subdivision: 9).subdivisionFactor, 4);
    });

    test('subdivision 15 → factor 4', () {
      expect(const MetronomeState(subdivision: 15).subdivisionFactor, 4);
    });
  });

  group('MetronomeState.ticksPerMeasure', () {
    test('4/4 sem subdivisão → 4 ticks', () {
      const state = MetronomeState(numerator: 4, subdivision: 1);
      expect(state.ticksPerMeasure, 4);
    });

    test('3/4 com colcheia → 6 ticks', () {
      const state = MetronomeState(numerator: 3, subdivision: 2);
      expect(state.ticksPerMeasure, 6);
    });
  });

  group('MetronomeState.mutePattern', () {
    test('subdivision 1 → [true]', () {
      expect(const MetronomeState(subdivision: 1).mutePattern, [true]);
    });

    test('subdivision 2 → [true, true]', () {
      expect(const MetronomeState(subdivision: 2).mutePattern, [true, true]);
    });

    test('subdivision 3 → [true, false]', () {
      expect(const MetronomeState(subdivision: 3).mutePattern, [true, false]);
    });

    test('subdivision 4 → [true, true, true]', () {
      expect(const MetronomeState(subdivision: 4).mutePattern, [true, true, true]);
    });

    test('subdivision 9 → [true, true, true, true]', () {
      expect(
        const MetronomeState(subdivision: 9).mutePattern,
        [true, true, true, true],
      );
    });
  });

  group('MetronomeState status flags', () {
    test('default state is stopped', () {
      const state = MetronomeState();
      expect(state.isStopped, isTrue);
      expect(state.isRunning, isFalse);
      expect(state.isPaused, isFalse);
    });

    test('running state is not stopped', () {
      const state = MetronomeState(isRunning: true);
      expect(state.isStopped, isFalse);
    });
  });

  group('MetronomeState.isBpmChangeWarningActive', () {
    test('returns true when enabled, running, and one measure before change', () {
      const state = MetronomeState(
        enableBpmChange: true,
        isRunning: true,
        measuresToChange: 4,
        currentMeasureCount: 3,
      );
      expect(state.isBpmChangeWarningActive, isTrue);
    });

    test('returns false when not running', () {
      const state = MetronomeState(
        enableBpmChange: true,
        isRunning: false,
        measuresToChange: 4,
        currentMeasureCount: 3,
      );
      expect(state.isBpmChangeWarningActive, isFalse);
    });

    test('returns false when not enabled', () {
      const state = MetronomeState(
        enableBpmChange: false,
        isRunning: true,
        measuresToChange: 4,
        currentMeasureCount: 3,
      );
      expect(state.isBpmChangeWarningActive, isFalse);
    });
  });

  group('MetronomeState.timeSignature', () {
    test('4/4', () {
      const state = MetronomeState(numerator: 4, denominator: 4);
      expect(state.timeSignature, '4/4');
    });

    test('3/8', () {
      const state = MetronomeState(numerator: 3, denominator: 8);
      expect(state.timeSignature, '3/8');
    });
  });

  group('MetronomeState.mutePattern — tertinas (5–8)', () {
    test('subdivision 5 → [false, true, true]', () {
      expect(const MetronomeState(subdivision: 5).mutePattern, [false, true, true]);
    });

    test('subdivision 6 → [true, false, true]', () {
      expect(const MetronomeState(subdivision: 6).mutePattern, [true, false, true]);
    });

    test('subdivision 7 → [true, true, false]', () {
      expect(const MetronomeState(subdivision: 7).mutePattern, [true, true, false]);
    });

    test('subdivision 8 → [false, true, false]', () {
      expect(const MetronomeState(subdivision: 8).mutePattern, [false, true, false]);
    });
  });

  group('MetronomeState.mutePattern — semicolcheias (10–15)', () {
    test('subdivision 10 → [true, false, true, false]', () {
      expect(
        const MetronomeState(subdivision: 10).mutePattern,
        [true, false, true, false],
      );
    });

    test('subdivision 11 → [true, true, true, false]', () {
      expect(
        const MetronomeState(subdivision: 11).mutePattern,
        [true, true, true, false],
      );
    });

    test('subdivision 12 → [true, false, true, true]', () {
      expect(
        const MetronomeState(subdivision: 12).mutePattern,
        [true, false, true, true],
      );
    });

    test('subdivision 13 → [true, false, false, true]', () {
      expect(
        const MetronomeState(subdivision: 13).mutePattern,
        [true, false, false, true],
      );
    });

    test('subdivision 14 → [true, true, false, false]', () {
      expect(
        const MetronomeState(subdivision: 14).mutePattern,
        [true, true, false, false],
      );
    });

    test('subdivision 15 → [true, true, false, true]', () {
      expect(
        const MetronomeState(subdivision: 15).mutePattern,
        [true, true, false, true],
      );
    });

    test('out-of-range subdivision → default [true]', () {
      expect(const MetronomeState(subdivision: 99).mutePattern, [true]);
    });
  });

  group('MetronomeState.musicalTempo', () {
    test('BPM 20 → grave', () {
      expect(
        const MetronomeState(bpm: 20).musicalTempo.label,
        'Grave',
      );
    });

    test('BPM 60 → adagio', () {
      expect(
        const MetronomeState(bpm: 60).musicalTempo.label,
        'Adagio',
      );
    });

    test('BPM 80 → andantino', () {
      expect(
        const MetronomeState(bpm: 80).musicalTempo.label,
        'Andantino',
      );
    });

    test('BPM 120 → allegro', () {
      expect(
        const MetronomeState(bpm: 120).musicalTempo.label,
        'Allegro',
      );
    });

    test('BPM 200 → prestissimo', () {
      expect(
        const MetronomeState(bpm: 200).musicalTempo.label,
        'Prestissimo',
      );
    });
  });
}
