import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ultimate_metronome_pro/app/router/route_names.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/pages/metronome_page.dart';
import 'package:ultimate_metronome_pro/features/settings/presentation/pages/settings_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RouteNames.metronome,
    debugLogDiagnostics: false,

    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('${AppStringsPortuguese.pageNotFound}${state.uri}'),
      ),
    ),

    routes: [
      GoRoute(
        path: RouteNames.metronome,
        name: RouteNames.metronome,
        builder: (context, state) => const MetronomePage(),
      ),
      GoRoute(
        path: RouteNames.settings,
        name: RouteNames.settings,
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
});
