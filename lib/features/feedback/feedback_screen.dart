import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/controllers/kiosk_idle_controller.dart';
import '../../core/providers/showcase_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/exhibition_stage.dart';
import '../../core/widgets/vote_celebration_overlay.dart';
import 'feedback_controller.dart';

// ──────────────────────────────────────────────────────────────
// Reaction data
// ──────────────────────────────────────────────────────────────
class _Reaction {
  const _Reaction({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.accent,
    required this.svg,
  });

  final String id;
  final String label;
  final String subtitle;
  final Color accent;
  final String svg;
}

const List<_Reaction> _reactions = [
  _Reaction(
    id: 'loved_show',
    label: 'LOVED IT',
    subtitle: 'Amazing student builds',
    accent: AppColors.coralAlert,
    svg: '''
<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
  <circle cx="24" cy="24" r="21" fill="#FFD43B"/>
  <circle cx="24" cy="24" r="21" fill="none" stroke="#F59F00" stroke-width="2"/>
  <path d="M16.5 19.5c-1.7-2.1-5-1.9-6.3.4-1.2 2.1-.4 4.8 6.3 8.6 6.7-3.8 7.5-6.5 6.3-8.6-1.3-2.3-4.6-2.5-6.3-.4z" fill="#FA5252"/>
  <path d="M31.5 19.5c-1.7-2.1-5-1.9-6.3.4-1.2 2.1-.4 4.8 6.3 8.6 6.7-3.8 7.5-6.5 6.3-8.6-1.3-2.3-4.6-2.5-6.3-.4z" fill="#FA5252"/>
  <path d="M15 31c2.2 4.2 15.8 4.2 18 0" fill="none" stroke="#5C3C00" stroke-width="2.8" stroke-linecap="round"/>
</svg>
''',
  ),
  _Reaction(
    id: 'mind_blown',
    label: 'MIND BLOWN',
    subtitle: 'Creative tech & demos',
    accent: AppColors.amberStar,
    svg: '''
<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
  <circle cx="24" cy="24" r="21" fill="#FFD43B"/>
  <circle cx="24" cy="24" r="21" fill="none" stroke="#F59F00" stroke-width="2"/>
  <path d="M13 15.5c1.8-1.5 4.2-1.5 6 0M29 15.5c1.8-1.5 4.2-1.5 6 0" fill="none" stroke="#5C3C00" stroke-width="2.4" stroke-linecap="round"/>
  <circle cx="16.5" cy="21" r="2.6" fill="#2B1D00"/>
  <circle cx="31.5" cy="21" r="2.6" fill="#2B1D00"/>
  <ellipse cx="24" cy="33" rx="4.8" ry="6.2" fill="#4A2511"/>
  <path d="M20.5 35.5c1.8-1.6 5.2-1.6 7 0" fill="none" stroke="#FF6B6B" stroke-width="2.2" stroke-linecap="round"/>
</svg>
''',
  ),
  _Reaction(
    id: 'super_fun',
    label: 'GREAT VIBE',
    subtitle: 'Enjoyed visiting booths',
    accent: AppColors.electricCyan,
    svg: '''
<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
  <circle cx="24" cy="24" r="21" fill="#FFD43B"/>
  <circle cx="24" cy="24" r="21" fill="none" stroke="#F59F00" stroke-width="2"/>
  <path d="M13 21c1.5-2.6 4.5-2.6 6 0M29 21c1.5-2.6 4.5-2.6 6 0" fill="none" stroke="#2B1D00" stroke-width="2.8" stroke-linecap="round"/>
  <path d="M14 27.5h20c0 6.5-4.5 11-10 11s-10-4.5-10-11z" fill="#4A2511"/>
  <path d="M17.5 34.5c2.2-2.2 10.8-2.2 13 0-1.8 2.5-4.2 3.8-6.5 3.8s-4.7-1.3-6.5-3.8z" fill="#FF6B6B"/>
</svg>
''',
  ),
  _Reaction(
    id: 'inspired',
    label: 'INSPIRED',
    subtitle: 'Learned something new',
    accent: AppColors.emeraldPop,
    svg: '''
<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
  <circle cx="24" cy="24" r="21" fill="#FFD43B"/>
  <circle cx="24" cy="24" r="21" fill="none" stroke="#F59F00" stroke-width="2"/>
  <path d="M16.5 16l1.3 2.7 3 .4-2.2 2.1.5 3-2.6-1.4-2.6 1.4.5-3-2.2-2.1 3-.4z" fill="#FF922B"/>
  <path d="M31.5 16l1.3 2.7 3 .4-2.2 2.1.5 3-2.6-1.4-2.6 1.4.5-3-2.2-2.1 3-.4z" fill="#FF922B"/>
  <path d="M15.5 30c2.5 4.2 14.5 4.2 17 0" fill="none" stroke="#5C3C00" stroke-width="2.8" stroke-linecap="round"/>
</svg>
''',
  ),
  _Reaction(
    id: 'curious',
    label: 'INTERESTING',
    subtitle: 'Want to see more details',
    accent: AppColors.royalCobalt,
    svg: '''
<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
  <circle cx="24" cy="24" r="21" fill="#FFD43B"/>
  <circle cx="24" cy="24" r="21" fill="none" stroke="#F59F00" stroke-width="2"/>
  <circle cx="16.5" cy="20.5" r="2.4" fill="#2B1D00"/>
  <circle cx="31.5" cy="19.5" r="2.4" fill="#2B1D00"/>
  <path d="M28 14.5c2-1.2 4.5-1.2 6.5.3" fill="none" stroke="#5C3C00" stroke-width="2.2" stroke-linecap="round"/>
  <path d="M17 31.5c2.5-1.2 10.5-1.2 13.5.4" fill="none" stroke="#5C3C00" stroke-width="2.6" stroke-linecap="round"/>
</svg>
''',
  ),
  _Reaction(
    id: 'crowded_or_rough',
    label: 'COULD IMPROVE',
    subtitle: 'Demo or booth hiccups',
    accent: AppColors.coralAlert,
    svg: '''
<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
  <circle cx="24" cy="24" r="21" fill="#FFD43B"/>
  <circle cx="24" cy="24" r="21" fill="none" stroke="#F59F00" stroke-width="2"/>
  <circle cx="16.5" cy="21" r="2.4" fill="#2B1D00"/>
  <circle cx="31.5" cy="21" r="2.4" fill="#2B1D00"/>
  <path d="M13 17l5.5 1.8M35 17l-5.5 1.8" fill="none" stroke="#5C3C00" stroke-width="2.2" stroke-linecap="round"/>
  <path d="M16.5 33.5c2.2-2.6 12.8-2.6 15 0" fill="none" stroke="#5C3C00" stroke-width="2.6" stroke-linecap="round"/>
</svg>
''',
  ),
];

