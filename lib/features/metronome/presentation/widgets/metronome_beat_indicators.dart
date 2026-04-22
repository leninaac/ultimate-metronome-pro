import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_colors.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';

/// Row of beat indicator circles matching the SVG design.
/// Beat 1 (downbeat) shows a filled inner circle; remaining beats are hollow.
class MetronomeBeatIndicators extends ConsumerWidget {
  const MetronomeBeatIndicators({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metronome = ref.watch(metronomeNotifierProvider);
    final numerator = metronome.numerator;
    final currentBeat = metronome.currentBeat; // -1 when stopped

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label "BEAT  4/4"
        Text(
          'BEAT  $numerator/${metronome.denominator}',
          style: const TextStyle(
            color: AppColors.neonCyan,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        // Beat circles
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(numerator, (index) {
            final beat = index + 1;
            final isActive = currentBeat == beat;
            final isDownbeat = beat == 1;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: _BeatCircle(
                isActive: isActive,
                isDownbeat: isDownbeat,
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _BeatCircle extends StatelessWidget {
  const _BeatCircle({required this.isActive, required this.isDownbeat});

  final bool isActive;
  final bool isDownbeat;

  @override
  Widget build(BuildContext context) {
    const outerRadius = 18.0;
    const innerRadius = 12.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 80),
      width: outerRadius * 2,
      height: outerRadius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.neonCyan.withValues(alpha: isActive ? 1.0 : 0.5),
          width: isActive ? 2.0 : 1.5,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: AppColors.neonCyan.withValues(alpha: 0.35),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          width: innerRadius * 2,
          height: innerRadius * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive
                ? AppColors.neonCyan.withValues(alpha: 0.9)
                : Colors.transparent,
          ),
        ),
      ),
    );
  }
}
