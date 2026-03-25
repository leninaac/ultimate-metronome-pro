import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:ultimate_metronome_pro/consts/musical_signatures/app_musical_signatures.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_colors.dart';
import 'package:ultimate_metronome_pro/design_system/typography/app_font_names.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_bottom_row.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_bpm_display.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/alert_dialogs/custom_alert_dialog_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/list_wheel_scroll_view/custom_image_list_wheel_scroll_view_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_time_signature_modal_content_widget.dart';

import '../../../../core/enums/musical_notes_enum.dart';

class MetronomePage extends ConsumerWidget {
  const MetronomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sw = MediaQuery.of(context).size.width;
    final sh = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.darkCharcoalColor,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _BeatIndicatorRow(screenWidth: sw, screenHeight: sh),
            _TimeSignatureSection(screenWidth: sw, screenHeight: sh),
            MetronomeBpmDisplay(screenWidth: sw, screenHeight: sh),
            _BpmControls(screenWidth: sw, screenHeight: sh),
            _MetronomePlayStop(screenWidth: sw, screenHeight: sh),
            MetronomeBottomRow(screenWidth: sw, screenHeight: sh),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ── Beat Indicator Row ────────────────────────────────────────────────────────

class _BeatIndicatorRow extends ConsumerWidget {
  const _BeatIndicatorRow({required this.screenWidth, required this.screenHeight});

  final double screenWidth;
  final double screenHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metronome = ref.watch(metronomeNotifierProvider);
    final paddingHorizontal = screenWidth * 0.08;
    final paddingVertical = screenHeight * 0.08;

    double iconSize = (screenWidth * 0.5) / metronome.numerator;
    iconSize = iconSize.clamp(20.0, screenWidth * 0.1);

    return Padding(
      padding: EdgeInsets.only(
        top: paddingVertical,
        right: paddingHorizontal,
        left: paddingHorizontal,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(metronome.numerator, (index) {
          return Icon(
            index + 1 == metronome.currentBeat && metronome.isRunning
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: Colors.white,
            size: iconSize,
          );
        }),
      ),
    );
  }
}

// ── Time Signature + Subdivision Section ─────────────────────────────────────

class _TimeSignatureSection extends ConsumerStatefulWidget {
  const _TimeSignatureSection({required this.screenWidth, required this.screenHeight});

  final double screenWidth;
  final double screenHeight;

  @override
  ConsumerState<_TimeSignatureSection> createState() => _TimeSignatureSectionState();
}

class _TimeSignatureSectionState extends ConsumerState<_TimeSignatureSection> {
  late FixedExtentScrollController _subdivisionController;

  @override
  void initState() {
    super.initState();
    final subdivision = ref.read(metronomeNotifierProvider).subdivision;
    _subdivisionController = FixedExtentScrollController(
      initialItem: AppMusicalSignatures.kAppSubdivisionMusicalSignature
          .indexOf(subdivision)
          .clamp(0, AppMusicalSignatures.kAppSubdivisionMusicalSignature.length - 1),
    );
  }

