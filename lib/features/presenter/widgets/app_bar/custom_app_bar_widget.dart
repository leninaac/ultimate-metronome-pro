import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ultimate_metronome_pro/app/router/route_names.dart';
import 'package:ultimate_metronome_pro/main/themes/theme_notifier.dart';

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
    final iconColor = Theme.of(context).colorScheme.onPrimary;

    final IconData icon;
    final String tooltipText;

    switch (themeMode) {
      case ThemeMode.light:
        icon = Icons.light_mode_outlined;
        tooltipText = 'Modo Claro (Clique para Escuro)';
        break;
      case ThemeMode.dark:
        icon = Icons.dark_mode_outlined;
        tooltipText = 'Modo Escuro (Clique para Sistema)';
        break;
      case ThemeMode.system:
        icon = Icons.settings_brightness;
        tooltipText = 'Modo Sistema (Clique para Claro)';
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
    final primaryColor = Theme.of(context).colorScheme.primary;
    final onPrimaryColor = Theme.of(context).colorScheme.onPrimary;

    switch (appBarType) {
      case AppBarType.centeredTitle:
        return AppBar(
          backgroundColor: primaryColor,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: Icon(Icons.menu, color: onPrimaryColor),
            onPressed: () => context.push(RouteNames.settings),
          ),
          title: Text(
            title,
            style: AppTextStyles.appBarTitleTextStyle(color: onPrimaryColor),
          ),
          centerTitle: true,
          actions: [_buildThemeToggle(context, ref)],
        );

      case AppBarType.centeredTitleAndBackArrow:
        return AppBar(
          backgroundColor: primaryColor,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: callback,
                child: Row(
                  children: [
                    Icon(Icons.arrow_back_ios, size: 19, color: onPrimaryColor),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTextStyles.appBarTitleTextStyle(color: onPrimaryColor),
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