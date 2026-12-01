import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/exhibition_stage.dart';
import '../feedback/feedback_controller.dart';
import 'feedback_counts_store.dart';

/// How long the THANK YOU celebration stays on screen.
/// Bump this if you want visitors to enjoy it a bit longer.
const Duration kCelebrationDuration = Duration(milliseconds: 2800);

const String _kUcstLogoUrl =
    'https://upload.wikimedia.org/wikipedia/en/5/5d/Logo_ucst.png';

class _Reaction {
  const _Reaction({
    required this.id,
    required this.label,
    required this.accent,
    required this.svg,
  });
  final String id, label, svg;
  final Color accent;
}

const List<_Reaction> _reactions = [
  _Reaction(id: 'loved_show', label: 'LOVE', accent: AppColors.coralAlert, svg: '''
<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
  <circle cx="24" cy="24" r="21" fill="#FFD43B"/>
  <circle cx="24" cy="24" r="21" fill="none" stroke="#F59F00" stroke-width="2"/>
  <path d="M16.5 19.5c-1.7-2.1-5-1.9-6.3.4-1.2 2.1-.4 4.8 6.3 8.6 6.7-3.8 7.5-6.5 6.3-8.6-1.3-2.3-4.6-2.5-6.3-.4z" fill="#FA5252"/>
  <path d="M31.5 19.5c-1.7-2.1-5-1.9-6.3.4-1.2 2.1-.4 4.8 6.3 8.6 6.7-3.8 7.5-6.5 6.3-8.6-1.3-2.3-4.6-2.5-6.3-.4z" fill="#FA5252"/>
  <path d="M15 31c2.2 4.2 15.8 4.2 18 0" fill="none" stroke="#5C3C00" stroke-width="2.8" stroke-linecap="round"/>
</svg>
'''),
  _Reaction(id: 'mind_blown', label: 'WOW', accent: AppColors.amberStar, svg: '''
<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
  <circle cx="24" cy="24" r="21" fill="#FFD43B"/>
  <circle cx="24" cy="24" r="21" fill="none" stroke="#F59F00" stroke-width="2"/>
  <path d="M13 15.5c1.8-1.5 4.2-1.5 6 0M29 15.5c1.8-1.5 4.2-1.5 6 0" fill="none" stroke="#5C3C00" stroke-width="2.4" stroke-linecap="round"/>
  <circle cx="16.5" cy="21" r="2.6" fill="#2B1D00"/>
  <circle cx="31.5" cy="21" r="2.6" fill="#2B1D00"/>
  <ellipse cx="24" cy="33" rx="4.8" ry="6.2" fill="#4A2511"/>
  <path d="M20.5 35.5c1.8-1.6 5.2-1.6 7 0" fill="none" stroke="#FF6B6B" stroke-width="2.2" stroke-linecap="round"/>
</svg>
'''),
  _Reaction(id: 'super_fun', label: 'NICE', accent: AppColors.electricCyan, svg: '''
<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
  <circle cx="24" cy="24" r="21" fill="#FFD43B"/>
  <circle cx="24" cy="24" r="21" fill="none" stroke="#F59F00" stroke-width="2"/>
  <path d="M13 21c1.5-2.6 4.5-2.6 6 0M29 21c1.5-2.6 4.5-2.6 6 0" fill="none" stroke="#2B1D00" stroke-width="2.8" stroke-linecap="round"/>
  <path d="M14 27.5h20c0 6.5-4.5 11-10 11s-10-4.5-10-11z" fill="#4A2511"/>
  <path d="M17.5 34.5c2.2-2.2 10.8-2.2 13 0-1.8 2.5-4.2 3.8-6.5 3.8s-4.7-1.3-6.5-3.8z" fill="#FF6B6B"/>
</svg>
'''),
  _Reaction(id: 'inspired', label: 'INSPIRE', accent: AppColors.emeraldPop, svg: '''
<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
  <circle cx="24" cy="24" r="21" fill="#FFD43B"/>
  <circle cx="24" cy="24" r="21" fill="none" stroke="#F59F00" stroke-width="2"/>
  <path d="M16.5 16l1.3 2.7 3 .4-2.2 2.1.5 3-2.6-1.4-2.6 1.4.5-3-2.2-2.1 3-.4z" fill="#FF922B"/>
  <path d="M31.5 16l1.3 2.7 3 .4-2.2 2.1.5 3-2.6-1.4-2.6 1.4.5-3-2.2-2.1 3-.4z" fill="#FF922B"/>
  <path d="M15.5 30c2.5 4.2 14.5 4.2 17 0" fill="none" stroke="#5C3C00" stroke-width="2.8" stroke-linecap="round"/>
</svg>
'''),
  _Reaction(id: 'curious', label: 'CURIOUS', accent: AppColors.royalCobalt, svg: '''
<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
  <circle cx="24" cy="24" r="21" fill="#FFD43B"/>
  <circle cx="24" cy="24" r="21" fill="none" stroke="#F59F00" stroke-width="2"/>
  <circle cx="16.5" cy="20.5" r="2.4" fill="#2B1D00"/>
  <circle cx="31.5" cy="19.5" r="2.4" fill="#2B1D00"/>
  <path d="M28 14.5c2-1.2 4.5-1.2 6.5.3" fill="none" stroke="#5C3C00" stroke-width="2.2" stroke-linecap="round"/>
  <path d="M17 31.5c2.5-1.2 10.5-1.2 13.5.4" fill="none" stroke="#5C3C00" stroke-width="2.6" stroke-linecap="round"/>
</svg>
'''),
  _Reaction(id: 'crowded_or_rough', label: 'MEH', accent: AppColors.coralAlert, svg: '''
<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
  <circle cx="24" cy="24" r="21" fill="#FFD43B"/>
  <circle cx="24" cy="24" r="21" fill="none" stroke="#F59F00" stroke-width="2"/>
  <circle cx="16.5" cy="21" r="2.4" fill="#2B1D00"/>
  <circle cx="31.5" cy="21" r="2.4" fill="#2B1D00"/>
  <path d="M13 17l5.5 1.8M35 17l-5.5 1.8" fill="none" stroke="#5C3C00" stroke-width="2.2" stroke-linecap="round"/>
  <path d="M16.5 33.5c2.2-2.6 12.8-2.6 15 0" fill="none" stroke="#5C3C00" stroke-width="2.6" stroke-linecap="round"/>
</svg>
'''),
];

