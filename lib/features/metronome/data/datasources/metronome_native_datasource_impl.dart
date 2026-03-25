import 'package:flutter/services.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/beat_event.dart';
import 'metronome_native_datasource.dart';

Future<Uint8List> _loadAssetBytes(String path) async {
  final data = await rootBundle.load(path);
  return data.buffer.asUint8List();
}

class MetronomeNativeDataSourceImpl implements MetronomeNativeDataSource {
  static const _methodChannel = MethodChannel(
    'br.com.lenincanuto.ultimateMetronomePro/metronome',
  );

  static const _eventChannel = EventChannel(
    'br.com.lenincanuto.ultimateMetronomePro/metronome/beats',
  );

  @override
  Stream<BeatEvent> get beatEvents => _eventChannel
      .receiveBroadcastStream()
      .map(_parseEvent)
      .where((event) => event != null)
      .cast<BeatEvent>();

  @override
  Future<void> initialize({
    required String tick1Path,
    required String tick2Path,
  }) async {
    final tick1 = await _loadAssetBytes(tick1Path);
    final tick2 = await _loadAssetBytes(tick2Path);
    await _methodChannel.invokeMethod('initialize', {
      'tick1': tick1,
      'tick2': tick2,
    });
  }

  @override
  Future<void> start({
    required int intervalMs,
    required int numerator,
    required List<bool> mutePattern,
  }) =>
      _methodChannel.invokeMethod('start', {
        'intervalMs': intervalMs,
        'numerator': numerator,
        'mutePattern': mutePattern,
      });

  @override
  Future<void> stop() => _methodChannel.invokeMethod('stop');

  @override
  Future<void> pause() => _methodChannel.invokeMethod('pause');

  @override
  Future<void> resume() => _methodChannel.invokeMethod('resume');

  @override
  Future<void> updateBpm({required int intervalMs}) =>
      _methodChannel.invokeMethod('updateBpm', {'intervalMs': intervalMs});

  @override
  Future<void> updateSounds({
    required String tick1Path,
    required String tick2Path,
  }) async {
    final tick1 = await _loadAssetBytes(tick1Path);
    final tick2 = await _loadAssetBytes(tick2Path);
    await _methodChannel.invokeMethod('updateSounds', {
      'tick1': tick1,
      'tick2': tick2,
    });
  }

  BeatEvent? _parseEvent(dynamic raw) {
    if (raw is! Map) return null;
    final data = Map<String, dynamic>.from(raw);

    return switch (data['type']) {
      'beat' => BeatTickEvent(
          position: data['position'] as int,
          isFirstBeat: data['isFirstBeat'] as bool,
        ),
      'measure' => const BeatMeasureEvent(),
      _ => null,
    };
  }
}