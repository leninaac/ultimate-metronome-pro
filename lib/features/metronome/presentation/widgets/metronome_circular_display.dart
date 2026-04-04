import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_dimens.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/entities/metronome_state.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/timer/domain/entities/timer_state.dart';
import 'package:ultimate_metronome_pro/features/timer/presentation/providers/timer_notifier.dart';

/// The central circular BPM display with an animated progress arc,
/// BPM value, musical tempo name, time-signature and "TOCANDO" pill.
class MetronomeCircularDisplay extends ConsumerStatefulWidget {
  const MetronomeCircularDisplay({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  ConsumerState<MetronomeCircularDisplay> createState() =>
      _MetronomeCircularDisplayState();
}

class _MetronomeCircularDisplayState
    extends ConsumerState<MetronomeCircularDisplay>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  /// Progresso do arco para o modo Auto BPM.
  /// Atualizado no primeiro beat de cada compasso e resetado quando o BPM muda.
  double _autoBpmArcProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  double _computeSweepAngle(MetronomeState metro, TimerState timer) {
    const fullCircle = 2 * math.pi;

    if (timer.isCountdown &&
        timer.isRunning &&
        timer.countdownTarget > Duration.zero) {
      final elapsed = timer.countdownTarget - timer.remaining;
      final progress =
          (elapsed.inMilliseconds / timer.countdownTarget.inMilliseconds)
              .clamp(0.0, 1.0);
      return progress * fullCircle;
    }

    if (timer.isStopwatch && timer.isRunning) {
      const cycleMs = 60000;
      final progress = (timer.elapsed.inMilliseconds % cycleMs) / cycleMs;
      return progress * fullCircle;
    }

    if (metro.enableBpmChange && metro.isRunning) {
      return _autoBpmArcProgress * fullCircle;
    }

    return 0.0;
  }

  void _doPulse() {
    _pulseController
      ..reset()
      ..forward().then((_) => _pulseController.reverse());
  }

  @override
  Widget build(BuildContext context) {
    final metronome = ref.watch(metronomeNotifierProvider);
    final timer = ref.watch(timerNotifierProvider);
    final colors = AppThemeColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    final bpm = metronome.bpm;
    final timeSignature = metronome.timeSignature;
    final tempoLabel = metronome.musicalTempo.label;
    final isRunning = metronome.isRunning;

    ref.listen(metronomeNotifierProvider, (prev, next) {
      if (prev == null) return;

      // Pulso visual a cada beat
      if (prev.currentBeat != next.currentBeat && next.isRunning) {
        _doPulse();
      }

      if (!next.enableBpmChange || !next.isRunning) return;

      // BPM mudou → resetar arco
      if (prev.bpm != next.bpm) {
        setState(() => _autoBpmArcProgress = 0.0);
        return;
      }

      // Primeiro beat de um novo compasso → avançar arco
      if (next.currentBeat == 1 &&
          prev.currentBeat != 1 &&
          next.measuresToChange > 0) {
        setState(() {
          _autoBpmArcProgress =
              ((next.currentMeasureCount + 1) / next.measuresToChange)
                  .clamp(0.0, 1.0);
        });
      }
    });

    final sweepAngle = _computeSweepAngle(metronome, timer);

    return GestureDetector(
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _pulseAnimation,
        child: SizedBox(
          width: 220,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Track ring + animated arc
              CustomPaint(
                size: const Size(220, 220),
                painter: _CircularProgressPainter(
                  sweepAngle: sweepAngle,
                  trackColor: colors.sliderTrackInactive,
                  arcColor: colors.accent,
                ),
              ),

              // Inner filled circle
              Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.surface,
                  border: Border.all(
                    color: colors.accent,
                    width: AppDimens.defaultBorderWidth,
                  ),
                ),
              ),

              // BPM + labels
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    bpm.toInt().toString(),
                    style: textTheme.headlineMedium?.copyWith(
                      color: colors.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    AppStringsPortuguese.bpmLabel,
                    style: textTheme.bodySmall?.copyWith(color: colors.accent),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tempoLabel,
                    style: textTheme.labelSmall?.copyWith(color: colors.accent),
                  ),
                  Text(
                    timeSignature.replaceAll('/', ' / '),
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.accent.withValues(alpha: 0.5),
                    ),
                  ),
                  SizedBox(height: AppSpacing.small(context)),
                  AnimatedOpacity(
                    opacity: isRunning ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: const _TocandoPill(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── "TOCANDO" status pill ─────────────────────────────────────────────────────

class _TocandoPill extends StatefulWidget {
  const _TocandoPill();

  @override
  State<_TocandoPill> createState() => _TocandoPillState();
}

class _TocandoPillState extends State<_TocandoPill>
    with SingleTickerProviderStateMixin {
  late AnimationController _dotController;

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _dotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.small(context) + 2,
        vertical: AppSpacing.extraSmall(context) / 2,
      ),
      decoration: BoxDecoration(
        color: colors.accent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius / 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _dotController,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: colors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SizedBox(width: AppSpacing.extraSmall(context)),
          Text(
            AppStringsPortuguese.playing,
            style: textTheme.labelSmall?.copyWith(color: colors.accent),
          ),
        ],
      ),
    );
  }
}

// ── Circular progress arc painter ────────────────────────────────────────────

class _CircularProgressPainter extends CustomPainter {
  const _CircularProgressPainter({
    required this.sweepAngle,
    required this.trackColor,
    required this.arcColor,
  });

  final double sweepAngle;
  final Color trackColor;
  final Color arcColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (sweepAngle > 0) {
      final arcPaint = Paint()
        ..color = arcColor
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, arcPaint);
    }
  }

  @override
  bool shouldRepaint(_CircularProgressPainter old) =>
      old.sweepAngle != sweepAngle ||
      old.trackColor != trackColor ||
      old.arcColor != arcColor;
}