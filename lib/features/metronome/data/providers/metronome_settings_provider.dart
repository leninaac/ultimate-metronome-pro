import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/core/providers/storage_providers.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/datasources/metronome_settings_local_storage_datasource_impl.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/repositories/metronome_settings_repository_impl.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_settings.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/repositories/metronome_settings_repository.dart';

/// DataSource — acessa o LocalStorage diretamente.
final metronomeSettingsDataSourceProvider =
    Provider<MetronomeSettingsLocalStorageDataSourceImpl>(
  (ref) => MetronomeSettingsLocalStorageDataSourceImpl(
    ref.watch(localStorageProvider),
  ),
);

/// Repository — usa o datasource; injetável e sobrescrevível em testes.
final metronomeSettingsRepositoryProvider = Provider<MetronomeSettingsRepository>(
  (ref) => MetronomeSettingsRepositoryImpl(
    ref.watch(metronomeSettingsDataSourceProvider),
  ),
);

/// Carrega as configurações salvas uma única vez na inicialização do app.
/// MetronomeNotifier escuta este provider via ref.listen para aplicá-las ao estado.
final metronomeInitialSettingsProvider = FutureProvider<MetronomeSettings?>(
  (ref) => ref.watch(metronomeSettingsRepositoryProvider).load(),
);
