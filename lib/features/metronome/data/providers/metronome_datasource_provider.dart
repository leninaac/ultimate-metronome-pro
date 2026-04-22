import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/datasources/metronome_native_datasource.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/datasources/metronome_native_datasource_impl.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/repositories/metronome_repository_impl.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/beat_event.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_repository.dart';

/// Instância singleton do datasource nativo.
/// Apenas MetronomeRepositoryImpl deve depender deste provider.
final metronomeNativeDatasourceProvider = Provider<MetronomeNativeDataSource>(
  (ref) => MetronomeNativeDataSourceImpl(),
);

/// Repository de metrônomo — abstração que a presentation layer usa.
/// Permite troca de implementação (ex: mock em testes) via ProviderScope.overrides.
final metronomeRepositoryProvider = Provider<MetronomeRepository>(
  (ref) => MetronomeRepositoryImpl(ref.watch(metronomeNativeDatasourceProvider)),
);

/// Stream de eventos de batida exposto como provider.
/// Widgets e notifiers escutam este provider para reagir às batidas.
final beatEventsProvider = StreamProvider<BeatEvent>((ref) {
  return ref.watch(metronomeRepositoryProvider).beatEvents;
});