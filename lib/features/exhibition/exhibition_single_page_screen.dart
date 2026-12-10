import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/exhibition_stage.dart';
import '../feedback/feedback_controller.dart';
import 'feedback_counts_store.dart';
import 'dart:math' as math;

const Duration kCelebrationDuration = Duration(milliseconds: 1400);
const Duration kSameReactionCooldown = Duration(seconds: 8);

const String _kBrandFont = 'Poppins';

// ──────────────────────────────────────────────────────────────
// Compact count formatter — prevents overflow past 999
// ──────────────────────────────────────────────────────────────
String _formatCount(int n) {
  if (n < 1000) return '$n';
  if (n < 1000000) {
    final k = n / 1000;
    if (k >= 100) return '${k.round()}K';
    final s = k.toStringAsFixed(1);
    return '${_trimZero(s)}K';
  }
  if (n < 1000000000) {
    final m = n / 1000000;
    if (m >= 100) return '${m.round()}M';
    final s = m.toStringAsFixed(1);
    return '${_trimZero(s)}M';
  }
  final b = n / 1000000000;
  if (b >= 100) return '${b.round()}B';
  final s = b.toStringAsFixed(1);
  return '${_trimZero(s)}B';
}

String _trimZero(String s) =>
    s.endsWith('.0') ? s.substring(0, s.length - 2) : s;

