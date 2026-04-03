// lib/features/presenter/widgets/styles/app_text_styles.dart
//
// DEPRECATED — this file will be removed after widget migration is complete.
// New code should use Theme.of(context).textTheme directly.
//
// ignore_for_file: deprecated_member_use_from_same_package
import 'package:flutter/material.dart';
import '../../../../design_system/typography/app_font_names.dart';
import '../../../../design_system/typography/app_font_sizes.dart';

@Deprecated('Use Theme.of(context).textTheme instead')
class AppTextStyles {
  AppTextStyles._();

  @Deprecated('Use Theme.of(context).textTheme.bodyMedium')
  static TextStyle appBarTitleTextStyle({required Color color}) {
    return TextStyle(
      fontFamily: AppFonts.montserratFont,
      fontWeight: FontWeight.w600,
      fontSize: AppFontSizes.bodyMedium,
      color: color,
    );
  }

  @Deprecated('Use Theme.of(context).textTheme.displaySmall')
  static TextStyle titleTextStyle({required Color color}) {
    return TextStyle(
      fontFamily: AppFonts.montserratFont,
      fontWeight: FontWeight.w600,
      fontSize: AppFontSizes.displaySmall,
      color: color,
    );
  }

  @Deprecated('Use Theme.of(context).textTheme.headlineMedium')
  static TextStyle subTitleTextStyle({required Color color}) {
    return TextStyle(
      fontFamily: AppFonts.montserratFont,
      fontWeight: FontWeight.w600,
      fontSize: AppFontSizes.headlineMedium,
      color: color,
    );
  }

  @Deprecated('Use Theme.of(context).textTheme.bodyMedium')
  static TextStyle regularTextStyle({required Color color}) {
    return TextStyle(
      fontFamily: AppFonts.montserratFont,
      fontWeight: FontWeight.w600,
      fontSize: AppFontSizes.bodyMedium,
      color: color,
    );
  }

  @Deprecated('Use Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: size)')
  static TextStyle regularTextStyleSizeCustomized({
    required Color color,
    required double size,
  }) {
    return TextStyle(
      fontFamily: AppFonts.montserratFont,
      fontWeight: FontWeight.w600,
      fontSize: size,
      color: color,
    );
  }
}
