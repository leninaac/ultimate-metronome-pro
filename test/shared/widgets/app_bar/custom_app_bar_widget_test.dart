// test/shared/widgets/app_bar/custom_app_bar_widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ultimate_metronome_pro/app/router/route_names.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/themes/theme_notifier.dart';
import 'package:ultimate_metronome_pro/shared/widgets/app_bar/custom_app_bar_widget.dart';

import '../../../mocks.dart';

/// Fake notifier that never touches storage and allows programmatic state control.
class _FakeThemeNotifier extends ThemeNotifier {
  _FakeThemeNotifier(this._initial);
  final ThemeMode _initial;

  @override
  Future<ThemeMode> build() async => _initial;

  @override
  Future<void> setThemeMode(ThemeMode mode) async {
    state = AsyncData(mode);
  }
}

Widget _buildApp({
  required AppBarType appBarType,
  String title = 'Test',
  Function()? callback,
  ThemeMode themeMode = ThemeMode.system,
}) {
  final storage = MockLocalStorageClient();
  stubLocalStorageDefaults(storage);

  final router = GoRouter(
    initialLocation: RouteNames.metronome,
    routes: [
      GoRoute(
        path: RouteNames.metronome,
        builder:
            (_, _) => Scaffold(
              appBar: CustomAppBarWidget(
                appBarType: appBarType,
                title: title,
                callback: callback,
              ),
              body: const SizedBox(),
            ),
      ),
      GoRoute(
        path: RouteNames.settings,
        builder: (_, _) => const Scaffold(body: SizedBox()),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      themeNotifierProvider.overrideWith(() => _FakeThemeNotifier(themeMode)),
    ],
    child: MaterialApp.router(
      theme: ThemeData(extensions: const [AppThemeColors.dark]),
      routerConfig: router,
    ),
  );
}

void main() {
  setUp(registerFallbacks);

  group('CustomAppBarWidget — preferredSize', () {
    test('height equals kToolbarHeight', () {
      const widget = CustomAppBarWidget(
        appBarType: AppBarType.centeredTitle,
        title: 'Test',
      );
      expect(widget.preferredSize.height, kToolbarHeight);
    });
  });

  group('CustomAppBarWidget — centeredTitle', () {
    testWidgets('renders the menu icon', (tester) async {
      await tester.pumpWidget(
        _buildApp(appBarType: AppBarType.centeredTitle, title: 'Metrônomo'),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.menu), findsOneWidget);
    });

    testWidgets('renders the title text', (tester) async {
      await tester.pumpWidget(
        _buildApp(appBarType: AppBarType.centeredTitle, title: 'Metrônomo'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Metrônomo'), findsOneWidget);
    });

    testWidgets('navigates to settings when menu icon is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(_buildApp(appBarType: AppBarType.centeredTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      // After navigation the menu icon should no longer be visible on the settings page
      expect(find.byIcon(Icons.menu), findsNothing);
    });
  });

  group('CustomAppBarWidget — centeredTitleAndBackArrow', () {
    testWidgets('renders the back arrow icon', (tester) async {
      await tester.pumpWidget(
        _buildApp(
          appBarType: AppBarType.centeredTitleAndBackArrow,
          title: 'Configurações',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.arrow_back_ios), findsOneWidget);
    });

    testWidgets('renders the title text', (tester) async {
      await tester.pumpWidget(
        _buildApp(
          appBarType: AppBarType.centeredTitleAndBackArrow,
          title: 'Configurações',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Configurações'), findsOneWidget);
    });

    testWidgets('calls callback when back arrow is tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _buildApp(
          appBarType: AppBarType.centeredTitleAndBackArrow,
          callback: () => tapped = true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.arrow_back_ios));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });

  group('CustomAppBarWidget — theme toggle icon', () {
    testWidgets('shows settings_brightness icon for ThemeMode.system', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildApp(
          appBarType: AppBarType.centeredTitle,
          themeMode: ThemeMode.system,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.settings_brightness), findsOneWidget);
    });

    testWidgets('shows light_mode_outlined icon for ThemeMode.light', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildApp(
          appBarType: AppBarType.centeredTitle,
          themeMode: ThemeMode.light,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    });

    testWidgets('shows dark_mode_outlined icon for ThemeMode.dark', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildApp(
          appBarType: AppBarType.centeredTitle,
          themeMode: ThemeMode.dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    });

    testWidgets('tapping toggle cycles theme from system → light', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildApp(
          appBarType: AppBarType.centeredTitle,
          themeMode: ThemeMode.system,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.settings_brightness));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    });

    testWidgets('tapping toggle cycles theme from light → dark', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildApp(
          appBarType: AppBarType.centeredTitle,
          themeMode: ThemeMode.light,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.light_mode_outlined));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    });

    testWidgets('tapping toggle cycles theme from dark → system', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildApp(
          appBarType: AppBarType.centeredTitle,
          themeMode: ThemeMode.dark,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.dark_mode_outlined));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.settings_brightness), findsOneWidget);
    });
  });
}
