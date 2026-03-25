import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ultimate_metronome_pro/consts/musical_signatures/app_musical_signatures.dart';
import 'package:ultimate_metronome_pro/core/enums/musical_notes_enum.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_dimens.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/timer/presentation/providers/timer_notifier.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/alert_dialogs/custom_alert_dialog_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/app_bar/custom_app_bar_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/background/app_background_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/buttons/custom_circular_button_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/buttons/custom_rectangle_button_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/list_wheel_scroll_view/custom_image_list_wheel_scroll_view_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_bpm_modal_content_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_countdown_modal_content_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_time_signature_modal_content_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/paints/custom_circle_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/styles/app_text_styles.dart';

import '../../../../design_system/dimens/app_spacing.dart';
import '../../widgets/bottom_sheet/custom_bottom_sheet_widget.dart';
import '../../widgets/modal_contents/custom_stopwatch_modal_content_widget.dart';
import '../../widgets/paints/custom_beat_widget.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metronome = ref.watch(metronomeNotifierProvider);
    final timer = ref.watch(timerNotifierProvider);
    final metronomeNotifier = ref.read(metronomeNotifierProvider.notifier);
    final timerNotifier = ref.read(timerNotifierProvider.notifier);

    final screenSize = MediaQuery.of(context).size;
    final smallerDimension = min(screenSize.width, screenSize.height);
    final incrementButtonSize = smallerDimension * 0.12;
    final textPadding = incrementButtonSize * 0.2;

    final isCountdownRunning = timer.isCountdown && timer.isRunning;
    final isStopwatchRunning = timer.isStopwatch && timer.isRunning;

    return AppBackgroundWidget(
      appBar: CustomAppBarWidget(
        appBarType: AppBarType.centeredTitle,
        title: AppStringsPortuguese.appName,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.small(context),
          right: AppSpacing.small(context),
          top: AppSpacing.extraSmall(context),
          bottom: AppSpacing.extraSmall(context),
        ),
        child: Column(
          children: [
            // ── Beat indicators ──────────────────────────────────────────
            Builder(
              builder: (_) {
                final n = metronome.numerator.clamp(1, 16);
                final activeIndex = metronome.currentBeat - 1; // currentBeat is 1-based

                const reservedHeightFactor = 0.12;

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final screenHeight = MediaQuery.of(context).size.height;
                    final reservedHeight = screenHeight * reservedHeightFactor;

                    return SizedBox(
                      height: reservedHeight,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: constraints.maxWidth *
                              AppDimens.beatIndicatorHorizontalPaddingFactor,
                        ),
                        child: Row(
                          children: List.generate(n, (index) {
                            final isActive =
                                index == activeIndex && metronome.isRunning;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: constraints.maxWidth *
                                      AppDimens.beatIndicatorItemPaddingFactor,
                                ),
                                child: Center(
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: FractionallySizedBox(
                                      widthFactor: isActive
                                          ? AppDimens.activeBeatIndicatorSizeFactor
                                          : AppDimens.inactiveBeatIndicatorSizeFactor,
                                      heightFactor: isActive
                                          ? AppDimens.activeBeatIndicatorSizeFactor
                                          : AppDimens.inactiveBeatIndicatorSizeFactor,
                                      child: CustomBeatWidget(
                                        filled: isActive,
                                        color: Theme.of(context).colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    );
                  },
                );
              },
            ),

            // ── Time signature + Subdivision row ─────────────────────────
            _TimeSignatureRow(screenHeight: screenSize.height),

            // ── Circle + Play button ──────────────────────────────────────
            Expanded(
              child: LayoutBuilder(
                builder: (ctx, constraints) {
                  final diameter =
                      min(constraints.maxWidth, constraints.maxHeight) * 0.75;
                  final buttonSize = diameter * 0.225;

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomCircleWidget(
                        size: diameter,
                        duration: Duration(
                          hours: timer.countdownTarget.inHours,
                          minutes: timer.countdownTarget.inMinutes % 60,
                          seconds: timer.countdownTarget.inSeconds % 60,
                        ),
                        innerColor: Theme.of(context).colorScheme.onSurface,
                        outerColor: Theme.of(context).colorScheme.onSurface,
                        bpm: metronome.bpm.round(),
                        bpmClicked: () => showModalBottomSheet(
                          context: context,
                          builder: (context) => const CustomBottomSheetWidget(
                            content: CustomBpmModalContentWidget(),
                          ),
                        ),
                        tempoLabel: metronome.musicalTempo.label,
                        isCountdownActive: isCountdownRunning,
                        isBpmChangeWarning: metronome.isBpmChangeWarningActive,
                        musicalSignature: metronome.timeSignature,
                      ),
                      SizedBox(
                        height: constraints.maxHeight * AppDimens.playButtonMarginFactor,
                      ),
                      Center(
                        child: CustomCircularButtonWidget(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          iconColor: Theme.of(context).colorScheme.onPrimary,
                          icon: Icon(
                            metronome.isRunning ? Icons.stop : Icons.play_arrow,
                          ),
                          size: buttonSize,
                          borderColor: Theme.of(context).colorScheme.onPrimary,
                          borderWidth: AppDimens.defaultBorderWidth,
                          onPressed: () {
                            if (!metronome.isRunning) {
                              metronomeNotifier.start();
                            } else {
                              metronomeNotifier.stop();
                              if (isStopwatchRunning) timerNotifier.pauseStopwatch();
                              if (isCountdownRunning) timerNotifier.pauseCountdown();
                            }
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            SizedBox(height: AppSpacing.small(context)),

            // ── BPM Slider row ────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.medium(context)),
              child: Row(
                children: [
                  CustomCircularButtonWidget(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    iconColor: Theme.of(context).colorScheme.onPrimary,
                    icon: FittedBox(
                      child: Padding(
                        padding: EdgeInsets.all(textPadding),
                        child: Text(
                          AppStringsPortuguese.decrementBpm,
                          style: AppTextStyles.appBarTitleTextStyle(
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                      ),
                    ),
                    size: incrementButtonSize,
                    borderColor: Theme.of(context).colorScheme.onPrimary,
                    borderWidth: AppDimens.defaultBorderWidth,
                    onPressed: () => metronomeNotifier.setBpm(metronome.bpm - 5),
                  ),
                  SizedBox(width: AppSpacing.medium(context)),
                  Expanded(
                    child: Slider(
                      value: metronome.bpm,
                      min: AppDimens.minBpmSlider,
                      max: AppDimens.maxBpmSlider,
                      label: metronome.bpm.toInt().toString(),
                      onChanged: metronomeNotifier.setBpm,
                      activeColor: Theme.of(context).colorScheme.onPrimary,
                      inactiveColor: Theme.of(context).colorScheme.onTertiary,
                    ),
                  ),
                  SizedBox(width: AppSpacing.medium(context)),
                  CustomCircularButtonWidget(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    iconColor: Theme.of(context).colorScheme.onPrimary,
                    icon: FittedBox(
                      child: Padding(
                        padding: EdgeInsets.all(textPadding),
                        child: Text(
                          AppStringsPortuguese.incrementBpm,
                          style: AppTextStyles.appBarTitleTextStyle(
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                      ),
                    ),
                    size: incrementButtonSize,
                    borderColor: Theme.of(context).colorScheme.onPrimary,
                    borderWidth: AppDimens.defaultBorderWidth,
                    onPressed: () => metronomeNotifier.setBpm(metronome.bpm + 5),
                  ),
                ],
              ),
            ),

            SizedBox(height: AppSpacing.large(context)),

            // ── BPM change card ───────────────────────────────────────────
            Card(
              color: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius),
              ),
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.medium(context)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => metronomeNotifier.configureBpmChange(
                        enabled: !metronome.enableBpmChange,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStringsPortuguese.changeBpmLabel,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.regularTextStyle(
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                          Switch(
                            value: metronome.enableBpmChange,
                            onChanged: (v) => metronomeNotifier.configureBpmChange(
                              enabled: v,
                            ),
                            activeThumbColor: Theme.of(context).colorScheme.onPrimary,
                            inactiveTrackColor:
                                Theme.of(context).colorScheme.onTertiary,
                          ),
                        ],
                      ),
                    ),
                    if (metronome.enableBpmChange) ...[
                      SizedBox(height: AppSpacing.medium(context)),
                      Text(
                        '${AppStringsPortuguese.measuresToChangeLabel}${metronome.measuresToChange}',
                        style: AppTextStyles.regularTextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                      Slider(
                        value: metronome.measuresToChange.toDouble(),
                        min: AppDimens.minMeasuresToChange,
                        max: AppDimens.maxMeasuresToChange,
                        label: '${metronome.measuresToChange}',
                        onChanged: (v) => metronomeNotifier.configureBpmChange(
                          enabled: true,
                          measuresToChange: v.toInt(),
                        ),
                        activeColor: Theme.of(context).colorScheme.onPrimary,
                        inactiveColor: Theme.of(context).colorScheme.onTertiary,
                      ),
                      SizedBox(height: AppSpacing.medium(context)),
                      Text(
                        '${AppStringsPortuguese.bpmIncrementLabel}${metronome.bpmChangeValue.round()}',
                        style: AppTextStyles.regularTextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                      Slider(
                        value: metronome.bpmChangeValue,
                        min: AppDimens.minBpmChangeValue,
                        max: AppDimens.maxBpmChangeValue,
                        label: '${metronome.bpmChangeValue.round()}',
                        onChanged: (v) => metronomeNotifier.configureBpmChange(
                          enabled: true,
                          bpmChangeValue: v,
                        ),
                        activeColor: Theme.of(context).colorScheme.onPrimary,
                        inactiveColor: Theme.of(context).colorScheme.onTertiary,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            SizedBox(height: AppSpacing.medium(context)),

            // ── Timer display ─────────────────────────────────────────────
            if (isStopwatchRunning || isCountdownRunning)
              Text(
                isStopwatchRunning
                    ? '${timer.elapsed.inHours.toString().padLeft(2, '0')}:${(timer.elapsed.inMinutes % 60).toString().padLeft(2, '0')}:${(timer.elapsed.inSeconds % 60).toString().padLeft(2, '0')}'
                    : '${timer.remaining.inHours.toString().padLeft(2, '0')}:${(timer.remaining.inMinutes % 60).toString().padLeft(2, '0')}:${(timer.remaining.inSeconds % 60).toString().padLeft(2, '0')}',
                style: AppTextStyles.appBarTitleTextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),

            SizedBox(height: AppSpacing.medium(context)),

            // ── Stopwatch / Countdown buttons ─────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomRectangleButtonWidget(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  iconColor: Theme.of(context).colorScheme.onPrimary,
                  widget: FittedBox(
                    child: Padding(
                      padding:
                          EdgeInsets.all(MediaQuery.of(context).size.width * 0.001),
                      child: Text(
                        AppStringsPortuguese.stopwatch,
                        style: AppTextStyles.regularTextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                  size: MediaQuery.of(context).size.width * 0.10,
                  borderColor: Theme.of(context).colorScheme.onPrimary,
                  borderWidth: AppDimens.defaultBorderWidth,
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const CustomBottomSheetWidget(
                      content: CustomStopwatchModalContentWidget(),
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.medium(context)),
                CustomRectangleButtonWidget(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  iconColor: Theme.of(context).colorScheme.onPrimary,
                  widget: FittedBox(
                    child: Padding(
                      padding:
                          EdgeInsets.all(MediaQuery.of(context).size.width * 0.001),
                      child: Text(
                        AppStringsPortuguese.countdown,
                        style: AppTextStyles.regularTextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                  size: MediaQuery.of(context).size.width * 0.10,
                  borderColor: Theme.of(context).colorScheme.onPrimary,
                  borderWidth: AppDimens.defaultBorderWidth,
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    builder: (context) =>
                        const CustomCountdownModalContentWidget(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Time Signature + Subdivision Row ─────────────────────────────────────────

class _TimeSignatureRow extends ConsumerStatefulWidget {
  const _TimeSignatureRow({required this.screenHeight});

  final double screenHeight;

  @override
  ConsumerState<_TimeSignatureRow> createState() => _TimeSignatureRowState();
}

class _TimeSignatureRowState extends ConsumerState<_TimeSignatureRow> {
  late FixedExtentScrollController _subdivisionController;

  @override
  void initState() {
    super.initState();
    final subdivision = ref.read(metronomeNotifierProvider).subdivision;
    _subdivisionController = FixedExtentScrollController(
      initialItem: AppMusicalSignatures.kAppSubdivisionMusicalSignature
          .indexOf(subdivision)
          .clamp(0, kSubdivisionNoteIcons.length - 1),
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
    final buttonSize = widget.screenHeight * 0.06;
    final currentSubdivisionIndex = AppMusicalSignatures
        .kAppSubdivisionMusicalSignature
        .indexOf(metronome.subdivision)
        .clamp(0, kSubdivisionNoteIcons.length - 1);

    return SizedBox(
      height: widget.screenHeight * 0.08,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ── Compasso ─────────────────────────────────────────────────────
          OutlinedButton(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => const Dialog(
                child: CustomTimeSignatureModalContentWidget(),
              ),
            ),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius),
              ),
              side: BorderSide(
                color: Theme.of(context).colorScheme.onPrimary,
                width: AppDimens.defaultBorderWidth,
              ),
              minimumSize: Size(buttonSize * 1.4, buttonSize),
              padding: EdgeInsets.zero,
            ),
            child: Text(
              metronome.timeSignature,
              style: AppTextStyles.appBarTitleTextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ),

          SizedBox(width: AppSpacing.large(context)),

          // ── Subdivisão ────────────────────────────────────────────────────
          OutlinedButton(
            onPressed: () => showDialog(
              context: context,
              builder: (ctx) => CustomAlertDialog(
                title: 'Subdivisão',
                contentHeight: 400,
                content: CustomImageListWheelScrollViewWidget(
                  controller: _subdivisionController,
                  onSelectedItemChanged: (index) {
                    notifier.setSubdivision(
                      AppMusicalSignatures.kAppSubdivisionMusicalSignature[index],
                    );
                  },
                  items: kSubdivisionNoteIcons.map(musicalNoteIconString).toList(),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: Text(
                      'Fechar',
                      style: AppTextStyles.regularTextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius),
              ),
              side: BorderSide(
                color: Theme.of(context).colorScheme.onPrimary,
                width: AppDimens.defaultBorderWidth,
              ),
              minimumSize: Size(buttonSize * 1.4, buttonSize),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: SvgPicture.asset(
              musicalNoteIconString(kSubdivisionNoteIcons[currentSubdivisionIndex]),
              width: buttonSize * 0.6,
              height: buttonSize * 0.6,
              colorFilter: ColorFilter.mode(
                Theme.of(context).colorScheme.onPrimary,
                BlendMode.srcIn,
              ),
            ),
          ),
        ],
      ),
    );
  }
}