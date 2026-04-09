import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/core/utils/duration_extension.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/timer/presentation/providers/timer_notifier.dart';

class CustomStopwatchModalContentWidget extends ConsumerStatefulWidget {
  const CustomStopwatchModalContentWidget({super.key});

  @override
  ConsumerState<CustomStopwatchModalContentWidget> createState() =>
      _CustomStopwatchModalContentWidgetState();
}

class _CustomStopwatchModalContentWidgetState
    extends ConsumerState<CustomStopwatchModalContentWidget> {
  Duration? _lastLap;
  Duration _lapMark = Duration.zero;

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(timerNotifierProvider);
    final notifier = ref.read(timerNotifierProvider.notifier);
    final elapsed = timer.elapsed;
    final isRunning = timer.isStopwatch && timer.isRunning;
    final colors = AppThemeColors.of(context);
    final accent = colors.accent;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    final border = colors.border;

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
            AppStringsPortuguese.stopwatch,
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

          // ── Timer display ────────────────────────────────────────────────────
          Text(
            elapsed.toCounterString(),
            style: TextStyle(
              color: accent,
              fontSize: 40,
              fontWeight: FontWeight.w300,
              letterSpacing: 2,
            ),
          ),

          // ── Lap badge ────────────────────────────────────────────────────────
          if (_lastLap != null) ...[
            SizedBox(height: AppSpacing.small(context)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                '${AppStringsPortuguese.previousLap}${_lastLap!.toCounterString()}',
                style: TextStyle(
                  color: accent.withValues(alpha: 0.7),
                  fontSize: 10,
                ),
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
                    notifier.pauseStopwatch();
                  } else {
                    notifier.startStopwatch();
                    Navigator.pop(context);
                  }
                },
              ),
              SizedBox(width: AppSpacing.large(context)),
              _CircularButton(
                icon: Icons.stop,
                label: AppStringsPortuguese.stop,
                color: onPrimary.withValues(alpha: 0.7),
                onTap: () {
                  notifier.resetStopwatch();
                  setState(() {
                    _lastLap = null;
                    _lapMark = Duration.zero;
                  });
                },
              ),
              SizedBox(width: AppSpacing.large(context)),
              _CircularButton(
                icon: Icons.flag_outlined,
                label: AppStringsPortuguese.lap,
                color: onPrimary.withValues(alpha: 0.6),
                onTap: () {
                  final current = ref.read(timerNotifierProvider).elapsed;
                  setState(() {
                    _lastLap = current - _lapMark;
                    _lapMark = current;
                  });
                },
              ),
            ],
          ),
        ],
      ),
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
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 1.5),
            ),
            child: Icon(icon, color: color, size: 22),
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