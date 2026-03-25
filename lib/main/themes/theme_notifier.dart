import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/core/local_storage/local_storage_client.dart';
import 'package:ultimate_metronome_pro/core/local_storage/local_storage_item.dart';
import 'package:ultimate_metronome_pro/core/providers/storage_providers.dart';

final themeNotifierProvider =
    AsyncNotifierProvider<ThemeNotifier, ThemeMode>(ThemeNotifier.new);

class ThemeNotifier extends AsyncNotifier<ThemeMode> {
  static const _key = 'app_theme_mode';

  late LocalStorageClient _storage;

  @override
  Future<ThemeMode> build() async {
    _storage = ref.watch(localStorageProvider);
    return _load();
  }

  Future<ThemeMode> _load() async {
    try {
      final stored = await _storage.readData(_key);
      if (stored == null) return ThemeMode.system;
      return ThemeMode.values.firstWhere(
        (e) => e.name == stored,
        orElse: () => ThemeMode.system,
      );
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = AsyncData(mode);
    await _storage.writeData(LocalStorageItem(key: _key, value: mode.name));
  }
}