import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/constants/app_audios.dart';
import 'package:ultimate_metronome_pro/core/enums/musical_tempo_enum.dart';

part 'metronome_state.freezed.dart';

@freezed
class MetronomeState with _$MetronomeState {
  const factory MetronomeState({
    @Default(120.0) double bpm,
    @Default(false) bool isRunning,
    @Default(false) bool isPaused,
    @Default(4) int numerator,
    @Default(4) int denominator,
    @Default(1) int subdivision,

    /// Posição da batida atual (-1 = parado).
    @Default(-1) int currentBeat,

    /// Configuração de incremento automático de BPM por compasso.
    @Default(false) bool enableBpmChange,
    @Default(4) int measuresToChange,
    @Default(5.0) double bpmChangeValue,
    @Default(0) int currentMeasureCount,

    /// Paths dos assets de áudio selecionados.
    @Default(AppAudios.tick1Audio) String selectedTick1,
    @Default(AppAudios.tick2Audio) String selectedTick2,
  }) = _MetronomeState;

  const MetronomeState._();

  /// Número de ticks por beat de acordo com a subdivisão selecionada.
  ///
  /// Mapeamento:
  ///   1        → semínima (factor 1)
  ///   2–3      → colcheias uniformes e com pausa (factor 2)
  ///   4–8      → tercinas e suas variantes com pausa (factor 3)
  ///   9–15     → semicolcheias, variantes com pausa e pontuadas† (factor 4)
  ///
  /// † Subdivisões pontuadas (13–15) têm timing não-uniforme que o engine nativo
  ///   ainda não suporta; factor 4 é usado como aproximação.
  int get subdivisionFactor {
    if (subdivision <= 1) return 1;
    if (subdivision <= 3) return 2;
    if (subdivision <= 8) return 3;
    return 4;
  }

  /// Intervalo em ms entre cada tick considerando BPM e subdivisão.
  ///
  /// Exemplos a 120 BPM:
  ///   semínima   → 500 ms
  ///   colcheia   → 250 ms
  ///   tercina    → 167 ms
  ///   semicolcheia → 125 ms
  int get intervalMs => (60000 / bpm / subdivisionFactor).round();

  /// Total de ticks por compasso (numerator × subdivisionFactor).
  int get ticksPerMeasure => numerator * subdivisionFactor;

  /// Padrão de mute por posição dentro de um beat (true = soa, false = silêncio).
  ///
  /// O padrão se repete a cada beat. A verificação de mute acontece no engine
  /// nativo (scheduling time), nunca no Dart, garantindo zero latência extra.
  ///
  /// Mapeamento das 15 subdivisões:
  ///   1  semínima               → [T]
  ///   2  colcheia par           → [T,T]
  ///   3  colcheia+pausa         → [T,F]
  ///   4  tercina                → [T,T,T]
  ///   5  tercina R+♪+♪          → [F,T,T]
  ///   6  tercina ♪+R+♪          → [T,F,T]
  ///   7  tercina ♪+♪+R          → [T,T,F]
  ///   8  tercina R+♪+R          → [F,T,F]
  ///   9  semicolcheia grupo     → [T,T,T,T]
  ///  10  ♬R♬R colcheia          → [T,F,T,F]
  ///  11  ♬♬+colcheia            → [T,T,T,F]
  ///  12  colcheia+♬♬            → [T,F,T,T]
  ///  13  colcheia pont.+♬       → [T,F,F,T]
  ///  14  ♬+colcheia pont.       → [T,T,F,F]
  ///  15  ♬+colcheia+♬           → [T,T,F,T]
  List<bool> get mutePattern {
    switch (subdivision) {
      case 1:
        return [true];
      case 2:
        return [true, true];
      case 3:
        return [true, false];
      case 4:
        return [true, true, true];
      case 5:
        return [false, true, true];
      case 6:
        return [true, false, true];
      case 7:
        return [true, true, false];
      case 8:
        return [false, true, false];
      case 9:
        return [true, true, true, true];
      case 10:
        return [true, false, true, false];
      case 11:
        return [true, true, true, false];
      case 12:
        return [true, false, true, true];
      case 13:
        return [true, false, false, true];
      case 14:
        return [true, true, false, false];
      case 15:
        return [true, true, false, true];
      default:
        return [true];
    }
  }

  bool get isStopped => !isRunning && !isPaused;

  String get timeSignature => '$numerator/$denominator';

  MusicalTempo get musicalTempo => MusicalTempo.fromBpm(bpm);

  /// Verdadeiro quando o próximo compasso vai disparar uma mudança de BPM.
  bool get isBpmChangeWarningActive =>
      enableBpmChange &&
      isRunning &&
      currentMeasureCount == measuresToChange - 1;
}
