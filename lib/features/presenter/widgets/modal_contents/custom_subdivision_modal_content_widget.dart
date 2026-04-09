import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/constants/app_musical_signatures.dart';
import 'package:ultimate_metronome_pro/core/enums/musical_notes_enum.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/list_wheel_scroll_view/custom_image_list_wheel_scroll_view_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/styles/app_text_styles.dart';

class CustomSubdivisionModalContentWidget extends ConsumerStatefulWidget {
  const CustomSubdivisionModalContentWidget({super.key});

  @override
  ConsumerState<CustomSubdivisionModalContentWidget> createState() =>
      _CustomSubdivisionModalContentWidgetState();
}

class _CustomSubdivisionModalContentWidgetState
    extends ConsumerState<CustomSubdivisionModalContentWidget> {
  static final List<String> _subdivisionIcons =
      kSubdivisionNoteIcons.map(musicalNoteIconString).toList();

  late FixedExtentScrollController _controller;

  @override
  void initState() {
    super.initState();
    final subdivision = ref.read(metronomeNotifierProvider).subdivision;
    _controller = FixedExtentScrollController(
      initialItem: AppMusicalSignatures.kAppSubdivisionMusicalSignature
          .indexOf(subdivision)
          .clamp(0, _subdivisionIcons.length - 1),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(metronomeNotifierProvider.notifier);

    return Padding(
      padding: EdgeInsets.all(AppSpacing.medium(context)),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStringsPortuguese.subdivision,
              style: AppTextStyles.regularTextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
            SizedBox(height: AppSpacing.medium(context)),
            SizedBox(
              height: 216,
              child: CustomImageListWheelScrollViewWidget(
                controller: _controller,
                items: _subdivisionIcons,
                onSelectedItemChanged: (index) => notifier.setSubdivision(
                  AppMusicalSignatures.kAppSubdivisionMusicalSignature[index],
                ),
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
