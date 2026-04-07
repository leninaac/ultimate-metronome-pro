// test/features/metronome/presentation/widgets/metronome_bpm_control_card_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_settings_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_bpm_control_card.dart';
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
      home: const Scaffold(body: MetronomeBpmControlCard()),
    ),
  );
}

void main() {
  setUp(registerFallbacks);

  testWidgets('renders CONTROLE DE BPM label', (tester) async {
    await tester.pumpWidget(buildCard());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.bpmControl), findsOneWidget);
  });

  testWidgets('renders decrement button -5', (tester) async {
    await tester.pumpWidget(buildCard());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.decrementBpm), findsOneWidget);
  });

  testWidgets('renders increment button +5', (tester) async {
    await tester.pumpWidget(buildCard());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.incrementBpm), findsOneWidget);
  });

  testWidgets('renders slider hint text', (tester) async {
    await tester.pumpWidget(buildCard());
    await tester.pump();
    expect(find.text(AppStringsPortuguese.bpmSliderHint), findsOneWidget);
  });

  testWidgets('tapping -5 decrements BPM state', (tester) async {
    final r = MockMetronomeRepository();
    final s = MockMetronomeSettingsRepository();
    stubRepositoryDefaults(r);
    stubSettingsRepositoryDefaults(s);

    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          metronomeRepositoryProvider.overrideWithValue(r),
          metronomeSettingsRepositoryProvider.overrideWithValue(s),
          metronomeInitialSettingsProvider.overrideWith((_) async => null),
          beatEventsProvider.overrideWith((_) => const Stream.empty()),
        ],
        child: Builder(builder: (context) {
          container = ProviderScope.containerOf(context);
          return MaterialApp(
            theme: ThemeData(extensions: const [AppThemeColors.dark]),
            home: const Scaffold(body: MetronomeBpmControlCard()),
          );
        }),
      ),
    );
    await tester.pump();

    final initialBpm = container.read(metronomeNotifierProvider).bpm;
    await tester.tap(find.text(AppStringsPortuguese.decrementBpm));
    await tester.pump();

    expect(
      container.read(metronomeNotifierProvider).bpm,
      lessThan(initialBpm),
    );
  });
}
