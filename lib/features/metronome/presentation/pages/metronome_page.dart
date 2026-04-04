import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:ultimate_metronome_pro/consts/musical_signatures/app_musical_signatures.dart';
import 'package:ultimate_metronome_pro/core/enums/musical_notes_enum.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_theme_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_dimens.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/design_system/strings/app_strings_portuguese.dart';
import 'package:ultimate_metronome_pro/core/utils/duration_extension.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/timer/presentation/providers/timer_notifier.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/buttons/pill_button_widget.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_auto_bpm_card.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_beat_indicators.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_bpm_control_card.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_circular_display.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_play_controls.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/bottom_sheet/custom_bottom_sheet_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_countdown_modal_content_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_stopwatch_modal_content_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_bpm_modal_content_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_subdivision_modal_content_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_time_signature_modal_content_widget.dart';

import '../../../../app/router/route_names.dart';

/// Main metronome screen — pixel-faithful translation of `metronome_screen1_main.svg`.
///
/// Layout (top → bottom):
///   AppBar  : hamburger | "Ultimate Metronome Pro" | settings ⚙
///   Beats   : BEAT 4/4 row of N circles
///   Display : Central circular BPM ring with arc, tempo, TOCANDO pill
///   Actions : Play/Stop circle + TAP button
///   BPM Card: slider + ±5 buttons + range labels
///   Auto BPM: toggle card
///   Footer  : ⏱ Cronômetro  |  ⏳ Countdown tab buttons
class MetronomePage extends ConsumerWidget {
  const MetronomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppThemeColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: [
          // ── App Bar ───────────────────────────────────────────────────────
          _MetronomeAppBar(),

          // ── Scrollable body ───────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.medium(context),
              ),
              child: Column(
                children: [
                  SizedBox(height: AppSpacing.medium(context)),

                  // ── Beat indicators ───────────────────────────────────────
                  const MetronomeBeatIndicators(),

                  SizedBox(height: AppSpacing.medium(context)),

                  // ── Time signature + Subdivision buttons ──────────────────
                  const _MetronomeSignatureRow(),

                  SizedBox(height: AppSpacing.medium(context)),

                  // ── Central BPM circle ────────────────────────────────────
                  MetronomeCircularDisplay(
                    onTap: () => _showBpmDialog(context),
                  ),

                  SizedBox(height: AppSpacing.small(context)),

                  // ── Timer badge ───────────────────────────────────────────
                  const _TimerBadge(),

                  SizedBox(height: AppSpacing.small(context)),

                  // ── Play / TAP ────────────────────────────────────────────
                  const MetronomePlayControls(),

                  SizedBox(height: AppSpacing.medium(context)),

                  // ── BPM Control card ──────────────────────────────────────
                  const MetronomeBpmControlCard(),

                  SizedBox(height: AppSpacing.small(context)),

                  // ── Auto BPM card ─────────────────────────────────────────
                  const MetronomeAutoBpmCard(),

                  SizedBox(height: AppSpacing.medium(context)),
                ],
              ),
            ),
          ),

          // ── Footer Divider ────────────────────────────────────────────────
          Divider(color: colors.border, height: 1, thickness: 1),

          // ── Footer nav bar ────────────────────────────────────────────────
          _MetronomeFooterNav(),
        ],
      ),
    );
  }

  void _showBpmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const Dialog(child: CustomBpmModalContentWidget()),
    );
  }

  void _showTimeSignatureDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (_) => const Dialog(child: CustomTimeSignatureModalContentWidget()),
    );
  }
}

// ── App Bar ──────────────────────────────────────────────────────────────────

