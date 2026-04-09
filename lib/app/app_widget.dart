import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/app/coordination/session_coordinator.dart';
import 'package:ultimate_metronome_pro/app/router/router_provider.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/design_system/themes/app_theme.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/design_system/themes/theme_notifier.dart';

class AppWidget extends ConsumerStatefulWidget {
  const AppWidget({super.key});

  @override
  ConsumerState<AppWidget> createState() => _AppWidgetState();
}

class _AppWidgetState extends ConsumerState<AppWidget> {
  @override
  void initState() {
    super.initState();
    // Inicializa o engine nativo com os paths de áudio configurados.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(metronomeNotifierProvider.notifier).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Ativa o SessionCoordinator — coordena Timer ↔ Metronome sem acoplamento direto.
    ref.watch(sessionCoordinatorProvider);

    final router = ref.watch(routerProvider);
    // AsyncNotifier: usa ThemeMode.system como fallback enquanto carrega.
    final themeMode = ref.watch(themeNotifierProvider).valueOrNull ?? ThemeMode.system;

    return MaterialApp.router(
      title: AppStringsPortuguese.appTitle,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: themeMode,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', 'BR'),
        Locale('en', 'US'),
        Locale('es', 'ES'),
      ],
      locale: const Locale('pt', 'BR'),
    );
  }
}
