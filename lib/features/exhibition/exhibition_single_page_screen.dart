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
const Duration kCelebrationDuration = Duration(milliseconds: 3800);

/// Same reaction cannot be submitted twice within this window.
const Duration kSameReactionCooldown = Duration(seconds: 8);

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

// ──────────────────────────────────────────────────────────────
// Fully transparent container — no BackdropFilter, no blur.
// Background (ExhibitionStage) shows through clearly.
// ──────────────────────────────────────────────────────────────
class _TransBox extends StatelessWidget {
  const _TransBox({
    required this.child,
    this.padding,
    this.borderRadius = 20,
    this.alpha = 0.08,
    this.borderAlpha = 0.28,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final double alpha;
  final double borderAlpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: alpha),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: AppColors.borderSubtle.withValues(alpha: borderAlpha),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class ExhibitionSinglePageScreen extends ConsumerStatefulWidget {
  const ExhibitionSinglePageScreen({super.key});
  @override
  ConsumerState<ExhibitionSinglePageScreen> createState() => _ExhState();
}

class _ExhState extends ConsumerState<ExhibitionSinglePageScreen> {
  String? _celebratingId;
  bool _busy = false;

  String? _cooldownId;
  Timer? _cooldownTimer;
  final Map<String, DateTime> _lastSubmitAt = {};

  late final FeedbackController _controller = FeedbackController(ref);

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _showCooldownHint(String id) {
    HapticFeedback.heavyImpact();
    _cooldownTimer?.cancel();
    setState(() => _cooldownId = id);
    _cooldownTimer = Timer(const Duration(milliseconds: 1700), () {
      if (mounted) setState(() => _cooldownId = null);
    });
  }

  Future<void> _onEmotionTap(String id) async {
    if (_busy) return;

    // Rate-limit: same reaction once every `kSameReactionCooldown`.
    final last = _lastSubmitAt[id];
    if (last != null) {
      final remaining = kSameReactionCooldown - DateTime.now().difference(last);
      if (remaining > Duration.zero) {
        _showCooldownHint(id);
        return;
      }
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _busy = true;
      _celebratingId = id;
    });
    _lastSubmitAt[id] = DateTime.now();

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
          if (_cooldownId != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 48,
              child: Center(
                child: _CooldownPill(
                  reaction: _reactions.firstWhere(
                    (r) => r.id == _cooldownId,
                  ),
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
// Cooldown hint pill
// ──────────────────────────────────────────────────────────────
class _CooldownPill extends StatelessWidget {
  const _CooldownPill({required this.reaction});
  final _Reaction reaction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      decoration: BoxDecoration(
        color: reaction.accent.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: reaction.accent.withValues(alpha: 0.55),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.timer_outlined,
            size: 16,
            color: Colors.white,
          ),
          const SizedBox(width: 8),
          Text(
            'Just sent ${reaction.label} — please wait a moment',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 180.ms)
        .slideY(begin: 0.4, end: 0, curve: Curves.easeOutBack)
        .scaleXY(begin: 0.9, end: 1.0, curve: Curves.easeOutBack);
  }
}

// ──────────────────────────────────────────────────────────────
// Bigger, transparent brand bar
// ──────────────────────────────────────────────────────────────
class _BrandBar extends StatelessWidget {
  const _BrandBar();
  @override
  Widget build(BuildContext context) {
    return _TransBox(
      alpha: 0.10,
      borderAlpha: 0.30,
      borderRadius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.borderSubtle.withValues(alpha: 0.4),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                _kUcstLogoUrl,
                width: 76,
                height: 76,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const SizedBox(
                  width: 76,
                  height: 76,
                  child: Icon(
                    Icons.school_rounded,
                    color: AppColors.royalCobalt,
                    size: 44,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'University of Computer Studies',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.6,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'TAUNGOO  ·  UCSTGO',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                  letterSpacing: 2.0,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.emeraldPop.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.emeraldPop.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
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
                const SizedBox(width: 10),
                const Text(
                  'SHOWCASE LIVE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.emeraldPop,
                    letterSpacing: 1.6,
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.royalCobalt.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: AppColors.royalCobalt.withValues(alpha: 0.45),
            ),
          ),
          child: const Text(
            'PROJECT SHOW 2025',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.royalCobalt,
              letterSpacing: 1.5,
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
              fontSize: 15,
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
// Emoji box (transparent, no blur)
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

    return _TransBox(
      alpha: 0.06,
      borderAlpha: 0.28,
      padding: const EdgeInsets.all(12),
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
        scale: _pressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: r.accent.withValues(alpha: 0.55),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: r.accent.withValues(alpha: 0.10),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.string(r.svg, width: 64, height: 64)
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .moveY(
                    begin: -4,
                    end: 4,
                    duration:
                        Duration(milliseconds: 1700 + widget.index * 150),
                    curve: Curves.easeInOut,
                  )
                  .scaleXY(
                    begin: 1.0,
                    end: 1.04,
                    duration:
                        Duration(milliseconds: 2000 + widget.index * 100),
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
// Celebration overlay (transparent, longer, more particles)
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
    duration: const Duration(milliseconds: 1400),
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
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accent.withValues(alpha: 0.70), width: 2),
          gradient: RadialGradient(
            radius: 0.95,
            colors: [
              accent.withValues(alpha: 0.32),
              AppColors.surface.withValues(alpha: 0.55),
            ],
            stops: const [0.0, 0.72],
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.55),
              blurRadius: 48,
              spreadRadius: 6,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            LayoutBuilder(
              builder: (ctx, c) => AnimatedBuilder(
                animation: _ringCtrl,
                builder: (ctx2, _) => CustomPaint(
                  size: Size(c.maxWidth, c.maxHeight),
                  painter: _RingPainter(
                    progress: _ringCtrl.value,
                    color: accent,
                  ),
                ),
              ),
            ),
            _ParticleBurst(color: accent, seed: widget.reaction.id.hashCode),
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
                      duration: 600.ms,
                      curve: Curves.elasticOut,
                    )
                    .then()
                    .rotate(
                      begin: -0.04,
                      end: 0.04,
                      duration: 900.ms,
                      curve: Curves.easeInOut,
                    )
                    .then()
                    .rotate(
                      begin: 0.04,
                      end: -0.04,
                      duration: 900.ms,
                      curve: Curves.easeInOut,
                    ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.55),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Text(
                    'THANK YOU!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 2.4,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 250.ms, duration: 300.ms)
                    .slideY(
                      begin: 0.4,
                      end: 0,
                      curve: Curves.easeOutBack,
                    )
                    .then()
                    .shimmer(duration: 1200.ms, color: Colors.white),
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

// ──────────────────────────────────────────────────────────────
// Particle burst
// ──────────────────────────────────────────────────────────────
class _ParticleBurst extends StatelessWidget {
  const _ParticleBurst({required this.color, required this.seed});
  final Color color;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final rng = math.Random(seed);
    return IgnorePointer(
      child: SizedBox.expand(
        child: Stack(
          alignment: Alignment.center,
          children: [
            for (var i = 0; i < 22; i++) _buildParticle(rng, i),
          ],
        ),
      ),
    );
  }

  Widget _buildParticle(math.Random rng, int i) {
    final angle = (i / 22) * 2 * math.pi + (rng.nextDouble() - 0.5) * 0.7;
    final distance = 70 + rng.nextDouble() * 90;
    final dx = math.cos(angle) * distance;
    final dy = math.sin(angle) * distance;
    final size = 5.0 + rng.nextDouble() * 7;
    final isCircle = rng.nextBool();
    final delay = (rng.nextDouble() * 300).toInt();
    final rotation = (rng.nextDouble() - 0.5) * 6;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 1100 + delay),
      curve: Curves.easeOutCubic,
      builder: (ctx, value, _) {
        return Transform.translate(
          offset: Offset(dx * value, dy * value),
          child: Transform.rotate(
            angle: rotation * value,
            child: Opacity(
              opacity: (1 - value).clamp(0.0, 1.0),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: color,
                  shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius: isCircle ? null : BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        );
      },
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

    for (var i = 0; i < 4; i++) {
      final delay = i * 0.12;
      final p = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0) continue;
      final radius = maxR * p;
      final opacity = (1.0 - p).clamp(0.0, 1.0);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 - i * 0.4
          ..color = color.withValues(alpha: opacity * 0.75),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.color != color;
}

// ──────────────────────────────────────────────────────────────
// Live feedback chart (transparent)
// ──────────────────────────────────────────────────────────────
class _ChartBox extends StatelessWidget {
  const _ChartBox({required this.counts, required this.maxCount});
  final Map<String, int> counts;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    return _TransBox(
      alpha: 0.06,
      borderAlpha: 0.28,
      padding: const EdgeInsets.all(14),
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
                  color: AppColors.emeraldPop.withValues(alpha: 0.18),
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
                      key: ValueKey(_reactions[i].id),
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

class _ChartBar extends StatefulWidget {
  const _ChartBar({
    super.key,
    required this.reaction,
    required this.count,
    required this.maxCount,
  });
  final _Reaction reaction;
  final int count;
  final int maxCount;

  @override
  State<_ChartBar> createState() => _ChartBarState();
}

class _ChartBarState extends State<_ChartBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  bool _pulse = false;
  Timer? _pulseTimer;

  @override
  void didUpdateWidget(covariant _ChartBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count > oldWidget.count) {
      _pulseTimer?.cancel();
      setState(() => _pulse = true);
      _pulseTimer = Timer(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => _pulse = false);
      });
    }
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.reaction.accent;
    final rawRatio = widget.count == 0
        ? 0.0
        : (widget.count / widget.maxCount).clamp(0.0, 1.0);

    return Row(
      children: [
        SizedBox(
          width: 30,
          child: SvgPicture.string(
            widget.reaction.svg,
            width: 24,
            height: 24,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (ctx, c) {
              // Ensure any non-zero count renders at least 10px wide,
              // so small values (e.g. CURIOUS with 1) stay visible.
              final minBar = widget.count > 0 ? 10.0 : 0.0;
              final targetW =
                  math.max(c.maxWidth * rawRatio, minBar);

              return Container(
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: AppColors.borderSubtle.withValues(alpha: 0.30),
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      width: targetW,
                      height: 22,
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(11),
                        boxShadow: [
                          if (widget.count > 0)
                            BoxShadow(
                              color: accent.withValues(
                                alpha: _pulse ? 0.85 : 0.45,
                              ),
                              blurRadius: _pulse ? 20 : 10,
                              spreadRadius: _pulse ? 3 : 0,
                            ),
                        ],
                      ),
                    ),
                    if (targetW > 4)
                      Positioned(
                        left: 0,
                        top: 0,
                        width: targetW,
                        height: 22,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: AnimatedBuilder(
                            animation: _shimmer,
                            builder: (ctx3, _) {
                              final t = _shimmer.value;
                              return Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.transparent,
                                      Colors.white.withValues(alpha: 0.40),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.42, 0.5, 0.58],
                                    begin: Alignment(-3 + t * 4, 0),
                                    end: Alignment(-1 + t * 4, 0),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    if (_pulse)
                      Positioned(
                        left: math.max(0, targetW - 18),
                        top: -14,
                        child: IgnorePointer(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.5),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Text(
                              '+1',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          )
                              .animate()
                              .fadeIn(duration: 200.ms)
                              .slideY(
                                begin: 0.6,
                                end: -0.4,
                                duration: 900.ms,
                                curve: Curves.easeOutCubic,
                              )
                              .fadeOut(
                                delay: 500.ms,
                                duration: 400.ms,
                              ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 32,
          child: AnimatedScale(
            scale: _pulse ? 1.28 : 1.0,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutBack,
            child: Text(
              '${widget.count}',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: widget.count > 0
                    ? accent
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Dev tag
// ──────────────────────────────────────────────────────────────
class _DevTag extends StatelessWidget {
  const _DevTag();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.borderSubtle.withValues(alpha: 0.6),
        ),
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
            'DEV · Soe Moe Naing',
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
