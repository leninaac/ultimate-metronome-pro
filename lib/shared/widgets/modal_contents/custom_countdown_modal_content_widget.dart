import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/core/utils/duration_extension.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/timer/presentation/providers/timer_notifier.dart';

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
    final notifier = ref.read(timerNotifierProvider.notifier);
    final isRunning = timer.isCountdown && timer.isRunning;
    final colors = AppThemeColors.of(context);
    final accent = colors.accent;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    final border = colors.border;

    final displayDuration = isRunning
        ? timer.remaining
        : Duration(hours: _hours, minutes: _minutes, seconds: _seconds);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.medium(context),
        AppSpacing.medium(context),
        AppSpacing.medium(context),
        AppSpacing.large(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ──────────────────────────────────────────────────────────
          Text(
            AppStringsPortuguese.countdownTitle,
            style: TextStyle(
              color: accent,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            AppStringsPortuguese.dragToClose,
            style: TextStyle(color: accent.withValues(alpha: 0.35), fontSize: 9),
          ),
          SizedBox(height: AppSpacing.small(context)),
          Divider(color: border, height: 1, thickness: 1),
          SizedBox(height: AppSpacing.medium(context)),

          // ── Timer preview ────────────────────────────────────────────────────
          Text(
            displayDuration.toCounterString(),
            style: TextStyle(
              color: accent,
              fontSize: 36,
              fontWeight: FontWeight.w300,
              letterSpacing: 2,
            ),
          ),

          SizedBox(height: AppSpacing.medium(context)),

          // ── Pickers ──────────────────────────────────────────────────────────
          if (!isRunning)
            SizedBox(
              height: 150,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildPicker(
                    context: context,
                    label: AppStringsPortuguese.hours,
                    itemCount: 24,
                    initialValue: _hours,
                    accent: accent,
                    valueColor: onPrimary,
                    onSelectedItemChanged: (v) {
                      setState(() => _hours = v);
                      _updateTarget();
                    },
                  ),
                  _buildPicker(
                    context: context,
                    label: AppStringsPortuguese.minutes,
                    itemCount: 60,
                    initialValue: _minutes,
                    accent: accent,
                    valueColor: onPrimary,
                    onSelectedItemChanged: (v) {
                      setState(() => _minutes = v);
                      _updateTarget();
                    },
                  ),
                  _buildPicker(
                    context: context,
                    label: AppStringsPortuguese.seconds,
                    itemCount: 60,
                    initialValue: _seconds,
                    accent: accent,
                    valueColor: onPrimary,
                    onSelectedItemChanged: (v) {
                      setState(() => _seconds = v);
                      _updateTarget();
                    },
                  ),
                ],
              ),
            ),

          // ── Hint ────────────────────────────────────────────────────────────
          if (!isRunning) ...[
            const SizedBox(height: 4),
            Text(
              AppStringsPortuguese.swipeToAdjust,
              style: TextStyle(
                color: accent.withValues(alpha: 0.35),
                fontSize: 9,
              ),
            ),
          ],

          SizedBox(height: AppSpacing.large(context)),

          // ── Control buttons ──────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CircularButton(
                icon: isRunning ? Icons.pause : Icons.play_arrow,
                label: isRunning ? AppStringsPortuguese.pause : AppStringsPortuguese.start,
                color: onPrimary,
                onTap: () {
                  if (isRunning) {
                    notifier.pauseCountdown();
                  } else {
                    notifier.startCountdown(Duration.zero);
                    Navigator.pop(context);
                  }
                },
              ),
              SizedBox(width: AppSpacing.large(context)),
              _CircularButton(
                icon: Icons.stop,
                label: AppStringsPortuguese.stop,
                color: onPrimary.withValues(alpha: 0.6),
                onTap: notifier.resetCountdown,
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
    required Color accent,
    required Color valueColor,
    required ValueChanged<int> onSelectedItemChanged,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: accent.withValues(alpha: 0.5),
            fontSize: 11,
          ),
        ),
        SizedBox(
          width: 80,
          height: 120,
          child: CupertinoPicker(
            scrollController: FixedExtentScrollController(initialItem: initialValue),
            itemExtent: 32,
            onSelectedItemChanged: onSelectedItemChanged,
            children: List.generate(itemCount, (index) {
              return Center(
                child: Text(
                  index.toString().padLeft(2, '0'),
                  style: TextStyle(
                    color: valueColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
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

class _CircularButton extends StatelessWidget {
  const _CircularButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 1.5),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color.withValues(alpha: 0.5),
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}