import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/core/utils/duration_extension.dart';
import 'package:ultimate_metronome_pro/design_system/typography/app_font_names.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/alert_dialogs/custom_alert_dialog_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/bottom_sheet/custom_bottom_sheet_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/menus/custom_menu_dropdown_button_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_countdown_modal_content_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_stopwatch_modal_content_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/tabbars/custom_tab_bar_widget.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/timer/presentation/providers/timer_notifier.dart';

class MetronomeBottomRow extends ConsumerWidget {
  const MetronomeBottomRow({
    super.key,
    required this.screenWidth,
    required this.screenHeight,
  });

  final double screenWidth;
  final double screenHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(timerNotifierProvider);
    final timerNotifier = ref.read(timerNotifierProvider.notifier);

    final paddingHorizontal = screenWidth * 0.08;
    final paddingVertical = screenHeight * 0.02;

    final isCountdownRunning = timer.isCountdown && timer.isRunning;
    final isStopwatchRunning = timer.isStopwatch && timer.isRunning;

    return Padding(
      padding: EdgeInsets.only(
        top: paddingVertical,
        left: paddingHorizontal,
        right: paddingHorizontal,
        bottom: paddingVertical,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ── Timer bottom sheet button ────────────────────────────────
          IconButton(
            icon: Icon(
              Icons.timer_outlined,
              color: Colors.white,
              size: screenWidth * 0.1,
            ),
            onPressed: () => showModalBottomSheet(
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              context: context,
              builder: (_) => CustomBottomSheetWidget(
                content: CustomTabBarWidget(
                  title: AppStringsPortuguese.stopwatch,
                  tabLength: 2,
                  firstTabTitle: AppStringsPortuguese.stopwatch,
                  secondTabTitle: AppStringsPortuguese.timer,
                  firstTabContent: const CustomStopwatchModalContentWidget(),
                  secondTabContent: const CustomCountdownModalContentWidget(),
                ),
              ),
            ),
          ),

          // ── BPM change dropdown menu ─────────────────────────────────
          _BpmChangeMenu(context: context),

          // ── Timer status display + quick controls ────────────────────
          Row(
            children: [
              Text(
                isCountdownRunning
                    ? timer.remaining.toCounterString()
                    : isStopwatchRunning
                        ? timer.elapsed.toCounterString()
                        : '00:00:00',
                style: TextStyle(
                  fontFamily: AppFonts.modernSansFont,
                  fontSize: screenWidth * 0.07,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: paddingHorizontal / 2),
              IconButton(
                icon: Icon(
                  isCountdownRunning ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                  size: screenWidth * 0.1,
                ),
                onPressed: () {
                  if (!isCountdownRunning) {
                    // SessionCoordinator inicia o metrônomo automaticamente.
                    timerNotifier.startCountdown(Duration.zero);
                  } else {
                    // SessionCoordinator para o metrônomo automaticamente.
                    timerNotifier.pauseCountdown();
                  }
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.stop,
                  color: Colors.white,
                  size: screenWidth * 0.1,
                ),
                onPressed: timerNotifier.resetCountdown,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── BPM change menu — widget privado ────────────────────────────────────────

class _BpmChangeMenu extends ConsumerWidget {
  const _BpmChangeMenu({required this.context});

  final BuildContext context;

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    return CustomMenuDropdownButtonWidget(
      menuItems: [
        Padding(
          padding: const EdgeInsets.all(5),
          child: Column(
            children: [
              const Text(AppStringsPortuguese.toggleBpm),
              const Divider(),
              MenuItemButton(
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const _BpmChangeByMeasureDialog(),
                ),
                child: const Text(AppStringsPortuguese.byMeasure),
              ),
              MenuItemButton(
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => CustomAlertDialog(
                    title: AppStringsPortuguese.byTime,
                    content: Column(
                      children: const [
                        Row(
                          children: [
                            Text(AppStringsPortuguese.changeBpmAfterSeconds),
                          ],
                        ),
                      ],
                    ),
                    actions: const [],
                  ),
                ),
                child: const Text(AppStringsPortuguese.byTime),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── BPM change by measure dialog — widget privado ───────────────────────────

class _BpmChangeByMeasureDialog extends ConsumerWidget {
  const _BpmChangeByMeasureDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(metronomeNotifierProvider);
    final notifier = ref.read(metronomeNotifierProvider.notifier);

    return CustomAlertDialog(
      title: AppStringsPortuguese.byMeasure,
      content: Column(
        children: [
          const Text(AppStringsPortuguese.changeBpmAfterMeasures),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(top: 10, left: 10, right: 10),
            child: Row(
              children: [
                Text('${m.bpmChangeValue.toInt()} ${AppStringsPortuguese.bpmLabel}'),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => notifier.configureBpmChange(
                    enabled: m.enableBpmChange,
                    bpmChangeValue: m.bpmChangeValue + 1,
                  ),
                  child: const Text('+'),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => notifier.configureBpmChange(
                    enabled: m.enableBpmChange,
                    bpmChangeValue: m.bpmChangeValue - 1,
                  ),
                  child: const Text('-'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(top: 10, left: 10, right: 10),
            child: Row(
              children: [
                Text(AppStringsPortuguese.afterNMeasures(m.measuresToChange)),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => notifier.configureBpmChange(
                    enabled: m.enableBpmChange,
                    measuresToChange: m.measuresToChange + 1,
                  ),
                  child: const Text('+'),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => notifier.configureBpmChange(
                    enabled: m.enableBpmChange,
                    measuresToChange: m.measuresToChange - 1,
                  ),
                  child: const Text('-'),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: const [],
    );
  }
}
