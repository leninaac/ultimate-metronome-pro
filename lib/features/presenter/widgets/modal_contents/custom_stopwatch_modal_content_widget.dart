import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/core/utils/duration_extension.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/styles/app_text_styles.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/features/timer/presentation/providers/timer_notifier.dart';

class CustomStopwatchModalContentWidget extends ConsumerWidget {
  const CustomStopwatchModalContentWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(timerNotifierProvider);
    final notifier = ref.read(timerNotifierProvider.notifier);
    final elapsed = timer.elapsed;
    final isRunning = timer.isStopwatch && timer.isRunning;

    return Padding(
      padding: EdgeInsets.all(AppSpacing.medium(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Cronômetro',
            style: AppTextStyles.regularTextStyle(
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.medium(context)),
          Text(
            elapsed.toCounterString(),
            style: AppTextStyles.appBarTitleTextStyle(
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.medium(context)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(
                  isRunning ? Icons.pause : Icons.play_arrow,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
                onPressed: () {
                  if (isRunning) {
                    notifier.pauseStopwatch();
                  } else {
                    notifier.startStopwatch();
                    Navigator.pop(context);
                  }
                },
              ),
              SizedBox(width: AppSpacing.medium(context)),
              IconButton(
                icon: Icon(
                  Icons.stop,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
                onPressed: notifier.resetStopwatch,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
