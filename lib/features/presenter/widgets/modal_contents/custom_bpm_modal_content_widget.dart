import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_dimens.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/styles/app_text_styles.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';

class CustomBpmModalContentWidget extends ConsumerStatefulWidget {
  const CustomBpmModalContentWidget({super.key});

  @override
  ConsumerState<CustomBpmModalContentWidget> createState() =>
      _CustomBpmModalContentWidgetState();
}

class _CustomBpmModalContentWidgetState
    extends ConsumerState<CustomBpmModalContentWidget> {
  late FixedExtentScrollController _bpmScrollController;

  @override
  void initState() {
    super.initState();
    const minBpm = AppDimens.minBpmPicker;
    const maxBpm = AppDimens.maxBpmPicker;
    final currentBpm =
        ref.read(metronomeNotifierProvider).bpm.round().clamp(minBpm, maxBpm);
    _bpmScrollController =
        FixedExtentScrollController(initialItem: currentBpm - minBpm);
  }

  @override
  void dispose() {
    _bpmScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const minBpm = AppDimens.minBpmPicker;
    const maxBpm = AppDimens.maxBpmPicker;
    const bpmRange = maxBpm - minBpm + 1;
    final notifier = ref.read(metronomeNotifierProvider.notifier);

    return Padding(
      padding: EdgeInsets.all(AppSpacing.medium(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStringsPortuguese.bpmLabel,
            style: AppTextStyles.regularTextStyle(
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.small(context)),
          SizedBox(
            height: 70,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 70,
                  child: CupertinoPicker(
                    scrollController: _bpmScrollController,
                    itemExtent: 32,
                    onSelectedItemChanged: (index) {
                      notifier.setBpm((index + minBpm).toDouble());
                    },
                    children: List.generate(bpmRange, (index) {
                      final value = index + minBpm;
                      return Center(
                        child: Text(
                          '$value',
                          style: AppTextStyles.regularTextStyle(
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.small(context)),
          SizedBox(
            width: double.maxFinite,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                AppStringsPortuguese.save,
                style: AppTextStyles.regularTextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}