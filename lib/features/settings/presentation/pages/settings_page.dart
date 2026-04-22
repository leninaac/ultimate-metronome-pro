import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ultimate_metronome_pro/features/metronome/domain/constants/app_audios.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/shared/widgets/app_bar/custom_app_bar_widget.dart';
import 'package:ultimate_metronome_pro/shared/widgets/background/app_background_widget.dart';
import 'package:ultimate_metronome_pro/design_system/themes/theme_notifier.dart';

import '../../../../design_system/dimens/app_spacing.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  static const _privacyPolicyUrl =
      'https://ultimate-metronome-pro.web.app/privacy-policy.html';

  static final _ticks = [
    (path: AppAudios.tick1Audio, label: '${AppStringsPortuguese.tick} 1'),
    (path: AppAudios.tick2Audio, label: '${AppStringsPortuguese.tick} 2'),
    (path: AppAudios.tick3Audio, label: '${AppStringsPortuguese.tick} 3'),
    (path: AppAudios.tick4Audio, label: '${AppStringsPortuguese.tick} 4'),
    (path: AppAudios.tick5Audio, label: '${AppStringsPortuguese.tick} 5'),
    (path: AppAudios.tick6Audio, label: '${AppStringsPortuguese.tick} 6'),
    (path: AppAudios.tick7Audio, label: '${AppStringsPortuguese.tick} 7'),
  ];

  PackageInfo? _packageInfo;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _packageInfo = info);
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final themeMode =
        ref.watch(themeNotifierProvider).value ?? ThemeMode.system;
    final themeNotifier = ref.read(themeNotifierProvider.notifier);

    final metronome = ref.watch(metronomeNotifierProvider);
    final metronomeNotifier = ref.read(metronomeNotifierProvider.notifier);

    return AppBackgroundWidget(
      appBar: CustomAppBarWidget(
        appBarType: AppBarType.centeredTitleAndBackArrow,
        title: AppStringsPortuguese.settings,
        callback: () => Navigator.of(context).pop(),
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(AppSpacing.medium(context)),
              children: [
                // ── Aparência ───────────────────────────────────────────
                _SectionHeader(label: AppStringsPortuguese.appearance),
                SizedBox(height: AppSpacing.small(context)),
                Card(
                  color: Theme.of(context).cardColor,
                  child: Column(
                    children: [
                      _ThemeTile(
                        label: AppStringsPortuguese.themeSystem,
                        icon: Icons.settings_brightness,
                        selected: themeMode == ThemeMode.system,
                        onTap: () => themeNotifier.setThemeMode(ThemeMode.system),
                      ),
                      const Divider(height: 1),
                      _ThemeTile(
                        label: AppStringsPortuguese.themeLight,
                        icon: Icons.light_mode_outlined,
                        selected: themeMode == ThemeMode.light,
                        onTap: () => themeNotifier.setThemeMode(ThemeMode.light),
                      ),
                      const Divider(height: 1),
                      _ThemeTile(
                        label: AppStringsPortuguese.themeDark,
                        icon: Icons.dark_mode_outlined,
                        selected: themeMode == ThemeMode.dark,
                        onTap: () => themeNotifier.setThemeMode(ThemeMode.dark),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: AppSpacing.large(context)),

                // ── Sons ────────────────────────────────────────────────
                _SectionHeader(label: AppStringsPortuguese.sounds),
                SizedBox(height: AppSpacing.small(context)),
                Card(
                  color: Theme.of(context).cardColor,
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.medium(context)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStringsPortuguese.accentBeat,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                        SizedBox(height: AppSpacing.small(context)),
                        _TickDropdown(
                          selected: metronome.selectedTick1,
                          ticks: _ticks,
                          onChanged: (path) => metronomeNotifier.setSounds(
                            tick1Path: path,
                            tick2Path: metronome.selectedTick2,
                          ),
                        ),
                        SizedBox(height: AppSpacing.medium(context)),
                        Text(
                          AppStringsPortuguese.normalBeat,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                        SizedBox(height: AppSpacing.small(context)),
                        _TickDropdown(
                          selected: metronome.selectedTick2,
                          ticks: _ticks,
                          onChanged: (path) => metronomeNotifier.setSounds(
                            tick1Path: metronome.selectedTick1,
                            tick2Path: path,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.large(context)),

                // ── Legal ───────────────────────────────────────────────
                _SectionHeader(label: AppStringsPortuguese.legal),
                SizedBox(height: AppSpacing.small(context)),
                Card(
                  color: Theme.of(context).cardColor,
                  child: ListTile(
                    leading: Icon(
                      Icons.privacy_tip_outlined,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                    title: Text(
                      AppStringsPortuguese.privacyPolicy,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                    trailing: Icon(
                      Icons.open_in_new,
                      size: 16,
                      color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.5),
                    ),
                    onTap: () => launchUrl(
                      Uri.parse(_privacyPolicyUrl),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Versão ──────────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.large(context)),
            child: Text(
              _packageInfo != null
                  ? 'v${_packageInfo!.version} (${_packageInfo!.buildNumber})'
                  : '',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onTertiary,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helper widgets ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Theme.of(context).colorScheme.onTertiary,
        fontSize: 12,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onPrimary;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color),
      ),
      trailing: selected
          ? Icon(Icons.check_circle, color: color)
          : Icon(Icons.radio_button_unchecked, color: color.withValues(alpha: 0.4)),
      onTap: onTap,
    );
  }
}

class _TickDropdown extends StatelessWidget {
  final String selected;
  final List<({String path, String label})> ticks;
  final ValueChanged<String> onChanged;

  const _TickDropdown({
    required this.selected,
    required this.ticks,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onPrimary;
    return DropdownButtonFormField<String>(
      initialValue: selected,
      dropdownColor: Theme.of(context).cardColor,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color),
      iconEnabledColor: color,
      decoration: InputDecoration(
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: color.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: color),
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: ticks
          .map(
            (t) => DropdownMenuItem(
              value: t.path,
              child: Text(t.label),
            ),
          )
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}
