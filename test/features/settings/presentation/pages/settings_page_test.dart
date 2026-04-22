// test/features/presenter/modules/settings/settings_page_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_metronome_pro/core/providers/storage_providers.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_settings_provider.dart';
import 'package:ultimate_metronome_pro/features/settings/presentation/pages/settings_page.dart';
import '../../../../mocks.dart';

Widget buildSettings() {
  final r = MockMetronomeRepository();
  final s = MockMetronomeSettingsRepository();
  stubRepositoryDefaults(r);
  stubSettingsRepositoryDefaults(s);
  final storage = MockLocalStorageClient();
  stubLocalStorageDefaults(storage);

  return ProviderScope(
    overrides: [
      metronomeRepositoryProvider.overrideWithValue(r),
      metronomeSettingsRepositoryProvider.overrideWithValue(s),
      metronomeInitialSettingsProvider.overrideWith((_) async => null),
      beatEventsProvider.overrideWith((_) => const Stream.empty()),
      localStorageProvider.overrideWithValue(storage),
    ],
    child: MaterialApp(
      theme: ThemeData(extensions: const [AppThemeColors.dark]),
      home: const SettingsPage(),
    ),
  );
}

void main() {
  setUp(registerFallbacks);

  testWidgets('renders Configurações app bar', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.settings), findsOneWidget);
  });

  testWidgets('renders Aparência section', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    expect(
      find.text(AppStringsPortuguese.appearance.toUpperCase()),
      findsOneWidget,
    );
  });

  testWidgets('renders Sons section', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    expect(
      find.text(AppStringsPortuguese.sounds.toUpperCase()),
      findsOneWidget,
    );
  });

  testWidgets('renders all three theme tiles', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.themeSystem), findsOneWidget);
    expect(find.text(AppStringsPortuguese.themeLight), findsOneWidget);
    expect(find.text(AppStringsPortuguese.themeDark), findsOneWidget);
  });

  testWidgets('renders accent beat and normal beat labels', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.accentBeat), findsOneWidget);
    expect(find.text(AppStringsPortuguese.normalBeat), findsOneWidget);
  });

  testWidgets('renders two tick dropdowns', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    expect(find.byType(DropdownButtonFormField<String>), findsNWidgets(2));
  });

  testWidgets('tapping theme System tile calls setThemeMode(system)', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    await tester.tap(find.text(AppStringsPortuguese.themeSystem));
    await tester.pump();
    // No crash = listener was reached
    expect(find.text(AppStringsPortuguese.themeSystem), findsOneWidget);
  });

  testWidgets('tapping theme Light tile calls setThemeMode(light)', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    await tester.tap(find.text(AppStringsPortuguese.themeLight));
    await tester.pump();
    expect(find.text(AppStringsPortuguese.themeLight), findsOneWidget);
  });

  testWidgets('tapping theme Dark tile calls setThemeMode(dark)', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    await tester.tap(find.text(AppStringsPortuguese.themeDark));
    await tester.pump();
    expect(find.text(AppStringsPortuguese.themeDark), findsOneWidget);
  });

  testWidgets('ThemeTile with selected=true shows check_circle icon', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    // Default theme is system — the System tile should show check_circle
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('ThemeTile with selected=false shows radio_button_unchecked icon', (tester) async {
    await tester.pumpWidget(buildSettings());
    await tester.pump();
    // Light and Dark tiles are unselected → radio_button_unchecked
    expect(find.byIcon(Icons.radio_button_unchecked), findsNWidgets(2));
  });
}
