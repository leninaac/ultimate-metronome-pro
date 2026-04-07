// test/features/metronome/presentation/widgets/metronome_auto_bpm_card_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_settings_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_auto_bpm_card.dart';
import '../../../../mocks.dart';

Widget buildCard() {
  final r = MockMetronomeRepository();
  final s = MockMetronomeSettingsRepository();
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
      home: const Scaffold(body: SingleChildScrollView(child: MetronomeAutoBpmCard())),
    ),
  );
}

void main() {
  setUp(registerFallbacks);

  testWidgets('renders Auto BPM title', (tester) async {
    await tester.pumpWidget(buildCard());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.autoBpm), findsOneWidget);
  });

  testWidgets('sliders hidden when disabled', (tester) async {
    await tester.pumpWidget(buildCard());
    await tester.pump();
    expect(find.byType(Slider), findsNothing);
  });

  testWidgets('tapping toggle shows sliders', (tester) async {
    await tester.pumpWidget(buildCard());
    await tester.pump();

    // Tap the toggle GestureDetector
    await tester.tap(find.byType(GestureDetector).last);
    await tester.pumpAndSettle();

    expect(find.byType(Slider), findsNWidgets(2));
  });
}
