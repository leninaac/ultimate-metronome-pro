import 'package:flutter/material.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';

class FlutterErrorWidget extends StatelessWidget {
  final FlutterErrorDetails errorDetails;

  const FlutterErrorWidget(this.errorDetails, {super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStringsPortuguese.errorAppTitle,
      home: Scaffold(
        appBar: AppBar(
          title: Text(AppStringsPortuguese.errorWidgetTitle),
        ),
        body: Center(
          child: Text(
            '${AppStringsPortuguese.errorWidgetBody}${errorDetails.exceptionAsString()}',
            style: const TextStyle(color: Colors.red),
          ),
        ),
      ),
    );
  }
}
