import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/metronome_constants.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';

class CustomBpmModalContentWidget extends ConsumerStatefulWidget {
  const CustomBpmModalContentWidget({super.key});

  @override
  ConsumerState<CustomBpmModalContentWidget> createState() =>
      _CustomBpmModalContentWidgetState();
}

class _CustomBpmModalContentWidgetState
    extends ConsumerState<CustomBpmModalContentWidget> {
  static const int _minBpm = MetronomeConstants.minBpmPicker;
  static const int _maxBpm = MetronomeConstants.maxBpmPicker;
  static const int _bpmRange = _maxBpm - _minBpm + 1;

  late FixedExtentScrollController _controller;
  late int _selectedBpm;

  @override
  void initState() {
    super.initState();
    _selectedBpm =
        ref.read(metronomeNotifierProvider).bpm.round().clamp(_minBpm, _maxBpm);
    _controller =
        FixedExtentScrollController(initialItem: _selectedBpm - _minBpm);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppThemeColors.of(context).accent;
    final border = AppThemeColors.of(context).border;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    final notifier = ref.read(metronomeNotifierProvider.notifier);

    return Padding(
      padding: EdgeInsets.all(AppSpacing.medium(context)),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header ──────────────────────────────────────────────────────
            Text(
              AppStringsPortuguese.bpmLabel,
              style: TextStyle(
                color: accent,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: AppSpacing.small(context)),
            Divider(color: border, height: 1, thickness: 1),
            SizedBox(height: AppSpacing.medium(context)),

            // ── BPM preview ─────────────────────────────────────────────────
            Text(
              '$_selectedBpm',
              style: TextStyle(
                color: accent,
                fontSize: 40,
                fontWeight: FontWeight.w300,
                letterSpacing: 2,
              ),
            ),

            SizedBox(height: AppSpacing.medium(context)),

            // ── Wheel picker ─────────────────────────────────────────────────
            SizedBox(
              height: 216,
              child: _BpmWheelPicker(
                controller: _controller,
                bpmRange: _bpmRange,
                minBpm: _minBpm,
                onPrimary: onPrimary,
                accent: accent,
                onSelectedItemChanged: (index) {
                  final bpm = index + _minBpm;
                  setState(() => _selectedBpm = bpm);
                  notifier.setBpm(bpm.toDouble());
                },
              ),
            ),

            SizedBox(height: AppSpacing.medium(context)),

            // ── Save button ──────────────────────────────────────────────────
            SizedBox(
              width: double.maxFinite,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  AppStringsPortuguese.save,
                  style: TextStyle(color: onPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Wheel picker ──────────────────────────────────────────────────────────────

class _BpmWheelPicker extends StatefulWidget {
  const _BpmWheelPicker({
    required this.controller,
    required this.bpmRange,
    required this.minBpm,
    required this.onPrimary,
    required this.accent,
    required this.onSelectedItemChanged,
  });

  final FixedExtentScrollController controller;
  final int bpmRange;
  final int minBpm;
  final Color onPrimary;
  final Color accent;
  final ValueChanged<int> onSelectedItemChanged;

  @override
  State<_BpmWheelPicker> createState() => _BpmWheelPickerState();
}

class _BpmWheelPickerState extends State<_BpmWheelPicker> {
  static const double _itemExtent = 72;

  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.controller.initialItem;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Selection overlay
        Center(
          child: IgnorePointer(
            child: Container(
              width: 80,
              height: _itemExtent,
              decoration: BoxDecoration(
                color: widget.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),

        ListWheelScrollView.useDelegate(
          controller: widget.controller,
          itemExtent: _itemExtent,
          physics: const FixedExtentScrollPhysics(),
          diameterRatio: 2.5,
          onSelectedItemChanged: (index) {
            setState(() => _selectedIndex = index);
            widget.onSelectedItemChanged(index);
          },
          childDelegate: ListWheelChildBuilderDelegate(
            builder: (context, index) {
              if (index < 0 || index >= widget.bpmRange) return null;
              final isSelected = index == _selectedIndex;
              return Center(
                child: Text(
                  '${index + widget.minBpm}',
                  style: TextStyle(
                    color: widget.onPrimary.withValues(
                      alpha: isSelected ? 1.0 : 0.3,
                    ),
                    fontSize: isSelected ? 28 : 20,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w300,
                  ),
                ),
              );
            },
            childCount: widget.bpmRange,
          ),
        ),
      ],
    );
  }
}