class _MetronomeAppBar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppThemeColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: Container(
        height: 52,
        color: colors.surface,
        child: Row(
          children: [
            // Hamburger button
            IconButton(
              icon: Icon(
                Icons.menu,
                color: colors.accent,
                size: AppDimens.iconSizeDefault,
              ),
              onPressed: () => Scaffold.of(context).openDrawer(),
              tooltip: 'Menu',
            ),

            // Title
            Expanded(
              child: Text(
                AppStringsPortuguese.appName,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(color: colors.accent),
              ),
            ),

            // Settings
            IconButton(
              icon: Icon(
                Icons.settings_outlined,
                color: colors.accent,
                size: AppDimens.iconSizeDefault,
              ),
              onPressed: () => context.push(RouteNames.settings),
              tooltip: AppStringsPortuguese.settings,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Footer Navigation ────────────────────────────────────────────────────────

class _MetronomeFooterNav extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppThemeColors.of(context);

    return SafeArea(
      top: false,
      child: Container(
        height: 60,
        color: colors.background,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.large(context)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _FooterNavButton(
              icon: Icons.timer_outlined,
              label: AppStringsPortuguese.stopwatch,
              onTap:
                  () => showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder:
                        (context) => const CustomBottomSheetWidget(
                          content: CustomStopwatchModalContentWidget(),
                        ),
                  ),
            ),
            _FooterNavButton(
              icon: Icons.hourglass_bottom_outlined,
              label: AppStringsPortuguese.countdown,
              onTap:
                  () => showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder:
                        (context) => const CustomBottomSheetWidget(
                          content: CustomCountdownModalContentWidget(),
                        ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterNavButton extends StatelessWidget {
  const _FooterNavButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onPrimary;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.medium(context),
          vertical: AppSpacing.extraSmall(context),
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimens.pillBorderRadius),
          border: Border.all(color: color, width: AppDimens.thinBorderWidth),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: AppDimens.iconSizeSmall),
            SizedBox(width: AppSpacing.extraSmall(context)),
            Text(label, style: textTheme.labelSmall?.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

// ── Time Signature + Subdivision pill buttons ────────────────────────────────

/// Row with two pill-shaped buttons matching the TAP button style.
/// Left  → opens Time Signature dialog (shows current numerator/denominator).
/// Right → opens Subdivision dialog (shows current subdivision note icon).
class _MetronomeSignatureRow extends ConsumerWidget {
  const _MetronomeSignatureRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = AppThemeColors.of(context).accent;
    final textTheme = Theme.of(context).textTheme;
    final metronome = ref.watch(metronomeNotifierProvider);

    final subdivisionIndex = AppMusicalSignatures
        .kAppSubdivisionMusicalSignature
        .indexOf(metronome.subdivision)
        .clamp(0, kSubdivisionNoteIcons.length - 1);
    final subdivisionIcon = musicalNoteIconString(
      kSubdivisionNoteIcons[subdivisionIndex],
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // ── Compasso / Time Signature ──────────────────────────────────────
        PillButtonWidget(
          onTap:
              () => showDialog(
                context: context,
                builder:
                    (_) => const Dialog(
                      child: CustomTimeSignatureModalContentWidget(),
                    ),
              ),
          child: Text(
            metronome.timeSignature,
            style: textTheme.labelSmall?.copyWith(color: accent),
          ),
        ),

        SizedBox(width: AppSpacing.medium(context)),

        // ── Subdivisão ────────────────────────────────────────────────────
        PillButtonWidget(
          onTap:
              () => showDialog(
                context: context,
                builder:
                    (_) => const Dialog(
                      child: CustomSubdivisionModalContentWidget(),
                    ),
              ),
          child:
              subdivisionIcon.isNotEmpty
                  ? SvgPicture.asset(
                    subdivisionIcon,
                    width: AppDimens.iconSizeDefault,
                    height: AppDimens.iconSizeDefault,
                    colorFilter: ColorFilter.mode(accent, BlendMode.srcIn),
                  )
                  : Icon(
                    Icons.music_note,
                    color: accent,
                    size: AppDimens.iconSizeMedium,
                  ),
        ),
      ],
    );
  }
}

// ── Timer Badge ───────────────────────────────────────────────────────────────

class _TimerBadge extends ConsumerWidget {
  const _TimerBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(timerNotifierProvider);
    final accent = AppThemeColors.of(context).accent;
    final textTheme = Theme.of(context).textTheme;

    final isStopwatchActive = timer.isStopwatch && timer.elapsed > Duration.zero;
    final isCountdownActive = timer.isCountdown && timer.countdownTarget > Duration.zero;
    final isVisible = isStopwatchActive || isCountdownActive;

    final String time;
    final IconData icon;

    if (timer.isCountdown && isCountdownActive) {
      time = timer.remaining.toCounterString();
      icon = Icons.hourglass_bottom_outlined;
    } else {
      time = timer.elapsed.toCounterString();
      icon = Icons.timer_outlined;
    }

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: AnimatedOpacity(
        opacity: isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: isVisible
            ? Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.medium(context),
                  vertical: AppSpacing.extraSmall(context),
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimens.pillBorderRadius),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.3),
                    width: AppDimens.thinBorderWidth,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: accent, size: AppDimens.iconSizeSmall),
                    SizedBox(width: AppSpacing.extraSmall(context)),
                    Text(
                      time,
                      style: textTheme.labelSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