  @override
  void dispose() {
    _subdivisionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metronome = ref.watch(metronomeNotifierProvider);
    final notifier = ref.read(metronomeNotifierProvider.notifier);
    final sw = widget.screenWidth;
    final sh = widget.screenHeight;
    final paddingHorizontal = sw * 0.08;
    final paddingVertical = sh * 0.08;

    return Padding(
      padding: EdgeInsets.only(
        top: paddingVertical,
        right: paddingHorizontal,
        left: paddingHorizontal,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Compasso
          OutlinedButton(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => const Dialog(
                child: CustomTimeSignatureModalContentWidget(),
              ),
            ),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
              side: BorderSide(color: Colors.white, width: sw * 0.005),
              minimumSize: Size(sw * 0.15, sw * 0.15),
              padding: EdgeInsets.zero,
            ),
            child: Text(
              metronome.timeSignature,
              style: TextStyle(
                fontFamily: AppFonts.modernSansFont,
                fontSize: sw * 0.07,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          // Subdivisão (aguardando SVGs)
          OutlinedButton(
            onPressed: () => showDialog(
              context: context,
              builder: (ctx) => CustomAlertDialog(
                title: 'Subdivisão',
                content: CustomImageListWheelScrollViewWidget(
                  controller: _subdivisionController,
                  onSelectedItemChanged: (index) {
                    notifier.setSubdivision(
                      AppMusicalSignatures.kAppSubdivisionMusicalSignature[index],
                    );
                  },
                  items: [
                    musicalNoteIconString(MusicalNotesEnum.quarterNote),
                    musicalNoteIconString(MusicalNotesEnum.eighthNote),
                    musicalNoteIconString(MusicalNotesEnum.sixteenthNote),
                    musicalNoteIconString(MusicalNotesEnum.tripletNote),
                    musicalNoteIconString(MusicalNotesEnum.tripletRestNote),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Fechar', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
              side: BorderSide(color: Colors.white, width: sw * 0.005),
              minimumSize: Size(sw * 0.15, sw * 0.15),
              padding: EdgeInsets.zero,
            ),
            child: SvgPicture.asset(
              musicalNoteIconString(MusicalNotesEnum.quarterNote),
              width: sw * 0.08,
              height: sw * 0.08,
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            ),
          ),
        ],
      ),
    );
  }
}

// ── BPM Controls (Slider + −/+) ───────────────────────────────────────────────

class _BpmControls extends ConsumerWidget {
  const _BpmControls({required this.screenWidth, required this.screenHeight});

  final double screenWidth;
  final double screenHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metronome = ref.watch(metronomeNotifierProvider);
    final notifier = ref.read(metronomeNotifierProvider.notifier);
    final sw = screenWidth;
    final paddingHorizontal = sw * 0.08;

    return Padding(
      padding: EdgeInsets.all(paddingHorizontal),
      child: Row(
        children: [
          OutlinedButton(
            onPressed: () => notifier.setBpm(metronome.bpm - 1),
            style: OutlinedButton.styleFrom(
              shape: const CircleBorder(),
              side: BorderSide(color: Colors.white, width: sw * 0.005),
              padding: EdgeInsets.all(sw * 0.02),
            ),
            child: Icon(Icons.remove, color: Colors.white, size: sw * 0.1),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: Colors.black,
                inactiveTrackColor: Colors.white,
                thumbColor: Colors.black,
                activeTickMarkColor: AppColors.darkCharcoalColor,
                inactiveTickMarkColor: Colors.white,
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: sw * 0.03),
                trackShape: const RoundedRectSliderTrackShape(),
                trackHeight: sw * 0.01,
              ),
              child: Slider(
                min: 20,
                max: 300,
                divisions: 56,
                value: metronome.bpm.clamp(20, 300),
                onChanged: notifier.setBpm,
              ),
            ),
          ),
          OutlinedButton(
            onPressed: () => notifier.setBpm(metronome.bpm + 1),
            style: OutlinedButton.styleFrom(
              shape: const CircleBorder(),
              side: BorderSide(color: Colors.white, width: sw * 0.005),
              padding: EdgeInsets.all(sw * 0.02),
            ),
            child: Icon(Icons.add, color: Colors.white, size: sw * 0.1),
          ),
        ],
      ),
    );
  }
}

// ── Play / Stop ───────────────────────────────────────────────────────────────

class _MetronomePlayStop extends ConsumerWidget {
  const _MetronomePlayStop({required this.screenWidth, required this.screenHeight});

  final double screenWidth;
  final double screenHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(metronomeNotifierProvider.notifier);
    final sw = screenWidth;
    final paddingHorizontal = sw * 0.08;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: paddingHorizontal),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          OutlinedButton(
            onPressed: notifier.start,
            style: OutlinedButton.styleFrom(
              shape: const CircleBorder(),
              side: BorderSide(color: Colors.white, width: sw * 0.005),
              padding: EdgeInsets.all(sw * 0.02),
            ),
            child: Icon(Icons.play_arrow, color: Colors.white, size: sw * 0.1),
          ),
          OutlinedButton(
            onPressed: notifier.stop,
            style: OutlinedButton.styleFrom(
              shape: const CircleBorder(),
              side: BorderSide(color: Colors.white, width: sw * 0.005),
              padding: EdgeInsets.all(sw * 0.02),
            ),
            child: Icon(Icons.stop, color: Colors.white, size: sw * 0.1),
          ),
        ],
      ),
    );
  }
}
