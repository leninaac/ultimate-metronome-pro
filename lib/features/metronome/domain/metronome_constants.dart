class MetronomeConstants {
  MetronomeConstants._();

  // BPM
  static const double minBpmSlider = 1.0;
  static const double maxBpmSlider = 300.0;
  static const int minBpmPicker = 20;
  static const int maxBpmPicker = 300;

  // Auto BPM
  static const double minMeasuresToChange = 1.0;
  static const double maxMeasuresToChange = 32.0;
  static const double minBpmChangeValue = -20.0;
  static const double maxBpmChangeValue = 20.0;
}