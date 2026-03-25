import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/styles/app_text_styles.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';

class CustomTimeSignatureModalContentWidget extends ConsumerStatefulWidget {
  const CustomTimeSignatureModalContentWidget({super.key});

  @override
  ConsumerState<CustomTimeSignatureModalContentWidget> createState() =>
      _CustomTimeSignatureModalContentWidgetState();
}

class _CustomTimeSignatureModalContentWidgetState
    extends ConsumerState<CustomTimeSignatureModalContentWidget> {
  static const List<int> _denominatorOptions = [1, 2, 4, 8];

  late FixedExtentScrollController _numeratorController;
  late FixedExtentScrollController _denominatorController;

  @override
  void initState() {
    super.initState();
    final metronome = ref.read(metronomeNotifierProvider);
    final numeratorInitial = metronome.numerator.clamp(1, 16);
    final denominatorInitial = _denominatorOptions.contains(metronome.denominator)
        ? metronome.denominator
        : 4;
    _numeratorController =
        FixedExtentScrollController(initialItem: numeratorInitial - 1);
    _denominatorController = FixedExtentScrollController(
      initialItem: _denominatorOptions.indexOf(denominatorInitial),
    );
  }

  @override
  void dispose() {
    _numeratorController.dispose();
    _denominatorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metronome = ref.watch(metronomeNotifierProvider);
    final notifier = ref.read(metronomeNotifierProvider.notifier);

    return Padding(
      padding: EdgeInsets.all(AppSpacing.medium(context)),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStringsPortuguese.musicalSignature,
              style: AppTextStyles.regularTextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
            SizedBox(height: AppSpacing.medium(context)),
            Text(
              metronome.timeSignature,
              style: AppTextStyles.appBarTitleTextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
            SizedBox(height: AppSpacing.medium(context)),
            SizedBox(
              height: 70,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SizedBox(
                    width: 80,
                    height: 70,
                    child: CupertinoPicker(
                      scrollController: _numeratorController,
                      itemExtent: 32,
                      onSelectedItemChanged: (index) =>
                          notifier.setNumerator(index + 1),
                      children: List.generate(16, (index) {
                        return Center(
                          child: Text(
                            '${index + 1}',
                            style: AppTextStyles.regularTextStyle(
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    height: 70,
                    child: CupertinoPicker(
                      scrollController: _denominatorController,
                      itemExtent: 32,
                      onSelectedItemChanged: (index) =>
                          notifier.setDenominator(_denominatorOptions[index]),
                      children: _denominatorOptions.map((d) {
                        return Center(
                          child: Text(
                            '$d',
                            style: AppTextStyles.regularTextStyle(
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.medium(context)),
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
      ),
    );
  }
}