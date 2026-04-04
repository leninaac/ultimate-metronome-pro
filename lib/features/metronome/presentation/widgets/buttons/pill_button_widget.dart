import 'package:flutter/material.dart';

import '../../../../../design_system/colors/app_colors.dart';
import '../../../../../design_system/dimens/app_spacing.dart';

class PillButtonWidget extends StatelessWidget {
  const PillButtonWidget({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 28,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.medium(context)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.neonCyan.withValues(alpha: 0.6),
            width: 1,
          ),
        ),
        child: Center(child: child),
      ),
    );
  }
}
