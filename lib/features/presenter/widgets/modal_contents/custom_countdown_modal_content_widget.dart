import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/core/utils/duration_extension.dart';
import 'package:ultimate_metronome_pro/features/timer/presentation/providers/timer_notifier.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/styles/app_text_styles.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';

class CustomCountdownModalContentWidget extends ConsumerStatefulWidget {
  const CustomCountdownModalContentWidget({super.key});

  @override
  ConsumerState<CustomCountdownModalContentWidget> createState() =>
      _CustomCountdownModalContentWidgetState();
}

class _CustomCountdownModalContentWidgetState
    extends ConsumerState<CustomCountdownModalContentWidget> {
  int _hours = 0;
  int _minutes = 0;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    final target = ref.read(timerNotifierProvider).countdownTarget;
    _hours = target.inHours;
    _minutes = target.inMinutes % 60;
    _seconds = target.inSeconds % 60;
  }

  void _updateTarget() {
    ref.read(timerNotifierProvider.notifier).setCountdownTarget(
      Duration(hours: _hours, minutes: _minutes, seconds: _seconds),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(timerNotifierProvider);
    final timerNotifier = ref.read(timerNotifierProvider.notifier);

    final isRunning = timer.isCountdown && timer.isRunning;

    return Padding(
      padding: EdgeInsets.all(AppSpacing.medium(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Contagem Regressiva',
            style: AppTextStyles.regularTextStyle(
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.medium(context)),
          Text(
            isRunning
                ? timer.remaining.toCounterString()
                : Duration(hours: _hours, minutes: _minutes, seconds: _seconds)
                    .toCounterString(),
            style: AppTextStyles.appBarTitleTextStyle(
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.medium(context)),
          SizedBox(
            height: 150,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildPicker(
                  context: context,
                  label: 'Horas',
                  itemCount: 24,
                  initialValue: _hours,
                  onSelectedItemChanged: (v) {
                    setState(() => _hours = v);
                    _updateTarget();
                  },
                ),
                _buildPicker(
                  context: context,
                  label: 'Minutos',
                  itemCount: 60,
                  initialValue: _minutes,
                  onSelectedItemChanged: (v) {
                    setState(() => _minutes = v);
                    _updateTarget();
                  },
                ),
                _buildPicker(
                  context: context,
                  label: 'Segundos',
                  itemCount: 60,
                  initialValue: _seconds,
                  onSelectedItemChanged: (v) {
                    setState(() => _seconds = v);
                    _updateTarget();
                  },
                ),
              ],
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
                    // SessionCoordinator para o metrônomo automaticamente.
                    timerNotifier.pauseCountdown();
                  } else {
                    // SessionCoordinator inicia o metrônomo automaticamente.
                    timerNotifier.startCountdown(Duration.zero);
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
                onPressed: timerNotifier.resetCountdown,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPicker({
    required BuildContext context,
    required String label,
    required int itemCount,
    required int initialValue,
    required ValueChanged<int> onSelectedItemChanged,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: AppTextStyles.regularTextStyle(
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        SizedBox(
          width: 80,
          height: 100,
          child: CupertinoPicker(
            scrollController: FixedExtentScrollController(initialItem: initialValue),
            itemExtent: 32,
            onSelectedItemChanged: onSelectedItemChanged,
            children: List.generate(itemCount, (index) {
              return Center(
                child: Text(
                  index.toString().padLeft(2, '0'),
                  style: AppTextStyles.regularTextStyle(
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
