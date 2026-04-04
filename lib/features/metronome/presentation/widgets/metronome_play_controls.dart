import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_colors.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';

/// Play / Stop button and TAP TEMPO button — central action row.
///
/// SVG reference:
///   - Circle border button with a play triangle (cx=340, cy=430, r=26)
///   - TAP rounded rect to the right (x=390, y=416, w=70, h=28, rx=14)
class MetronomePlayControls extends ConsumerWidget {
  const MetronomePlayControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metronome = ref.watch(metronomeNotifierProvider);
    final notifier = ref.read(metronomeNotifierProvider.notifier);
    final isRunning = metronome.isRunning;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Play / Stop button
        GestureDetector(
          onTap: isRunning ? notifier.stop : notifier.start,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isRunning
                  ? AppColors.neonCyan.withValues(alpha: 0.15)
                  : Colors.transparent,
              border: Border.all(
                color: AppColors.neonCyan,
                width: 1.5,
              ),
              boxShadow: isRunning
                  ? [
                      BoxShadow(
                        color: AppColors.neonCyan.withValues(alpha: 0.3),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: isRunning
                    ? const Icon(
                        Icons.stop_rounded,
                        key: ValueKey('stop'),
                        color: AppColors.neonCyan,
                        size: 28,
                      )
                    : Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          key: ValueKey('play'),
                          color: AppColors.neonCyan,
                          size: 28,
                        ),
                      ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 24),

        // TAP TEMPO button
        _TapTempoButton(),
      ],
    );
  }
}

// ── Tap Tempo Button ─────────────────────────────────────────────────────────

class _TapTempoButton extends ConsumerStatefulWidget {
  @override
  ConsumerState<_TapTempoButton> createState() => _TapTempoButtonState();
}

class _TapTempoButtonState extends ConsumerState<_TapTempoButton> {
  final List<DateTime> _taps = [];

  void _onTap() {
    final now = DateTime.now();
    _taps.add(now);

    // Keep only taps within the last 3 seconds
    _taps.removeWhere(
      (t) => now.difference(t).inMilliseconds > 3000,
    );

    if (_taps.length >= 2) {
      // Calculate average interval between taps
      double totalMs = 0;
      for (int i = 1; i < _taps.length; i++) {
        totalMs += _taps[i].difference(_taps[i - 1]).inMilliseconds;
      }
      final avgMs = totalMs / (_taps.length - 1);
      final bpm = (60000 / avgMs).clamp(40.0, 220.0);
      ref.read(metronomeNotifierProvider.notifier).setBpm(bpm);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      child: Container(
        width: 70,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.neonCyan.withValues(alpha: 0.6),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            'TAP',
            style: TextStyle(
              color: AppColors.neonCyan.withValues(alpha: 0.8),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
