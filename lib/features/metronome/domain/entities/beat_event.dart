/// Eventos emitidos pelo metrônomo nativo via EventChannel.
/// Sealed class permite pattern matching exaustivo no consumidor.
sealed class BeatEvent {
  const BeatEvent();
}

/// Disparado a cada batida individual.
class BeatTickEvent extends BeatEvent {
  final int position;
  final bool isFirstBeat;

  const BeatTickEvent({
    required this.position,
    required this.isFirstBeat,
  });
}

/// Disparado ao completar um compasso (quando position volta para 1).
class BeatMeasureEvent extends BeatEvent {
  const BeatMeasureEvent();
}
