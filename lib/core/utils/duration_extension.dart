extension DurationFormat on Duration {
  /// HH:MM:SS — usado em displays de countdown e timer compacto.
  String toCounterString() =>
      '${inHours.toString().padLeft(2, '0')}:'
      '${(inMinutes % 60).toString().padLeft(2, '0')}:'
      '${(inSeconds % 60).toString().padLeft(2, '0')}';

  /// MM:SS,cs — usado no display do cronômetro (centésimos de segundo).
  String toStopwatchString() =>
      '${(inMinutes % 60).toString().padLeft(2, '0')}:'
      '${(inSeconds % 60).toString().padLeft(2, '0')},'
      '${(inMilliseconds % 1000 ~/ 10).toString().padLeft(2, '0')}';
}
