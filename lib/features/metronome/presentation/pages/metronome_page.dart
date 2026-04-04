import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:ultimate_metronome_pro/consts/musical_signatures/app_musical_signatures.dart';
import 'package:ultimate_metronome_pro/core/enums/musical_notes_enum.dart';
import 'package:ultimate_metronome_pro/design_system/colors/app_colors.dart';
import 'package:ultimate_metronome_pro/design_system/dimens/app_spacing.dart';
import 'package:ultimate_metronome_pro/design_system/typography/app_font_names.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_auto_bpm_card.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_beat_indicators.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_bpm_control_card.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_circular_display.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/widgets/metronome_play_controls.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/bottom_sheet/custom_bottom_sheet_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_countdown_modal_content_widget.dart';
import 'package:ultimate_metronome_pro/features/presenter/widgets/modal_contents/custom_stopwatch_modal_content_widget.dart';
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

  // ── colours directly from SVG ─────────────────────────────────────────────
  static const Color _bg = Color(0xFF0F0F0F);
  static const Color _headerBg = Color(0xFF141414);
  static const Color _divider = Color(0xFF1E1E1E);
  static const Color _cyan = AppColors.neonCyan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: _bg,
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
                    onTap: () => _showTimeSignatureDialog(context),
                  ),

                  SizedBox(height: AppSpacing.large(context)),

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
          const Divider(color: _divider, height: 1, thickness: 1),

          // ── Footer nav bar ────────────────────────────────────────────────
          _MetronomeFooterNav(),
        ],
      ),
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
    return SafeArea(
      bottom: false,
      child: Container(
        height: 52,
        color: MetronomePage._headerBg,
        child: Row(
          children: [
            // Hamburger button
            IconButton(
              icon: const Icon(
                Icons.menu,
                color: MetronomePage._cyan,
                size: 22,
              ),
              onPressed: () => Scaffold.of(context).openDrawer(),
              tooltip: 'Menu',
            ),

            // Title
            Expanded(
              child: Text(
                'Ultimate Metronome Pro',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppFonts.modernSansFont,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: MetronomePage._cyan,
                ),
              ),
            ),

            // Settings
            IconButton(
              icon: const Icon(
                Icons.settings_outlined,
                color: MetronomePage._cyan,
                size: 22,
              ),
              onPressed: () {
                // Navigate to settings — hook this to your existing routing
                context.push(RouteNames.settings);
              },
              tooltip: 'Configurações',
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
    return SafeArea(
      top: false,
      child: Container(
        height: 60,
        color: MetronomePage._bg,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.large(context)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Cronômetro — same as homePage
            _FooterNavButton(
              icon: Icons.timer_outlined,
              label: 'Cronômetro',
              isActive: true,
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

            // Countdown — same as homePage
            _FooterNavButton(
              icon: Icons.hourglass_bottom_outlined,
              label: 'Countdown',
              isActive: false,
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
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = MetronomePage._cyan.withValues(alpha: isActive ? 1.0 : 0.5);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.medium(context),
          vertical: AppSpacing.extraSmall(context),
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            SizedBox(width: AppSpacing.extraSmall(context)),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppFonts.modernSansFont,
                fontSize: 12,
                color: color,
              ),
            ),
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

  static const Color _cyan = AppColors.neonCyan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metronome = ref.watch(metronomeNotifierProvider);

    // Resolve current subdivision icon — same logic as homePage's _TimeSignatureRow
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
        _PillButton(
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
            style: const TextStyle(
              fontFamily: AppFonts.modernSansFont,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _cyan,
            ),
          ),
        ),

        SizedBox(width: AppSpacing.medium(context)),

        // ── Subdivisão ────────────────────────────────────────────────────
        _PillButton(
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
                    width: 22,
                    height: 22,
                    colorFilter: const ColorFilter.mode(_cyan, BlendMode.srcIn),
                  )
                  : const Icon(Icons.music_note, color: _cyan, size: 18),
        ),
      ],
    );
  }
}

/// Pill-shaped button — same visual style as the TAP TEMPO button.
class _PillButton extends StatelessWidget {
  const _PillButton({required this.child, required this.onTap});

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
