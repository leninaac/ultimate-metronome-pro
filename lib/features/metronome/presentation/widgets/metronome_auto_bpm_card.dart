import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_dimens.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/metronome_constants.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';

class MetronomeAutoBpmCard extends ConsumerWidget {
  const MetronomeAutoBpmCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metronome = ref.watch(metronomeNotifierProvider);
    final notifier = ref.read(metronomeNotifierProvider.notifier);
    final enabled = metronome.enableBpmChange;
    final colors = AppThemeColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: enabled ? colors.cardExpanded : colors.card,
        borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius),
        border: Border.all(
          color: enabled ? colors.borderAccent : colors.border,
          width: AppDimens.thinBorderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ───────────────────────────────────────────────────────
          Container(
            color: enabled ? colors.cardExpandedHeader : Colors.transparent,
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.medium(context),
              vertical: AppSpacing.small(context),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppStringsPortuguese.autoBpm,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStringsPortuguese.autoBpmSubtitle,
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.accent.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => notifier.configureBpmChange(enabled: !enabled),
                  child: _AutoBpmToggle(enabled: enabled),
                ),
              ],
            ),
          ),

          // ── Expanded content ──────────────────────────────────────────────
          if (enabled) ...[
            Divider(color: colors.borderAccent, height: 1, thickness: 1),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.medium(context),
                vertical: AppSpacing.small(context),
              ),
              child: Column(
                children: [
                  // Compassos antes da mudança
                  _AutoBpmSliderRow(
                    label: AppStringsPortuguese.measuresToChange,
                    value: metronome.measuresToChange.toDouble(),
                    min: MetronomeConstants.minMeasuresToChange,
                    max: MetronomeConstants.maxMeasuresToChange,
                    displayValue: metronome.measuresToChange.toString(),
                    scaleMin:
                        MetronomeConstants.minMeasuresToChange
                            .toInt()
                            .toString(),
                    scaleMid:
                        (MetronomeConstants.maxMeasuresToChange ~/ 2)
                            .toString(),
                    scaleMax:
                        MetronomeConstants.maxMeasuresToChange
                            .toInt()
                            .toString(),
                    onChanged:
                        (v) => notifier.configureBpmChange(
                          enabled: enabled,
                          measuresToChange: v.round(),
                        ),
                  ),

                  Divider(
                    color: colors.borderAccent,
                    height: AppSpacing.medium(context),
                    thickness: 1,
                  ),

                  // Incremento de BPM
                  _AutoBpmSliderRow(
                    label: AppStringsPortuguese.bpmIncrement,
                    value: metronome.bpmChangeValue.clamp(
                      1.0,
                      MetronomeConstants.maxBpmChangeValue,
                    ),
                    min: 1.0,
                    max: MetronomeConstants.maxBpmChangeValue,
                    displayValue: metronome.bpmChangeValue.toStringAsFixed(0),
                    scaleMin: '1',
                    scaleMid:
                        (MetronomeConstants.maxBpmChangeValue ~/ 2).toString(),
                    scaleMax:
                        MetronomeConstants.maxBpmChangeValue.toInt().toString(),
                    onChanged:
                        (v) => notifier.configureBpmChange(
                          enabled: enabled,
                          bpmChangeValue: v,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Toggle ────────────────────────────────────────────────────────────────────

class _AutoBpmToggle extends StatelessWidget {
  const _AutoBpmToggle({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 36,
      height: 20,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: enabled ? colors.toggleActive : colors.toggleInactive,
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 200),
        alignment: enabled ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Container(
            width: 14,
            height: 14,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Slider Row ────────────────────────────────────────────────────────────────

class _AutoBpmSliderRow extends StatelessWidget {
  const _AutoBpmSliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.displayValue,
    required this.scaleMin,
    required this.scaleMid,
    required this.scaleMax,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String displayValue;
  final String scaleMin;
  final String scaleMid;
  final String scaleMax;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label + value badge
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(color: colors.accent),
            ),
            Container(
              width: 36,
              height: 22,
              decoration: BoxDecoration(
                color: colors.inputField,
                borderRadius: BorderRadius.circular(
                  AppDimens.cardBorderRadius / 2,
                ),
                border: Border.all(
                  color: colors.borderAccent,
                  width: AppDimens.thinBorderWidth,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                displayValue,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        // Slider
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChanged: onChanged,
        ),

        // Scale labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              scaleMin,
              style: textTheme.labelSmall?.copyWith(color: colors.textInactive),
            ),
            Text(
              scaleMid,
              style: textTheme.labelSmall?.copyWith(color: colors.textInactive),
            ),
            Text(
              scaleMax,
              style: textTheme.labelSmall?.copyWith(color: colors.textInactive),
            ),
          ],
        ),
      ],
    );
  }
}
