// test/design_system/themes/theme_notifier_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/core/providers/storage_providers.dart';
import 'package:ultimate_metronome_pro/design_system/themes/theme_notifier.dart';
import '../../mocks.dart';

ProviderContainer _makeContainer(MockLocalStorageClient storage) {
  return ProviderContainer(
    overrides: [localStorageProvider.overrideWithValue(storage)],
  );
}

void main() {
  setUp(registerFallbacks);

  group('ThemeNotifier — _load', () {
    test('returns ThemeMode.system when storage has no saved value', () async {
      final storage = MockLocalStorageClient();
      stubLocalStorageDefaults(storage);
      final c = _makeContainer(storage);
      addTearDown(c.dispose);

      final mode = await c.read(themeNotifierProvider.future);
      expect(mode, ThemeMode.system);
    });

    test('parses stored "light" → ThemeMode.light', () async {
      final storage = MockLocalStorageClient();
      stubLocalStorageDefaults(storage);
      when(() => storage.readData('app_theme_mode'))
          .thenAnswer((_) async => 'light');
      final c = _makeContainer(storage);
      addTearDown(c.dispose);

      final mode = await c.read(themeNotifierProvider.future);
      expect(mode, ThemeMode.light);
    });

    test('parses stored "dark" → ThemeMode.dark', () async {
      final storage = MockLocalStorageClient();
      stubLocalStorageDefaults(storage);
      when(() => storage.readData('app_theme_mode'))
          .thenAnswer((_) async => 'dark');
      final c = _makeContainer(storage);
      addTearDown(c.dispose);

      final mode = await c.read(themeNotifierProvider.future);
      expect(mode, ThemeMode.dark);
    });

    test('returns ThemeMode.system for an unrecognised stored value', () async {
      final storage = MockLocalStorageClient();
      stubLocalStorageDefaults(storage);
      when(() => storage.readData('app_theme_mode'))
          .thenAnswer((_) async => 'unknown_value');
      final c = _makeContainer(storage);
      addTearDown(c.dispose);

      final mode = await c.read(themeNotifierProvider.future);
      expect(mode, ThemeMode.system);
    });

    test('returns ThemeMode.system when storage throws', () async {
      final storage = MockLocalStorageClient();
      when(() => storage.readData(any()))
          .thenThrow(Exception('Storage unavailable'));
      final c = _makeContainer(storage);
      addTearDown(c.dispose);

      final mode = await c.read(themeNotifierProvider.future);
      expect(mode, ThemeMode.system);
    });
  });

  group('ThemeNotifier — setThemeMode', () {
    test('updates state synchronously', () async {
      final storage = MockLocalStorageClient();
      stubLocalStorageDefaults(storage);
      final c = _makeContainer(storage);
      addTearDown(c.dispose);

      await c.read(themeNotifierProvider.future);
      await c.read(themeNotifierProvider.notifier).setThemeMode(ThemeMode.dark);

      expect(c.read(themeNotifierProvider).value, ThemeMode.dark);
    });

    test('persists the new mode to storage', () async {
      final storage = MockLocalStorageClient();
      stubLocalStorageDefaults(storage);
      final c = _makeContainer(storage);
      addTearDown(c.dispose);

      await c.read(themeNotifierProvider.future);
      await c.read(themeNotifierProvider.notifier).setThemeMode(ThemeMode.light);

      verify(() => storage.writeData(any())).called(greaterThan(0));
    });

    test('cycles through light → dark correctly', () async {
      final storage = MockLocalStorageClient();
      stubLocalStorageDefaults(storage);
      final c = _makeContainer(storage);
      addTearDown(c.dispose);

      await c.read(themeNotifierProvider.future);

      await c.read(themeNotifierProvider.notifier).setThemeMode(ThemeMode.light);
      expect(c.read(themeNotifierProvider).value, ThemeMode.light);

      await c.read(themeNotifierProvider.notifier).setThemeMode(ThemeMode.dark);
      expect(c.read(themeNotifierProvider).value, ThemeMode.dark);

      await c.read(themeNotifierProvider.notifier).setThemeMode(ThemeMode.system);
      expect(c.read(themeNotifierProvider).value, ThemeMode.system);
    });
  });
}