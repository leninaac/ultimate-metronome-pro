import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';

class CustomImageListWheelScrollViewWidget extends StatefulWidget {
  final FixedExtentScrollController controller;
  final List<String> items;
  final Function(int) onSelectedItemChanged;

  const CustomImageListWheelScrollViewWidget({
    super.key,
    required this.controller,
    required this.onSelectedItemChanged,
    required this.items,
  });

  @override
  State<CustomImageListWheelScrollViewWidget> createState() =>
      _CustomImageListWheelScrollViewWidgetState();
}

class _CustomImageListWheelScrollViewWidgetState
    extends State<CustomImageListWheelScrollViewWidget> {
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
        // Overlay de seleção — replica o estilo do CupertinoPicker
        Center(
          child: IgnorePointer(
            child: Container(
              width: 80,
              height: _itemExtent,
              decoration: BoxDecoration(
                color: AppThemeColors.of(context).accent.withValues(alpha: 0.12),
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
              if (index < 0 || index >= widget.items.length) return null;
              final isSelected = index == _selectedIndex;
              return Center(
                child: SvgPicture.asset(
                  widget.items[index],
                  width: 48,
                  height: 48,
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).colorScheme.onPrimary.withValues(alpha: isSelected ? 1.0 : 0.3),
                    BlendMode.srcIn,
                  ),
                ),
              );
            },
            childCount: widget.items.length,
          ),
        ),
      ],
    );
  }
}
