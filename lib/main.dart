import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/app/app_initializer.dart';
import 'package:ultimate_metronome_pro/core/providers/storage_providers.dart';
import 'package:ultimate_metronome_pro/app/app_widget.dart';
import 'package:ultimate_metronome_pro/shared/widgets/errors/flutter_error_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
    runApp(FlutterErrorWidget(details));
  };

  final deps = await AppInitializer.initialize();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(deps.sharedPreferences),
        hiveBoxProvider.overrideWithValue(deps.hiveBox),
      ],
      child: const AppWidget(),
    ),
  );
}