class ExhibitionSinglePageScreen extends ConsumerStatefulWidget {
  const ExhibitionSinglePageScreen({super.key});
  @override
  ConsumerState<ExhibitionSinglePageScreen> createState() => _ExhState();
}

class _ExhState extends ConsumerState<ExhibitionSinglePageScreen> {
  String? _celebratingId;
  bool _busy = false;

  late final FeedbackController _controller = FeedbackController(ref);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onEmotionTap(String id) async {
    if (_busy) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _busy = true;
      _celebratingId = id;
    });

    _controller.selectReaction(id);
    final start = DateTime.now();
    bool saved = false;

    await _controller.submit(
      isMounted: () => mounted,
      onSaved: () async {
        saved = true;
      },
    );

    const min = kCelebrationDuration;
    final elapsed = DateTime.now().difference(start);
    if (elapsed < min) await Future.delayed(min - elapsed);
    if (!mounted) return;

    if (saved) {
      await ref.read(feedbackCountsProvider.notifier).increment(id);
    }
    if (!mounted) return;
    setState(() {
      _celebratingId = null;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final counts = ref.watch(feedbackCountsProvider);
    final maxCount = counts.values.fold<int>(0, math.max);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        children: [
          const Positioned.fill(child: ExhibitionStage()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 34),
              child: Column(
                children: [
                  const _BrandBar()
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: -0.15, end: 0),
                  const SizedBox(height: 12),
                  const _SloganStrip()
                      .animate()
                      .fadeIn(delay: 100.ms, duration: 400.ms)
                      .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 5,
                          child: _EmojiBox(
                            celebratingId: _celebratingId,
                            busy: _busy,
                            onTap: _onEmotionTap,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 3,
                          child: _ChartBox(
                            counts: counts,
                            maxCount: maxCount,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            right: 14,
            bottom: 10,
            child: _DevTag(),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Bigger brand box
// ──────────────────────────────────────────────────────────────
class _BrandBar extends StatelessWidget {
  const _BrandBar();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                _kUcstLogoUrl,
                width: 52,
                height: 52,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox(
                  width: 52,
                  height: 52,
                  child: Icon(
                    Icons.school_rounded,
                    color: AppColors.royalCobalt,
                    size: 30,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'University of Computer Studies',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'TAUNGOO  ·  UCSTGO',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.8,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.emeraldPop.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.emeraldPop.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.emeraldPop,
                    shape: BoxShape.circle,
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scaleXY(
                      begin: 0.7,
                      end: 1.2,
                      duration: 1200.ms,
                      curve: Curves.easeInOut,
                    ),
                const SizedBox(width: 8),
                const Text(
                  'SHOWCASE LIVE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.emeraldPop,
                    letterSpacing: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Project show + slogan strip
// ──────────────────────────────────────────────────────────────
class _SloganStrip extends StatelessWidget {
  const _SloganStrip();
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.royalCobalt.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.royalCobalt.withValues(alpha: 0.35),
            ),
          ),
          child: const Text(
            'PROJECT SHOW 2025',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.royalCobalt,
              letterSpacing: 1.4,
            ),
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Text(
            'Where tomorrow\'s builders showcase today.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Emoji box (always animating + celebration overlay inside)
// ──────────────────────────────────────────────────────────────
class _EmojiBox extends StatelessWidget {
  const _EmojiBox({
    required this.celebratingId,
    required this.busy,
    required this.onTap,
  });
  final String? celebratingId;
  final bool busy;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final celebrating = celebratingId != null
        ? _reactions.firstWhere((r) => r.id == celebratingId)
        : null;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Opacity(
            opacity: celebrating != null ? 0.0 : 1.0,
            child: Column(
              children: [
                Expanded(
                  child: Row(children: [
                    for (var i = 0; i < 3; i++) ...[
                      Expanded(
                        child: _EmojiTile(
                          reaction: _reactions[i],
                          index: i,
                          enabled: !busy,
                          onTap: () => onTap(_reactions[i].id),
                        ),
                      ),
                      if (i < 2) const SizedBox(width: 10),
                    ],
                  ]),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Row(children: [
                    for (var i = 3; i < 6; i++) ...[
                      Expanded(
                        child: _EmojiTile(
                          reaction: _reactions[i],
                          index: i,
                          enabled: !busy,
                          onTap: () => onTap(_reactions[i].id),
                        ),
                      ),
                      if (i < 5) const SizedBox(width: 10),
                    ],
                  ]),
                ),
              ],
            ),
          ),
          if (celebrating != null)
            Positioned.fill(
              child: _CelebrationOverlay(reaction: celebrating),
            ),
        ],
      ),
    );
  }
}

class _EmojiTile extends StatefulWidget {
  const _EmojiTile({
    required this.reaction,
    required this.index,
    required this.enabled,
    required this.onTap,
  });
  final _Reaction reaction;
  final int index;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<_EmojiTile> createState() => _EmojiTileState();
}

class _EmojiTileState extends State<_EmojiTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.reaction;
    return GestureDetector(
      onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.enabled ? widget.onTap : null,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: r.accent.withValues(alpha: 0.4),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: r.accent.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.string(
                r.svg,
                width: 64,
                height: 64,
              )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .moveY(
                    begin: -4,
                    end: 4,
                    duration: Duration(milliseconds: 1700 + widget.index * 150),
                    curve: Curves.easeInOut,
                  )
                  .scaleXY(
                    begin: 1.0,
                    end: 1.04,
                    duration: Duration(milliseconds: 2000 + widget.index * 100),
                    curve: Curves.easeInOut,
                  ),
              const SizedBox(height: 8),
              Text(
                r.label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: r.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// In-place celebration (replaces thank-you modal)
// ──────────────────────────────────────────────────────────────
class _CelebrationOverlay extends StatefulWidget {
  const _CelebrationOverlay({required this.reaction});
  final _Reaction reaction;

  @override
  State<_CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<_CelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ringCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..forward();

  @override
  void dispose() {
    _ringCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.reaction.accent;
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accent.withValues(alpha: 0.5), width: 2),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.45),
              blurRadius: 40,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: _ringCtrl,
              builder: (ctx, _) => CustomPaint(
                size: const Size(500, 500),
                painter: _RingPainter(
                  progress: _ringCtrl.value,
                  color: accent,
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.string(
                  widget.reaction.svg,
                  width: 160,
                  height: 160,
                )
                    .animate()
                    .scale(
                      begin: const Offset(0.4, 0.4),
                      end: const Offset(1.0, 1.0),
                      duration: 500.ms,
                      curve: Curves.elasticOut,
                    ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'THANK YOU!',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 2.0,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 250.ms, duration: 300.ms)
                    .slideY(begin: 0.4, end: 0, curve: Curves.easeOutBack),
              ],
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(duration: 220.ms)
          .scale(begin: const Offset(0.9, 0.9), curve: Curves.easeOutBack),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.shortestSide / 2;

    for (var i = 0; i < 3; i++) {
      final delay = i * 0.15;
      final p = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0) continue;
      final radius = maxR * p;
      final opacity = (1.0 - p).clamp(0.0, 1.0);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = color.withValues(alpha: opacity * 0.7),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.color != color;
}

// ──────────────────────────────────────────────────────────────
// Live feedback chart
// ──────────────────────────────────────────────────────────────
class _ChartBox extends StatelessWidget {
  const _ChartBox({required this.counts, required this.maxCount});
  final Map<String, int> counts;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.insights_rounded,
                size: 16,
                color: AppColors.royalCobalt,
              ),
              const SizedBox(width: 8),
              const Text(
                'LIVE FEEDBACK',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.4,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.emeraldPop.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'TODAY',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: AppColors.emeraldPop,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Column(
              children: [
                for (var i = 0; i < _reactions.length; i++) ...[
                  Expanded(
                    child: _ChartBar(
                      reaction: _reactions[i],
                      count: counts[_reactions[i].id] ?? 0,
                      maxCount: math.max(maxCount, 1),
                    ),
                  ),
                  if (i < _reactions.length - 1) const SizedBox(height: 6),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartBar extends StatelessWidget {
  const _ChartBar({
    required this.reaction,
    required this.count,
    required this.maxCount,
  });
  final _Reaction reaction;
  final int count;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    final ratio = (count / maxCount).clamp(0.0, 1.0);

    return Row(
      children: [
        SizedBox(
          width: 30,
          child: SvgPicture.string(
            reaction.svg,
            width: 24,
            height: 24,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (ctx, c) {
              return Container(
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  width: c.maxWidth * ratio,
                  height: 22,
                  decoration: BoxDecoration(
                    color: reaction.accent,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: [
                      if (count > 0)
                        BoxShadow(
                          color: reaction.accent.withValues(alpha: 0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 30,
          child: Text(
            '$count',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: count > 0 ? reaction.accent : AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Dev tag (bottom-right corner)
// ──────────────────────────────────────────────────────────────
class _DevTag extends StatelessWidget {
  const _DevTag();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.code_rounded,
            size: 11,
            color: AppColors.textSecondary,
          ),
          SizedBox(width: 5),
          Text(
            'DEV · Your Name',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
