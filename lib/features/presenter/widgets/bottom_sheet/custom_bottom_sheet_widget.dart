import 'package:flutter/material.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';

class CustomBottomSheetWidget extends StatelessWidget {
  final Widget content;

  const CustomBottomSheetWidget({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final colors = AppThemeColors.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: colors.dragHandle,
                borderRadius: BorderRadius.circular(2.5),
              ),
            ),
            content,
          ],
        ),
      ),
    );
  }
}