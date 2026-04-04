import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';

import '../../../../design_system/dimens/app_spacing.dart';
import '../sliders/custom_slider_widget.dart';
import '../styles/app_text_styles.dart';

class BpmChangeCardWidget extends ConsumerWidget {
  const BpmChangeCardWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metronome = ref.watch(metronomeNotifierProvider);
    final notifier = ref.read(metronomeNotifierProvider.notifier);

    return Card(
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.medium(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => notifier.configureBpmChange(
                enabled: !metronome.enableBpmChange,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStringsPortuguese.changeBpmAutomatically,
                    style: AppTextStyles.subTitleTextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                  Switch(
                    value: metronome.enableBpmChange,
                    onChanged: (v) =>
                        notifier.configureBpmChange(enabled: v),
                    activeThumbColor: Theme.of(context).colorScheme.onPrimary,
                    inactiveTrackColor: Theme.of(context).colorScheme.onTertiary,
                  ),
                ],
              ),
            ),
            if (metronome.enableBpmChange) ...[
              const SizedBox(height: 12),
              CustomSliderWidget(
                label: AppStringsPortuguese.measuresToChange,
                value: metronome.measuresToChange.toDouble(),
                min: 1,
                max: 32,
                divisions: 31,
                onChanged: (v) => notifier.configureBpmChange(
                  enabled: true,
                  measuresToChange: v.toInt(),
                ),
              ),
              const SizedBox(height: 12),
              CustomSliderWidget(
                label: AppStringsPortuguese.bpmIncrement,
                value: metronome.bpmChangeValue,
                min: -20,
                max: 20,
                divisions: 40,
                onChanged: (v) => notifier.configureBpmChange(
                  enabled: true,
                  bpmChangeValue: v,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}