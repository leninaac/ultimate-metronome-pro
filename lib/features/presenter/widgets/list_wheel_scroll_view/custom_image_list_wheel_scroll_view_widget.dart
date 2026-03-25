import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomImageListWheelScrollViewWidget extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: 72,
      physics: const FixedExtentScrollPhysics(),
      diameterRatio: 2.5,
      onSelectedItemChanged: (index) => onSelectedItemChanged(index),
      childDelegate: ListWheelChildBuilderDelegate(
        builder: (context, index) {
          if (index < items.length) {
            return Center(
              child: SvgPicture.asset(
                items[index],
                width: 56,
                height: 56,
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
            );
          }
          return null;
        },
        childCount: items.length,
      ),
    );
  }
}
