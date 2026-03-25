import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/beat_event.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_state.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_repository.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_settings_repository.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/increment_bpm_on_measure_use_case.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/initialize_metronome_use_case.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/start_metronome_use_case.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/usecases/update_bpm_use_case.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_settings_provider.dart';

final metronomeNotifierProvider =
    NotifierProvider<MetronomeNotifier, MetronomeState>(MetronomeNotifier.new);

class MetronomeNotifier extends Notifier<MetronomeState> {
  late MetronomeRepository _repository;
  late MetronomeSettingsRepository _settingsRepository;
  late InitializeMetronomeUseCase _initializeUseCase;
  late StartMetronomeUseCase _startUseCase;
  late UpdateBpmUseCase _updateBpmUseCase;
  late IncrementBpmOnMeasureUseCase _incrementBpmUseCase;

  @override
  MetronomeState build() {
    _repository = ref.watch(metronomeRepositoryProvider);
    _settingsRepository = ref.watch(metronomeSettingsRepositoryProvider);
    _initializeUseCase = InitializeMetronomeUseCase(_repository);
    _startUseCase = StartMetronomeUseCase(_repository);
    _updateBpmUseCase = UpdateBpmUseCase(_repository);
    _incrementBpmUseCase = IncrementBpmOnMeasureUseCase(_repository);

    // Carrega configurações salvas e aplica ao estado quando disponíveis.
    ref.listen<AsyncValue<MetronomeSettings?>>(
      metronomeInitialSettingsProvider,
      (_, next) => next.whenData(_applySettings),
    );

    // Escuta eventos de batida do engine nativo.
    ref.listen<AsyncValue<BeatEvent>>(beatEventsProvider, (_, next) {
      next.whenData(_onBeatEvent);
    });

    return const MetronomeState();
  }

  // ─── Configurações salvas ─────────────────────────────────────────────────

  void _applySettings(MetronomeSettings? settings) {
    if (settings == null) return;
    state = state.copyWith(
      bpm: settings.bpm,
      numerator: settings.numerator,
      denominator: settings.denominator,
      selectedTick1: settings.tick1Path,
      selectedTick2: settings.tick2Path,
    );
    // Atualiza os sons no engine nativo caso difiram dos defaults.
    if (settings.tick1Path != MetronomeSettings.defaults.tick1Path ||
        settings.tick2Path != MetronomeSettings.defaults.tick2Path) {
      unawaited(
        _repository.updateSounds(
          tick1Path: settings.tick1Path,
          tick2Path: settings.tick2Path,
        ),
      );
    }
  }

  MetronomeSettings _currentSettings() => MetronomeSettings(
        bpm: state.bpm,
        numerator: state.numerator,
        denominator: state.denominator,
        tick1Path: state.selectedTick1,
        tick2Path: state.selectedTick2,
      );

  // ─── Controles ────────────────────────────────────────────────────────────

  Future<void> initialize() async {
    await _initializeUseCase(
      tick1Path: state.selectedTick1,
      tick2Path: state.selectedTick2,
    );
  }

  Future<void> start() async {
    if (state.isRunning) return;
    await _startUseCase(
      intervalMs: state.intervalMs,
      numerator: state.ticksPerMeasure,
      mutePattern: state.mutePattern,
    );
    state = state.copyWith(
      isRunning: true,
      isPaused: false,
      currentBeat: 1,
      currentMeasureCount: 0,
    );
  }

  Future<void> stop() async {
    await _repository.stop();
    state = state.copyWith(
      isRunning: false,
      isPaused: false,
      currentBeat: -1,
      currentMeasureCount: 0,
    );
  }

  Future<void> pause() async {
    if (!state.isRunning) return;
    await _repository.pause();
    state = state.copyWith(isRunning: false, isPaused: true);
  }

  Future<void> resume() async {
    if (!state.isPaused) return;
    await _repository.resume();
    state = state.copyWith(isRunning: true, isPaused: false);
  }

  // ─── Configuração ─────────────────────────────────────────────────────────

  Future<void> setBpm(double bpm) async {
    final applied = await _updateBpmUseCase(
      bpm: bpm,
      isRunning: state.isRunning,
      subdivisionFactor: state.subdivisionFactor,
    );
    state = state.copyWith(bpm: applied);
    unawaited(_settingsRepository.save(_currentSettings()));
  }

  Future<void> setNumerator(int numerator) async {
    state = state.copyWith(numerator: numerator, currentMeasureCount: 0);
    if (state.isRunning) {
      await _repository.stop();
      await _startUseCase(
        intervalMs: state.intervalMs,
        numerator: state.ticksPerMeasure,
        mutePattern: state.mutePattern,
      );
      state = state.copyWith(currentBeat: 1);
    }
    unawaited(_settingsRepository.save(_currentSettings()));
  }

  void setDenominator(int denominator) {
    state = state.copyWith(denominator: denominator);
    unawaited(_settingsRepository.save(_currentSettings()));
  }

  Future<void> setSubdivision(int subdivision) async {
    state = state.copyWith(subdivision: subdivision);
    if (state.isRunning) {
      await _repository.stop();
      await _startUseCase(
        intervalMs: state.intervalMs,
        numerator: state.ticksPerMeasure,
        mutePattern: state.mutePattern,
      );
      state = state.copyWith(currentBeat: 1);
    }
  }

  Future<void> setSounds({
    required String tick1Path,
    required String tick2Path,
  }) async {
    state = state.copyWith(selectedTick1: tick1Path, selectedTick2: tick2Path);
    await _repository.updateSounds(tick1Path: tick1Path, tick2Path: tick2Path);
    unawaited(_settingsRepository.save(_currentSettings()));
  }

  void configureBpmChange({
    required bool enabled,
    int? measuresToChange,
    double? bpmChangeValue,
  }) {
    state = state.copyWith(
      enableBpmChange: enabled,
      measuresToChange: measuresToChange ?? state.measuresToChange,
      bpmChangeValue: bpmChangeValue ?? state.bpmChangeValue,
      currentMeasureCount: 0,
    );
  }

  // ─── Eventos nativos ──────────────────────────────────────────────────────

  void _onBeatEvent(BeatEvent event) {
    switch (event) {
      case BeatTickEvent(:final position):
        // O engine envia posições de 1 a ticksPerMeasure.
        // Convertemos para o beat musical (1 a numerator) para o indicador visual.
        final beat = ((position - 1) ~/ state.subdivisionFactor) + 1;
        state = state.copyWith(currentBeat: beat);
      case BeatMeasureEvent():
        _handleMeasureCompletion();
    }
  }

  Future<void> _handleMeasureCompletion() async {
    final result = await _incrementBpmUseCase(
      enableBpmChange: state.enableBpmChange,
      bpm: state.bpm,
      bpmChangeValue: state.bpmChangeValue,
      currentMeasureCount: state.currentMeasureCount,
      measuresToChange: state.measuresToChange,
    );

    state = state.copyWith(
      bpm: result.newBpm ?? state.bpm,
      currentMeasureCount: result.newMeasureCount,
    );
  }
}
