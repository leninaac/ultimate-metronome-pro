import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_dimens.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';

/// BPM control card — slider + ±5 buttons.
///
/// Display range: 40–220 BPM (visual subset of the full domain range).
class MetronomeBpmControlCard extends ConsumerWidget {
  const MetronomeBpmControlCard({super.key});

  static const double _minBpm = 40;
  static const double _maxBpm = 220;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metronome = ref.watch(metronomeNotifierProvider);
    final notifier = ref.read(metronomeNotifierProvider.notifier);
    final colors = AppThemeColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final bpm = metronome.bpm.clamp(_minBpm, _maxBpm);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.medium(context),
        vertical: AppSpacing.small(context),
      ),
      decoration: BoxDecoration(
        color: colors.cardExpanded,
        borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius),
        border: Border.all(
          color: colors.borderAccent,
          width: AppDimens.thinBorderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Section label
          Text(
            AppStringsPortuguese.bpmControl,
            style: textTheme.bodySmall?.copyWith(
              color: colors.accent,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppSpacing.small(context)),

          // ±5 buttons + slider
          Row(
            children: [
              _BpmStepButton(
                label: AppStringsPortuguese.decrementBpm,
                onPressed:
                    () => notifier.setBpm((bpm - 5).clamp(_minBpm, _maxBpm)),
              ),
              SizedBox(width: AppSpacing.small(context)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Range labels
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_minBpm.toInt()}',
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.textInactive,
                          ),
                        ),
                        Text(
                          '${_maxBpm.toInt()}',
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.textInactive,
                          ),
                        ),
                      ],
                    ),
                    // Slider
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3,
                        activeTrackColor: colors.sliderTrackActive,
                        inactiveTrackColor: colors.sliderTrackInactive,
                        thumbColor: colors.accent,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 8,
                        ),
                        overlayColor: colors.accent.withValues(alpha: 0.15),
                        overlayShape: const RoundSliderOverlayShape(
                          overlayRadius: 16,
                        ),
                      ),
                      child: Slider(
                        value: bpm,
                        min: _minBpm,
                        max: _maxBpm,
                        onChanged: (value) => notifier.setBpm(value),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.small(context)),
              _BpmStepButton(
                label: AppStringsPortuguese.incrementBpm,
                onPressed:
                    () => notifier.setBpm((bpm + 5).clamp(_minBpm, _maxBpm)),
              ),
            ],
          ),

          SizedBox(height: AppSpacing.extraSmall(context)),

          // Gesture hint
          Center(
            child: Text(
              AppStringsPortuguese.bpmSliderHint,
              style: textTheme.labelSmall?.copyWith(color: colors.textInactive),
            ),
          ),
        ],
      ),
    );
  }
}

// ── ±5 circular step button ───────────────────────────────────────────────────

class _BpmStepButton extends StatelessWidget {
  const _BpmStepButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: colors.accent,
            width: AppDimens.thinBorderWidth,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: textTheme.labelSmall?.copyWith(color: colors.accent),
          ),
        ),
      ),
    );
  }
}
