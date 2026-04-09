// test/features/metronome/domain/entities/metronome_settings_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/constants/app_audios.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';

void main() {
  group('MetronomeSettings.defaults', () {
    test('default BPM is 120', () {
      expect(MetronomeSettings.defaults.bpm, 120.0);
    });

    test('default numerator is 4', () {
      expect(MetronomeSettings.defaults.numerator, 4);
    });

    test('default denominator is 4', () {
      expect(MetronomeSettings.defaults.denominator, 4);
    });

    test('default tick1 is tick1Audio asset', () {
      expect(MetronomeSettings.defaults.tick1Path, AppAudios.tick1Audio);
    });

    test('default tick2 is tick2Audio asset', () {
      expect(MetronomeSettings.defaults.tick2Path, AppAudios.tick2Audio);
    });
  });

  group('MetronomeSettings construction', () {
    test('stores all values correctly', () {
      const s = MetronomeSettings(
        bpm: 140.0,
        numerator: 3,
        denominator: 8,
        tick1Path: 'a/b.mp3',
        tick2Path: 'c/d.mp3',
      );
      expect(s.bpm, 140.0);
      expect(s.numerator, 3);
      expect(s.denominator, 8);
      expect(s.tick1Path, 'a/b.mp3');
      expect(s.tick2Path, 'c/d.mp3');
    });
  });
}
