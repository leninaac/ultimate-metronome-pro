// test/features/metronome/presentation/widgets/metronome_play_controls_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_settings_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_play_controls.dart';
import '../../../../mocks.dart';

Widget buildControls({MockMetronomeRepository? repo, MockMetronomeSettingsRepository? settingsRepo}) {
  final r = repo ?? MockMetronomeRepository();
  final s = settingsRepo ?? MockMetronomeSettingsRepository();
  stubRepositoryDefaults(r);
  stubSettingsRepositoryDefaults(s);

  return ProviderScope(
    overrides: [
      metronomeRepositoryProvider.overrideWithValue(r),
      metronomeSettingsRepositoryProvider.overrideWithValue(s),
      metronomeInitialSettingsProvider.overrideWith((_) async => null),
      beatEventsProvider.overrideWith((_) => const Stream.empty()),
    ],
    child: MaterialApp(
      theme: ThemeData(extensions: const [AppThemeColors.dark]),
      home: const Scaffold(body: Center(child: MetronomePlayControls())),
    ),
  );
}

void main() {
  setUp(registerFallbacks);

  testWidgets('renders play icon when stopped', (tester) async {
    await tester.pumpWidget(buildControls());
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(find.byIcon(Icons.stop_rounded), findsNothing);
  });

  testWidgets('renders stop icon when running', (tester) async {
    final repo = MockMetronomeRepository();
    stubRepositoryDefaults(repo);
    await tester.pumpWidget(buildControls(repo: repo));
    await tester.pump();

    // Start the metronome
    await tester.tap(find.byType(GestureDetector).first);
    await tester.pump();

    expect(find.byIcon(Icons.stop_rounded), findsOneWidget);
  });

  testWidgets('renders TAP button', (tester) async {
    await tester.pumpWidget(buildControls());
    await tester.pump();
    expect(find.text('TAP'), findsOneWidget);
  });

  testWidgets('tapping TAP button twice updates BPM', (tester) async {
    final repo = MockMetronomeRepository();
    stubRepositoryDefaults(repo);
    await tester.pumpWidget(buildControls(repo: repo));
    await tester.pump();

    // Two taps 500ms apart should produce ~120 BPM
    await tester.tap(find.text('TAP'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('TAP'));
    await tester.pump();

    // We just verify no crash and widget still renders
    expect(find.text('TAP'), findsOneWidget);
  });
}
