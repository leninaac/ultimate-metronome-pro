import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ultimate_metronome_pro/app/router/route_names.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/design_system/themes/theme_notifier.dart';

import '../styles/app_text_styles.dart';

enum AppBarType { centeredTitle, centeredTitleAndBackArrow }

class CustomAppBarWidget extends ConsumerWidget implements PreferredSizeWidget {
  final AppBarType appBarType;
  final String title;
  final Function()? callback;

  const CustomAppBarWidget({
    super.key,
    required this.appBarType,
    required this.title,
    this.callback,
  });

  void _cycleThemeMode(WidgetRef ref, ThemeMode current) {
    final ThemeMode next;
    switch (current) {
      case ThemeMode.system:
        next = ThemeMode.light;
        break;
      case ThemeMode.light:
        next = ThemeMode.dark;
        break;
      case ThemeMode.dark:
        next = ThemeMode.system;
        break;
    }
    ref.read(themeNotifierProvider.notifier).setThemeMode(next);
  }

  Widget _buildThemeToggle(BuildContext context, WidgetRef ref) {
    final themeMode =
        ref.watch(themeNotifierProvider).valueOrNull ?? ThemeMode.system;
    final iconColor = AppThemeColors.of(context).accent;

    final IconData icon;
    final String tooltipText;

    switch (themeMode) {
      case ThemeMode.light:
        icon = Icons.light_mode_outlined;
        tooltipText = AppStringsPortuguese.themeLightTooltip;
        break;
      case ThemeMode.dark:
        icon = Icons.dark_mode_outlined;
        tooltipText = AppStringsPortuguese.themeDarkTooltip;
        break;
      case ThemeMode.system:
        icon = Icons.settings_brightness;
        tooltipText = AppStringsPortuguese.themeSystemTooltip;
        break;
    }

    return IconButton(
      icon: Icon(icon, color: iconColor),
      tooltip: tooltipText,
      onPressed: () => _cycleThemeMode(ref, themeMode),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppThemeColors.of(context);

    switch (appBarType) {
      case AppBarType.centeredTitle:
        return AppBar(
          backgroundColor: colors.surface,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: Icon(Icons.menu, color: colors.accent),
            onPressed: () => context.push(RouteNames.settings),
          ),
          title: Text(
            title,
            style: AppTextStyles.appBarTitleTextStyle(color: colors.accent),
          ),
          centerTitle: true,
          actions: [_buildThemeToggle(context, ref)],
        );

      case AppBarType.centeredTitleAndBackArrow:
        return AppBar(
          backgroundColor: colors.surface,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: callback,
                child: Icon(Icons.arrow_back_ios, size: 19, color: colors.accent),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTextStyles.appBarTitleTextStyle(color: colors.accent),
              ),
            ],
          ),
          actions: [_buildThemeToggle(context, ref)],
        );
    }
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}