// ──────────────────────────────────────────────────────────────
// Feedback screen
// ──────────────────────────────────────────────────────────────
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  late final FeedbackController _controller;
  late final KioskIdleController _idle;

  @override
  void initState() {
    super.initState();
    _controller = FeedbackController(ref);
    _idle = KioskIdleController(ref: ref, timeout: const Duration(seconds: 30));
    _controller.noteController.addListener(_idle.ping);
    _controller.addListener(_onControllerChanged);
    _idle.attach(context: context, isMounted: () => mounted);
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.noteController.removeListener(_idle.ping);
    _idle.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onSubmitPressed() async {
    _idle.ping();
    await HapticFeedback.lightImpact();
    await _controller.submit(
      isMounted: () => mounted,
      onSaved: () async {
        _idle.pause();
        try {
          await _showPostFeedbackDialog();
        } finally {
          if (mounted) _idle.resume();
        }
      },
    );
  }

  void _onSelectReaction(String id) {
    _idle.ping();
    unawaited(HapticFeedback.selectionClick());
    _controller.selectReaction(id);
  }

  void _goHome() {
    ref.read(sessionRatedProjectsProvider.notifier).resetSession();
    context.go('/');
  }

  Future<void> _showPostFeedbackDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: AppColors.textPrimary.withValues(alpha: 0.4),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.borderSubtle),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textPrimary.withValues(alpha: 0.08),
                    blurRadius: 32,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    height: 160,
                    child: VoteCelebrationBurst(
                      title: 'Feedback Saved',
                      subtitle: 'Thanks for visiting the exhibition',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Want to share which project stood out?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            _goHome();
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.borderSubtle),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'SKIP',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            context.go('/rating');
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.royalCobalt,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.star_rounded, size: 16),
                              SizedBox(width: 6),
                              Text(
                                'RATE PROJECTS',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedId = _controller.selectedReaction;
    final hasSelection = selectedId != null;
    final canSubmit = hasSelection && !_controller.submitting;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        children: [
          const Positioned.fill(
            child: Opacity(opacity: 0.55, child: ExhibitionStage()),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 900;
                final horizontalPad = isWide ? 48.0 : AppSpacing.lg;

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPad,
                    vertical: 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _BrandBar(onBack: _goHome)
                          .animate()
                          .fadeIn(duration: 400.ms)
                          .slideY(begin: -0.1, end: 0),
                      SizedBox(height: isWide ? 24 : 16),
                      _HeroCopy(isWide: isWide)
                          .animate()
                          .fadeIn(delay: 80.ms, duration: 450.ms)
                          .slideY(begin: 0.12, end: 0),
                      SizedBox(height: isWide ? 16 : 12),
                      _ReactionGrid(
                        isWide: isWide,
                        selectedId: selectedId,
                        onSelect: _onSelectReaction,
                      ),
                      SizedBox(height: isWide ? 16 : 12),
                      _NoteField(controller: _controller.noteController)
                          .animate()
                          .fadeIn(delay: 340.ms, duration: 450.ms),
                      SizedBox(height: isWide ? 14 : 10),
                      _SubmitButton(
                        enabled: canSubmit,
                        submitting: _controller.submitting,
                        onPressed: _onSubmitPressed,
                      )
                          .animate()
                          .fadeIn(delay: 420.ms, duration: 450.ms),
                      if (_controller.statusMessage != null) ...[
                        const SizedBox(height: 14),
                        Center(
                          child: Text(
                            _controller.statusMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                              color: _controller.statusColor,
                            ),
                          ),
                        ),
                      ],
                      SizedBox(height: isWide ? 16 : 12),
                      const _Footer()
                          .animate()
                          .fadeIn(delay: 500.ms, duration: 450.ms),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Brand bar
// ──────────────────────────────────────────────────────────────
class _BrandBar extends StatelessWidget {
  const _BrandBar({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 18,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FEEDBACK',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.royalCobalt,
                  letterSpacing: 1.6,
                ),
              ),
              SizedBox(height: 1),
              Text(
                'STEP 01 OF 02',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.royalCobalt.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.royalCobalt.withValues(alpha: 0.3),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.bolt_rounded,
                size: 12,
                color: AppColors.royalCobalt,
              ),
              SizedBox(width: 4),
              Text(
                'UCSTGO',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.royalCobalt,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Hero copy
// ──────────────────────────────────────────────────────────────
class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.isWide});
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How was the exhibition?',
          style: TextStyle(
            fontSize: isWide ? 34 : 26,
            height: 1.1,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tap a reaction below to share the vibe. It helps UCSTGO students know what landed.',
          style: TextStyle(
            fontSize: isWide ? 14 : 13,
            height: 1.45,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Reaction grid
// ──────────────────────────────────────────────────────────────
class _ReactionGrid extends StatelessWidget {
  const _ReactionGrid({
    required this.isWide,
    required this.selectedId,
    required this.onSelect,
  });

  final bool isWide;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _reactions.length,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: isWide ? 200 : 175,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.35,
      ),
      itemBuilder: (context, index) {
        final reaction = _reactions[index];
        final selected = selectedId == reaction.id;
        return _ReactionCard(
          reaction: reaction,
          selected: selected,
          onTap: () => onSelect(reaction.id),
        )
            .animate()
            .fadeIn(delay: (120 + index * 60).ms, duration: 400.ms)
            .slideY(
              begin: 0.2,
              end: 0,
              delay: (120 + index * 60).ms,
              duration: 400.ms,
              curve: Curves.easeOutCubic,
            );
      },
    );
  }
}

class _ReactionCard extends StatefulWidget {
  const _ReactionCard({
    required this.reaction,
    required this.selected,
    required this.onTap,
  });

  final _Reaction reaction;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_ReactionCard> createState() => _ReactionCardState();
}

class _ReactionCardState extends State<_ReactionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.reaction;
    final selected = widget.selected;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed
            ? 0.96
            : selected
                ? 1.03
                : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected
                ? r.accent.withValues(alpha: 0.1)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? r.accent : AppColors.borderSubtle,
              width: selected ? 2 : 1,
            ),
            boxShadow: [
              if (selected)
                BoxShadow(
                  color: r.accent.withValues(alpha: 0.22),
                  blurRadius: 22,
                  spreadRadius: 0,
                  offset: const Offset(0, 6),
                )
              else
                BoxShadow(
                  color: AppColors.textPrimary.withValues(alpha: 0.03),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.string(
                      r.svg,
                      width: 38,
                      height: 38,
                    )
                        .animate(target: selected ? 1 : 0)
                        .scaleXY(
                          begin: 1.0,
                          end: 1.15,
                          duration: 240.ms,
                          curve: Curves.easeOutBack,
                        ),
                    const SizedBox(height: 6),
                    Text(
                      r.label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: selected ? r.accent : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      r.subtitle,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        height: 1.25,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: r.accent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0.4, 0.4),
                        duration: 220.ms,
                        curve: Curves.easeOutBack,
                      )
                      .fadeIn(duration: 180.ms),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Note field
// ──────────────────────────────────────────────────────────────
class _NoteField extends StatelessWidget {
  const _NoteField({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.edit_note_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              const Text(
                'OPTIONAL NOTE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            maxLines: 2,
            minLines: 1,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Anything else you want to share with UCSTGO students?',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              filled: true,
              fillColor: AppColors.surfaceElevated,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.borderSubtle),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppColors.royalCobalt,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Submit button
// ──────────────────────────────────────────────────────────────
class _SubmitButton extends StatelessWidget {
  const _SubmitButton({
    required this.enabled,
    required this.submitting,
    required this.onPressed,
  });

  final bool enabled;
  final bool submitting;
  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? () => unawaited(onPressed()) : null,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 22),
          decoration: BoxDecoration(
            color: enabled ? AppColors.royalCobalt : AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: enabled
                  ? AppColors.royalCobalt
                  : AppColors.borderSubtle,
            ),
            boxShadow: [
              if (enabled)
                BoxShadow(
                  color: AppColors.royalCobalt.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (submitting)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                )
              else
                Icon(
                  enabled
                      ? Icons.send_rounded
                      : Icons.touch_app_rounded,
                  size: 20,
                  color: enabled
                      ? Colors.white
                      : AppColors.textSecondary,
                ),
              const SizedBox(width: 10),
              Text(
                submitting
                    ? 'SUBMITTING…'
                    : enabled
                        ? 'SUBMIT FEEDBACK'
                        : 'PICK A REACTION',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: enabled ? Colors.white : AppColors.textSecondary,
                ),
              ),
              if (enabled && !submitting) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (!enabled || submitting) return button;

    return button
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(
          begin: 1.0,
          end: 1.015,
          duration: 1800.ms,
          curve: Curves.easeInOut,
        );
  }
}

// ──────────────────────────────────────────────────────────────
// Footer
// ──────────────────────────────────────────────────────────────
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.borderSubtle.withValues(alpha: 0.0),
                AppColors.borderSubtle,
                AppColors.borderSubtle.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'UCSTGO · COMPUTER UNIVERSITY · TAUNGOO',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
            letterSpacing: 1.6,
          ),
        ),
      ],
    );
  }
}
