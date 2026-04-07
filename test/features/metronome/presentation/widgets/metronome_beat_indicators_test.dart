// test/features/metronome/presentation/widgets/metronome_beat_indicators_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_datasource_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/data/providers/metronome_settings_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_state.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_beat_indicators.dart';
import '../../../../mocks.dart';

Widget buildIndicators(MetronomeState state) {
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
      metronomeNotifierProvider.overrideWith(() => _FakeNotifier(state)),
    ],
    child: MaterialApp(
      theme: ThemeData(extensions: const [AppThemeColors.dark]),
      home: const Scaffold(body: MetronomeBeatIndicators()),
    ),
  );
}

class _FakeNotifier extends MetronomeNotifier {
  _FakeNotifier(this._state);
  final MetronomeState _state;

  @override
  MetronomeState build() => _state;
}

void main() {
  setUp(registerFallbacks);

  testWidgets('renders 4 beat indicators for 4/4', (tester) async {
    await tester.pumpWidget(
      buildIndicators(const MetronomeState(numerator: 4)),
    );
    await tester.pump();
    // Each beat is wrapped in Padding(horizontal: 10) — count these outer paddings
    expect(
      find.descendant(
        of: find.byType(Row),
        matching: find.byWidgetPredicate(
          (w) => w is Padding && w.padding == const EdgeInsets.symmetric(horizontal: 10),
        ),
      ),
      findsNWidgets(4),
    );
  });

  testWidgets('renders 3 beat indicators for 3/4', (tester) async {
    await tester.pumpWidget(
      buildIndicators(const MetronomeState(numerator: 3)),
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(Row),
        matching: find.byWidgetPredicate(
          (w) => w is Padding && w.padding == const EdgeInsets.symmetric(horizontal: 10),
        ),
      ),
      findsNWidgets(3),
    );
  });
}
