import 'package:ultimate_metronome_pro/features/metronome/domain/constants/app_audios.dart';

/// Configurações persistíveis do metrônomo.
/// Separada de MetronomeState (que contém estado de runtime como isRunning, currentBeat).
class MetronomeSettings {
  const MetronomeSettings({
    required this.bpm,
    required this.numerator,
    required this.denominator,
    required this.tick1Path,
    required this.tick2Path,
  });

  final double bpm;
  final int numerator;
  final int denominator;
  final String tick1Path;
  final String tick2Path;

  static const defaults = MetronomeSettings(
    bpm: 120.0,
    numerator: 4,
    denominator: 4,
    tick1Path: AppAudios.tick1Audio,
    tick2Path: AppAudios.tick2Audio,
  );
}