// ──────────────────────────────────────────────────────────────
// Reactions — 5 only
// ──────────────────────────────────────────────────────────────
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
  _Reaction(
    id: 'loved_show',
    label: 'LOVE',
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
    label: 'WOW',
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
    label: 'NICE',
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
    label: 'INSPIRE',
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
    id: 'bad_experience',
    label: 'BAD',
    accent: AppColors.royalCobalt,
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

const List<Color> _chartColors = [
  Color(0xFFFA5252), // LOVE
  Color(0xFFF59F00), // WOW
  Color(0xFF15AABF), // NICE
  Color(0xFF40C057), // INSPIRE
  Color(0xFF5C5CE6), // BAD
];

// ──────────────────────────────────────────────────────────────
// Transparent container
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

// ──────────────────────────────────────────────────────────────
// Screen
// ──────────────────────────────────────────────────────────────
class ExhibitionSinglePageScreen extends ConsumerStatefulWidget {
  const ExhibitionSinglePageScreen({super.key});
  @override
  ConsumerState<ExhibitionSinglePageScreen> createState() => _ExhState();
}

class _ExhState extends ConsumerState<ExhibitionSinglePageScreen> {
  final Map<String, DateTime> _lastSubmitAt = {};
  late final FeedbackController _controller = FeedbackController(ref);

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    _controller.dispose();
    super.dispose();
  }

  DateTime? _cooldownUntilFor(String id) {
    final last = _lastSubmitAt[id];
    if (last == null) return null;
    final until = last.add(kSameReactionCooldown);
    return DateTime.now().isBefore(until) ? until : null;
  }

  /// Increment immediately for snappy UI. Errors are swallowed —
  /// the backend submit below is the source of truth.
  void _optimisticIncrement(String id) {
    ref
        .read(feedbackCountsProvider.notifier)
        .increment(id)
        .then((_) {}, onError: (Object _, StackTrace __) {});
  }

  Future<void> _onEmotionTap(String id) async {
    _lastSubmitAt[id] = DateTime.now();
    _controller.selectReaction(id);

    // ⚡ Optimistic: count bumps NOW, not after submit round-trip.
    _optimisticIncrement(id);

    bool saved = false;
    try {
      await _controller.submit(
        isMounted: () => mounted,
        onSaved: () async => saved = true,
      );
    } catch (_) {
      saved = false;
    }

    // If you have a decrement() on the notifier, roll back here on !saved:
    //   if (mounted && !saved) { notifier.decrement(id); }
    // saved is intentionally kept for that future hook.
    if (!mounted) return;
    if (!saved) {
      // no-op (best effort)
    }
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
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
              child: Column(
                children: [
                  // 1) BRAND — bigger logo + bolder name
                  const _BrandBar()
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: -0.12, end: 0),

                  const SizedBox(height: 6),

                  // 2) CHARTS — visible, compact
                  Expanded(
                    flex: 2,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _BarChartBox(
                            counts: counts,
                            maxCount: maxCount,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: _PieChartBox(counts: counts)),
                      ],
                    )
                        .animate()
                        .fadeIn(delay: 200.ms, duration: 400.ms),
                  ),

                  const SizedBox(height: 6),

                  // 3) EMOJIS — smaller, tighter, at bottom
                  Expanded(
                    flex: 2,
                    child: _EmojiRow(
                      cooldownUntilFor: _cooldownUntilFor,
                      onTap: _onEmotionTap,
                    )
                        .animate()
                        .fadeIn(delay: 120.ms, duration: 400.ms)
                        .slideY(begin: 0.1, end: 0),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(right: 10, bottom: 6, child: _DevTag()),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Brand bar — column layout, LARGER, centered
// ──────────────────────────────────────────────────────────────
// ──────────────────────────────────────────────────────────────
// Brand bar — curved university name ON TOP, logo BELOW
// ──────────────────────────────────────────────────────────────
class _BrandBar extends StatelessWidget {
  const _BrandBar();

  static const double _logoSize = 150;
  static const double _arcAngle = 1.92; // Wide sweep so a 150px logo nests inside

  @override
  Widget build(BuildContext context) {
    const arcStyle = TextStyle(
      fontFamily: _kBrandFont,
      fontFamilyFallback: ['Roboto', 'Inter', 'Helvetica'],
      fontSize: 32,
      fontWeight: FontWeight.w900,
      color: AppColors.textPrimary,
      letterSpacing: 0.8,
      height: 1.05,
    );

    return _TransBox(
      alpha: 0.10,
      borderAlpha: 0.30,
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── 1 & 2. Full-size 32px arc + 150px logo nested inside ──
          _CurvedBadgeLogo(
            text: 'University of Computer Studies, Taungoo',
            arcAngle: _arcAngle,
            style: arcStyle,
            logoSize: _logoSize,
          ),
          const SizedBox(height: 5),

          // ── 3. Subtitle + LIVE badge ─────────────────────────────
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'UCSTGO  ·  SCIENCE FAIR 2026',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.emeraldPop.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppColors.emeraldPop.withValues(alpha: 0.55),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.emeraldPop,
                        shape: BoxShape.circle,
                      ),
                    )
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .scaleXY(
                          begin: 0.6,
                          end: 1.3,
                          duration: 1000.ms,
                          curve: Curves.easeInOut,
                        ),
                    const SizedBox(width: 5),
                    const Text(
                      'LIVE',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: AppColors.emeraldPop,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CurvedBadgeLogo extends StatelessWidget {
  const _CurvedBadgeLogo({
    required this.text,
    required this.style,
    required this.arcAngle,
    required this.logoSize,
  });

  final String text;
  final TextStyle style;
  final double arcAngle;
  final double logoSize;

  @override
  Widget build(BuildContext context) {
    final painter = _ArcTextPainter(
      text: text,
      style: style,
      arcAngle: arcAngle,
    );
    final arcSize = painter.naturalSize;
    painter.dispose();

    // Tucks the logo into the arch while leaving room for the text baseline
    // Larger value = pushed further downward
final double logoTop = (arcSize.height * 0.35).clamp(36.0, arcSize.height * 0.9);
final double totalHeight = math.max(arcSize.height, logoTop + logoSize + 8);
    final double totalWidth = math.max(arcSize.width, logoSize + 32);

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: totalWidth,
        height: totalHeight,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            SizedBox(
              width: arcSize.width,
              height: arcSize.height,
              child: CustomPaint(
                painter: _ArcTextPainter(
                  text: text,
                  style: style,
                  arcAngle: arcAngle,
                ),
              ),
            ),
            Positioned(
              top: logoTop,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.borderSubtle.withValues(alpha: 0.4),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.royalCobalt.withValues(alpha: 0.15),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: Image.asset(
                    'assets/images/Logo_ucst.png',
                    width: logoSize,
                    height: logoSize,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => SizedBox(
                      width: logoSize,
                      height: logoSize,
                      child: const Icon(
                        Icons.school_rounded,
                        color: AppColors.royalCobalt,
                        size: 50,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArcTextPainter extends CustomPainter {
  _ArcTextPainter({
    required this.text,
    required this.style,
    required this.arcAngle,
  });

  final String text;
  final TextStyle style;
  final double arcAngle;

  late final List<TextPainter> _chars = _buildChars();
  late final double _lineHeight =
      _chars.isEmpty ? 0.0 : _chars.map((p) => p.height).reduce(math.max);
  late final double _totalWidth =
      _chars.fold<double>(0.0, (sum, p) => sum + p.width);

  double get _radius => arcAngle == 0 ? 1e6 : _totalWidth / arcAngle;
  double get _halfAngle => arcAngle / 2;

  List<TextPainter> _buildChars() => [
        for (final ch in text.characters)
          TextPainter(
            text: TextSpan(text: ch, style: style),
            textDirection: TextDirection.ltr,
          )..layout(),
      ];

  Size get naturalSize {
    final r = _radius;
    final w = 2 * r * math.sin(_halfAngle) + _lineHeight;
    final h = r * (1 - math.cos(_halfAngle)) + _lineHeight * 1.2;
    return Size(w, h);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final r = _radius;
    final cx = size.width / 2;
    final cy = size.height - _lineHeight * 0.5 + r * math.cos(_halfAngle);

    var travelled = 0.0;
    for (final tp in _chars) {
      final mid = travelled + tp.width / 2;
      final theta = -_halfAngle + mid / r;
      final x = cx + r * math.sin(theta);
      final y = cy - r * math.cos(theta);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(theta);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();

      travelled += tp.width;
    }
  }

  void dispose() {
    for (final tp in _chars) {
      tp.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _ArcTextPainter old) =>
      old.text != text || old.style != style || old.arcAngle != arcAngle;
}
class _EmojiRow extends StatelessWidget {
  const _EmojiRow({
    required this.cooldownUntilFor,
    required this.onTap,
  });

  final DateTime? Function(String) cooldownUntilFor;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return _TransBox(
      alpha: 0.045,
      borderAlpha: 0.18,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 3,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < _reactions.length; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: i == _reactions.length - 1 ? 0 : 2,
                ),
                child: _ReactionButton(
                  reaction: _reactions[i],
                  index: i,
                  cooldownUntil: cooldownUntilFor(_reactions[i].id),
                  onTap: () => onTap(_reactions[i].id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}



// ──────────────────────────────────────────────────────────────
// Threshold & amount helpers (optional)
// ──────────────────────────────────────────────────────────────
/// Maps a tap/combo counter through ascending thresholds into an amount multiplier.
double amountFromThresholds(
  int count, {
  List<int> thresholds = const [1, 3, 7, 15],
  List<double> amounts = const [0.85, 1.15, 1.45, 1.8],
}) {
  assert(thresholds.length == amounts.length && thresholds.isNotEmpty);
  var result = amounts.first;
  for (var i = 0; i < thresholds.length; i++) {
    if (count >= thresholds[i]) {
      result = amounts[i];
    }
  }
  return result;
}

// ──────────────────────────────────────────────────────────────
// Reaction button — in-place jump / pop / ring / particles
// ──────────────────────────────────────────────────────────────

class _ReactionButton extends StatefulWidget {
  final double amount = 1.0;
  const _ReactionButton({
    
    required this.reaction,
    required this.index,
    required this.cooldownUntil,
    required this.onTap,
  });

  final _Reaction reaction;
  final int index;
  final DateTime? cooldownUntil;
  final VoidCallback onTap;

  @override
  State<_ReactionButton> createState() => _ReactionButtonState();
}

class _ReactionButtonState extends State<_ReactionButton>
    with TickerProviderStateMixin {
  late final AnimationController _jumpCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 780),
  );

  late final AnimationController _burstCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  late final AnimationController _ringCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  );

  late final AnimationController _shakeCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );

  bool _pressed = false;
  double _activeAmount = 1.0;
  int _burstNonce = 0;

  Timer? _cooldownTimer;
  int _cooldownSeconds = 0;

  @override
  void dispose() {
    _cooldownTimer?.cancel();

    _jumpCtrl.dispose();
    _burstCtrl.dispose();
    _ringCtrl.dispose();
    _shakeCtrl.dispose();

    super.dispose();
  }

  // ──────────────────────────────────────────────────────────────
  // Cooldown feedback
  // ──────────────────────────────────────────────────────────────

  void _showCooldownError(DateTime until) {
    _cooldownTimer?.cancel();

    void updateCountdown() {
      if (!mounted) return;

      final remaining = until.difference(DateTime.now()).inSeconds;

      if (remaining <= 0) {
        _cooldownTimer?.cancel();

        setState(() {
          _cooldownSeconds = 0;
        });

        return;
      }

      setState(() {
        _cooldownSeconds = remaining;
      });
    }

    updateCountdown();

    _cooldownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => updateCountdown(),
    );
  }

  // ──────────────────────────────────────────────────────────────
  // Reaction handling
  // ──────────────────────────────────────────────────────────────

  void _handleTap() {
    final until = widget.cooldownUntil;

    if (until != null && DateTime.now().isBefore(until)) {
      HapticFeedback.heavyImpact();

      _shakeCtrl.forward(from: 0);
      _showCooldownError(until);

      return;
    }

    _cooldownTimer?.cancel();

    if (_cooldownSeconds != 0) {
      setState(() => _cooldownSeconds = 0);
    }

    _activeAmount = widget.amount.clamp(0.4, 2.2);
    _burstNonce++;

    if (_activeAmount >= 1.4) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.mediumImpact();
    }

    _jumpCtrl.forward(from: 0);
    _burstCtrl.forward(from: 0);
    _ringCtrl.forward(from: 0);

    widget.onTap();
  }

  // ──────────────────────────────────────────────────────────────
  // Celebration animations
  // ──────────────────────────────────────────────────────────────

  double _popScale(double t) {
    if (t <= 0 || t >= 1) return 1.0;

    if (t < 0.35) {
      final up = Curves.easeOutBack.transform(t / 0.35);
      return 1.0 + (up * 0.34 * _activeAmount);
    }

    final settle = Curves.easeOut.transform((t - 0.35) / 0.65);

    final overshoot =
        math.sin(settle * math.pi * 1.5) *
        (1.0 - settle) *
        0.12;

    return 1.0 +
        ((1.0 - settle) * 0.34 * _activeAmount) +
        overshoot;
  }

  double _jumpOffsetY(double t) {
    if (t <= 0 || t >= 1) return 0.0;

    final arc = math.sin(math.pow(t, 0.85) * math.pi);

    return -arc * (26.0 + 10.0 * _activeAmount);
  }

  double _celebrationTilt(double t) {
    if (t <= 0 || t >= 1) return 0.0;

    final dir = widget.index.isEven ? 1.0 : -1.0;

    return math.sin(t * math.pi * 2) *
        (1.0 - t) *
        0.14 *
        dir *
        _activeAmount;
  }

  // ──────────────────────────────────────────────────────────────
  // Compact cooldown message
  // ──────────────────────────────────────────────────────────────

  Widget _buildCooldownMessage() {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.25),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: _cooldownSeconds <= 0
            ? const SizedBox(
                key: ValueKey('cooldown-hidden'),
                height: 0,
              )
            : Padding(
                key: ValueKey('cooldown-active'),
                padding: const EdgeInsets.only(top: 3),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF7043)
                        .withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.lock_clock_rounded,
                        size: 9,
                        color: Color(0xFFFF8A65),
                      ),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          'Wait ${_cooldownSeconds}s',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFFF8A65),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────────
  // Main UI
  // ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final accent = widget.reaction.accent;
    final effectiveAmount = widget.amount.clamp(0.4, 2.2);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: _handleTap,
      child: LayoutBuilder(
        builder: (ctx, c) {
          final size = math.min(
            math.min(c.maxWidth, c.maxHeight),
            92.0,
          );

          final svgSize = size * 0.74;
          final labelSize = math.max(9.0, size * 0.11);

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: size,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    // 1. Expanding shockwave ring
                    IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _ringCtrl,
                        builder: (_, __) {
                          final v = _ringCtrl.value;

                          if (v <= 0 || v >= 1) {
                            return const SizedBox.shrink();
                          }

                          final eased =
                              Curves.easeOutCubic.transform(v);

                          final r = 24.0 +
                              eased *
                                  (36.0 + 18.0 * _activeAmount);

                          final stroke =
                              (2.8 *
                                      _activeAmount.clamp(0.8, 1.6)) *
                                  (1.0 - v);

                          return Container(
                            width: r * 2,
                            height: r * 2,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: accent.withValues(
                                  alpha: ((1.0 - v) * 0.85)
                                      .clamp(0.0, 1.0),
                                ),
                                width: stroke.clamp(0.8, 5.0),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // 2. Emoji + label + jump + shake
                    AnimatedBuilder(
                      animation: Listenable.merge([
                        _jumpCtrl,
                        _shakeCtrl,
                      ]),
                      builder: (_, child) {
                        final jt = _jumpCtrl.value;
                        final st = _shakeCtrl.value;

                        final jumpDy = _jumpOffsetY(jt);
                        final pop = _popScale(jt);
                        final tilt = _celebrationTilt(jt);

                        final shakeDx = st == 0
                            ? 0.0
                            : math.sin(st * math.pi * 8) *
                                5.5 *
                                (1.0 - st);

                        final pressScale = _pressed ? 0.9 : 1.0;

                        return Transform.translate(
                          offset: Offset(shakeDx, jumpDy),
                          child: Transform.rotate(
                            angle: tilt,
                            child: Transform.scale(
                              scale: pop * pressScale,
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: svgSize,
                            height: svgSize,
                            child: SvgPicture.string(
                              widget.reaction.svg,
                            )
                                .animate(
                                  onPlay: (c) =>
                                      c.repeat(reverse: true),
                                )
                                .moveY(
                                  begin: -2.5,
                                  end: 2.5,
                                  duration: Duration(
                                    milliseconds:
                                        1500 + widget.index * 140,
                                  ),
                                  curve: Curves.easeInOut,
                                )
                                .scaleXY(
                                  begin: 1.0,
                                  end: 1.04,
                                  duration: Duration(
                                    milliseconds:
                                        1900 + widget.index * 110,
                                  ),
                                  curve: Curves.easeInOut,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.reaction.label,
                            style: TextStyle(
                              fontSize: labelSize,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 3. Particle burst
                    IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _burstCtrl,
                        builder: (_, __) {
                          if (_burstCtrl.value <= 0 ||
                              _burstCtrl.value >= 1) {
                            return const SizedBox.shrink();
                          }

                          return _MiniBurst(
                            progress: _burstCtrl.value,
                            color: accent,
                            seed: widget.reaction.id.hashCode ^
                                _burstNonce,
                            amount: effectiveAmount,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // 4. Cooldown feedback
              _buildCooldownMessage(),
            ],
          );
        },
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Mini particle burst
// ──────────────────────────────────────────────────────────────


// ──────────────────────────────────────────────────────────────
// Celebratory Particle Burst
// ──────────────────────────────────────────────────────────────
class _MiniBurst extends StatelessWidget {
  const _MiniBurst({
    required this.progress,
    required this.color,
    required this.seed, required double amount,
  });

  final double progress;
  final Color color;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: 180,
        height: 180,
        child: CustomPaint(
          painter: _BurstPainter(
            progress: progress.clamp(0.0, 1.0),
            baseColor: color,
            seed: seed,
          ),
        ),
      ),
    );
  }
}

enum _ParticleType { circle, confetti, sparkle, streak }

class _BurstPainter extends CustomPainter {
  _BurstPainter({
    required this.progress,
    required this.baseColor,
    required this.seed,
  });

  final double progress;
  final Color baseColor;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final rng = math.Random(seed);

    // Explosive outward curve (fast pop, gentle slow-down)
    final burstEase = Curves.easeOutCubic.transform(progress);
    // Gravity curve (accelerates downward over time)
    final gravityOffset = math.pow(progress, 2.2) * 34.0;

    // 1. Celebratory Shockwave Ring (fades out early)
    if (progress < 0.55) {
      final ringProgress = progress / 0.55;
      final ringEase = Curves.easeOutQuad.transform(ringProgress);
      final ringPaint = Paint()
        ..color = baseColor.withValues(alpha: (1.0 - ringProgress) * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (1.0 - ringProgress) * 3.5;

      canvas.drawCircle(center, 12.0 + ringEase * 48.0, ringPaint);
    }

    // Build a lively palette from the base color
    final hsl = HSLColor.fromColor(baseColor);
    final palette = [
      baseColor,
      hsl.withLightness((hsl.lightness + 0.22).clamp(0.0, 1.0)).toColor(),
      hsl.withLightness((hsl.lightness - 0.12).clamp(0.0, 1.0)).toColor(),
      hsl.withHue((hsl.hue + 25) % 360).toColor(), // Subtle celebratory accent
    ];

    // 2. Render 36 dense particles
    const particleCount = 36;
    for (var i = 0; i < particleCount; i++) {
      // Distribute evenly around 360° with organic jitter
      final baseAngle = (i / particleCount) * 2 * math.pi;
      final angle = baseAngle + (rng.nextDouble() - 0.5) * 0.45;

      // Mix inner filler particles and outer high-velocity particles
      final isOuter = i % 3 != 0;
      final maxDist = isOuter
          ? 42.0 + rng.nextDouble() * 44.0
          : 14.0 + rng.nextDouble() * 32.0;

      final dist = maxDist * burstEase;
      final dx = center.dx + math.cos(angle) * dist;
      final dy = center.dy + math.sin(angle) * dist - (burstEase * 14.0) + gravityOffset;

      // Pop-in scale, then shrink gently at the very end
      final scale = progress < 0.15
          ? (progress / 0.15)
          : (1.0 - math.pow(progress, 3) * 0.45);

      // Hold full brightness longer before fading out
      final opacity = progress < 0.65
          ? 1.0
          : (1.0 - ((progress - 0.65) / 0.35)).clamp(0.0, 1.0);

      final particleColor = palette[rng.nextInt(palette.length)]
          .withValues(alpha: opacity);

      final type = _ParticleType.values[rng.nextInt(_ParticleType.values.length)];
      final particleSize = (3.2 + rng.nextDouble() * 4.8) * scale;
      final spin = (rng.nextDouble() - 0.5) * 8.0 * progress;

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(angle + spin);

      final paint = Paint()..color = particleColor;

      switch (type) {
        case _ParticleType.circle:
          canvas.drawCircle(Offset.zero, particleSize * 0.55, paint);
          break;

        case _ParticleType.confetti:
          // Fluttering rectangular confetti
          final flutter = math.cos(progress * 14.0 + i);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: particleSize * 1.35,
                height: (particleSize * 0.65 * flutter.abs()).clamp(1.5, particleSize),
              ),
              const Radius.circular(1.5),
            ),
            paint,
          );
          break;

        case _ParticleType.sparkle:
          // 4-point celebratory star
          _drawStar(canvas, particleSize * 0.85, paint);
          break;

        case _ParticleType.streak:
          // Fast-moving light trail aligned to travel angle
          canvas.rotate(-spin); // Align strictly to trajectory
          paint
            ..strokeWidth = 2.0 * scale
            ..strokeCap = StrokeCap.round;
          final streakLen = (1.0 - progress) * 10.0;
          canvas.drawLine(Offset(-streakLen, 0), Offset.zero, paint);
          break;
      }

      canvas.restore();
    }
  }

  void _drawStar(Canvas canvas, double radius, Paint paint) {
    final path = Path();
    final inner = radius * 0.32;
    for (var i = 0; i < 8; i++) {
      final r = i.isEven ? radius : inner;
      final a = (i * math.pi) / 4;
      final x = math.cos(a) * r;
      final y = math.sin(a) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.baseColor != baseColor ||
        oldDelegate.seed != seed;
  }
}

// ──────────────────────────────────────────────────────────────
// Bar chart — compact + compact count formatting
// ──────────────────────────────────────────────────────────────
class _BarChartBox extends StatelessWidget {
  const _BarChartBox({required this.counts, required this.maxCount});
  final Map<String, int> counts;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    return _TransBox(
      alpha: 0.06,
      borderAlpha: 0.28,
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionHeader(
            icon: Icons.insights_rounded,
            label: 'LIVE FEEDBACK',
            badgeText: 'TODAY',
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Column(
              children: [
                for (var i = 0; i < _reactions.length; i++) ...[
                  Expanded(
                    child: _ChartBar(
                      key: ValueKey(_reactions[i].id),
                      reaction: _reactions[i],
                      chartColor: _chartColors[i],
                      count: counts[_reactions[i].id] ?? 0,
                      maxCount: math.max(maxCount, 1),
                    ),
                  ),
                  if (i < _reactions.length - 1) const SizedBox(height: 2),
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
    required this.chartColor,
    required this.count,
    required this.maxCount,
  });
  final _Reaction reaction;
  final Color chartColor;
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
    final accent = widget.chartColor;
    final rawRatio = widget.count == 0
        ? 0.0
        : (widget.count / widget.maxCount).clamp(0.0, 1.0);

    return Row(
      children: [
        SizedBox(
          width: 22,
          child: SvgPicture.string(
            widget.reaction.svg,
            width: 16,
            height: 16,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: LayoutBuilder(
            builder: (ctx, c) {
              final minBar = widget.count > 0 ? 10.0 : 0.0;
              final targetW = math.max(c.maxWidth * rawRatio, minBar);
              return Container(
                height: math.min(14.0, c.maxHeight),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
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
                      height: math.min(14.0, c.maxHeight),
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(8),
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
                        height: math.min(14.0, c.maxHeight),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: AnimatedBuilder(
                            animation: _shimmer,
                            builder: (_, __) {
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
                        top: -16,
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
                              .fadeOut(delay: 500.ms, duration: 400.ms),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 6),
        // Fixed-width count slot + FittedBox → never overflows
        SizedBox(
          width: 34,
          child: AnimatedScale(
            scale: _pulse ? 1.28 : 1.0,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutBack,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                _formatCount(widget.count),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color:
                      widget.count > 0 ? accent : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Pie chart
// ──────────────────────────────────────────────────────────────
class _PieChartBox extends StatelessWidget {
  const _PieChartBox({required this.counts});
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    return _TransBox(
      alpha: 0.06,
      borderAlpha: 0.28,
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionHeader(
            icon: Icons.donut_large_rounded,
            label: 'DISTRIBUTION',
            badgeText: 'LIVE',
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: _AnimatedPieChart(counts: counts),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < _reactions.length; i++) ...[
                        _PieLegendRow(
                          reaction: _reactions[i],
                          color: _chartColors[i],
                          count: counts[_reactions[i].id] ?? 0,
                        ),
                        const SizedBox(height: 2),
                      ],
                    ],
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

class _PieLegendRow extends StatelessWidget {
  const _PieLegendRow({
    required this.reaction,
    required this.color,
    required this.count,
  });
  final _Reaction reaction;
  final Color color;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            reaction.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
              letterSpacing: 0.4,
            ),
          ),
        ),
        SizedBox(
          width: 32,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              _formatCount(count),
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                color: count > 0 ? color : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AnimatedPieChart extends StatefulWidget {
  const _AnimatedPieChart({required this.counts});
  final Map<String, int> counts;

  @override
  State<_AnimatedPieChart> createState() => _AnimatedPieChartState();
}

class _AnimatedPieChartState extends State<_AnimatedPieChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void didUpdateWidget(covariant _AnimatedPieChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!mapEquals(oldWidget.counts, widget.counts)) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.counts.values.fold<int>(0, (a, b) => a + b);
    final values =
        _reactions.map((r) => (widget.counts[r.id] ?? 0).toDouble()).toList();

    return LayoutBuilder(
      builder: (ctx, c) {
        final size = math.min(c.maxWidth, c.maxHeight);
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _ctrl,
                builder: (_, __) => CustomPaint(
                  size: Size(size, size),
                  painter: _PieChartPainter(
                    values: values,
                    colors: _chartColors,
                    progress: _ctrl.value,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _ctrl,
                    builder: (_, __) => FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _formatCount((total * _ctrl.value).round()),
                        style: TextStyle(
                          fontSize: size * 0.20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    'VOTES',
                    style: TextStyle(
                      fontSize: size * 0.07,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                      letterSpacing: 1.4,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PieChartPainter extends CustomPainter {
  _PieChartPainter({
    required this.values,
    required this.colors,
    required this.progress,
  });
  final List<double> values;
  final List<Color> colors;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final total = values.fold(0.0, (a, b) => a + b);

    if (total == 0) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.borderSubtle,
      );
      return;
    }

    double startAngle = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      if (values[i] == 0) continue;
      final sweep = (values[i] / total) * 2 * math.pi * progress;
      canvas.drawArc(rect, startAngle, sweep, true, Paint()..color = colors[i]);
      startAngle += sweep;
    }

    canvas.drawCircle(
      center,
      radius * 0.56,
      Paint()..color = AppColors.surface,
    );
    canvas.drawCircle(
      center,
      radius * 0.56,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.borderSubtle.withValues(alpha: 0.4),
    );
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter old) {
    if (old.progress != progress) return true;
    if (old.values.length != values.length) return true;
    for (var i = 0; i < values.length; i++) {
      if (old.values[i] != values[i]) return true;
    }
    return false;
  }
}

// ──────────────────────────────────────────────────────────────
// Section header
// ──────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.label,
    required this.badgeText,
  });
  final IconData icon;
  final String label;
  final String badgeText;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: AppColors.royalCobalt),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            color: AppColors.textSecondary,
            letterSpacing: 1.4,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.emeraldPop.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            badgeText,
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              color: AppColors.emeraldPop,
              letterSpacing: 1.0,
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
          Icon(Icons.code_rounded, size: 10, color: AppColors.textSecondary),
          SizedBox(width: 4),
          Text(
            'DEV · Soe Moe Naing',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 0.9,
            ),
          ),
        ],
      ),
    );
  }
}
