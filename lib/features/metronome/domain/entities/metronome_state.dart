import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ultimate_metronome_pro/consts/audios/app_audios.dart';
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
    @Default(4) int subdivision,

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

  /// Intervalo em ms correspondente ao BPM atual.
  int get intervalMs => (60000 / bpm).round();

  bool get isStopped => !isRunning && !isPaused;

  String get timeSignature => '$numerator/$denominator';

  MusicalTempo get musicalTempo => MusicalTempo.fromBpm(bpm);

  /// Verdadeiro quando o próximo compasso vai disparar uma mudança de BPM.
  bool get isBpmChangeWarningActive =>
      enableBpmChange &&
      isRunning &&
      currentMeasureCount == measuresToChange - 1;
}