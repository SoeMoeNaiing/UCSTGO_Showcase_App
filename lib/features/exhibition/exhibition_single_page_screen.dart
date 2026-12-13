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
const Duration kSameReactionCooldown = Duration(seconds: 3);

// ── Combo thresholds → burst amount ────────────────────────
// Each tap inside _comboWindow bumps a combo counter.
// Counter feeds amountFromThresholds() → [0.9 .. 2.1].
// TUNE: taps required to reach each tier (1, 3, 6, 10, 15 taps)
const List<int> _comboThresholds = [1, 3, 6, 10, 15];
// TUNE: amount at each tier — bigger = more particles, bigger size, stronger flash
const List<double> _comboAmounts = [1.1, 1.5, 1.9, 2.3, 2.8];
// TUNE: rolling window — tap within this gap to keep the combo alive
const Duration _comboWindow = Duration(seconds: 3);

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
    label: 'UNSATISFY',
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
    final now = DateTime.now();
    // Defensive: a future timestamp (emulator clock jump, pause/resume, or
    // a race between two rapid taps) stretches `until` years into the future.
    // Reset the anchor so the countdown starts fresh from "now".
    if (last.isAfter(now)) {
      _lastSubmitAt[id] = now;
      return null;
    }
    final until = last.add(kSameReactionCooldown);
    return now.isBefore(until) ? until : null;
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

                  const SizedBox(height: 18),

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

                  const SizedBox(height: 2),

                  // 3) EMOJIS — smaller, tighter, at bottom
                  Expanded(
                    flex: 3,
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
          Positioned(
            top: MediaQuery.of(context).padding.top + 6,
            right: MediaQuery.of(context).padding.right + 6,
            child: const _DevTag(),
          ),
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
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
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
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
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
  final double amount = 3.0;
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

  int _comboCount = 0;
  DateTime? _lastComboAt;

  void _bumpCombo() {
    final now = DateTime.now();
    if (_lastComboAt == null ||
        now.difference(_lastComboAt!) > _comboWindow) {
      _comboCount = 1;
    } else {
      _comboCount++;
    }
    _lastComboAt = now;
  }

  @override
  void didUpdateWidget(covariant _ReactionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Parent says cooldown is over → kill any local ghost timer immediately.
    if (widget.cooldownUntil == null && _cooldownSeconds != 0) {
      _cooldownTimer?.cancel();
      _cooldownSeconds = 0;
    }
  }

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

      // Clamp to [0, 60] — a runaway clock or stale `until` otherwise
      // shows "Wait 5834400s". Hard ceiling keeps UX sane no matter what.
      final raw = until.difference(DateTime.now()).inSeconds;
      final remaining = raw.clamp(0, 60);

      if (remaining <= 0) {
        _cooldownTimer?.cancel();
        if (_cooldownSeconds != 0) {
          setState(() => _cooldownSeconds = 0);
        }
        return;
      }

      if (remaining != _cooldownSeconds) {
        setState(() => _cooldownSeconds = remaining);
      }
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

    _bumpCombo();
    final comboAmount = amountFromThresholds(
      _comboCount,
      thresholds: _comboThresholds,
      amounts: _comboAmounts,
    );
    _activeAmount = (comboAmount * widget.amount).clamp(0.4, 2.6);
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
    final effectiveAmount = _activeAmount;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: _handleTap,
      child: LayoutBuilder(
        builder: (ctx, c) {
          final double availableHeight = (c.maxHeight - 32.0).clamp(20.0, 130.0);
          final double size = math.min(c.maxWidth, availableHeight);

          final svgSize = size * 0.84;
          final labelSize = math.max(9.0, size * 0.11);

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: size + 12,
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
                            reactionId: widget.reaction.id,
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
    required this.seed,
    required this.amount,
    required this.reactionId,
  });

  final double progress;
  final Color color;
  final int seed;
  final double amount;
  final String reactionId;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: 260,
        height: 260,
        child: CustomPaint(
          painter: _BurstPainter(
            progress: progress.clamp(0.0, 1.0),
            baseColor: color,
            seed: seed,
            amount: amount,
            reactionId: reactionId,
          ),
        ),
      ),
    );
  }
}

/// Celebration theme for one reaction — different emoji pools, palettes,
/// and physics so "LOVE" bursts hearts and "BAD" droops like rain.
class _BurstTheme {
  const _BurstTheme({
    required this.emojiGlyphs,
    required this.palette,
    this.gravityMult = 1.0,
    this.reachMult = 1.0,
    this.ringAlphaMult = 1.0,
  });

  final List<String> emojiGlyphs;
  final List<Color> palette;
  final double gravityMult;
  final double reachMult;
  final double ringAlphaMult;
}

_BurstTheme _burstThemeFor(String id) {
  switch (id) {
    case 'loved_show':
      return const _BurstTheme(
        emojiGlyphs: ['❤️', '💖', '💕', '💗', '💘', '😍', '🥰'],
        palette: [
          Color(0xFFFF5252),
          Color(0xFFFF79B6),
          Color(0xFFFF9EB8),
          Color(0xFFFFFFFF),
        ],
      );
    case 'mind_blown':
      return const _BurstTheme(
        emojiGlyphs: ['🤯', '⚡', '💥', '✨', '🌟', '🔥'],
        palette: [
          Color(0xFFFFC233),
          Color(0xFFFF922B),
          Color(0xFFFFE066),
          Color(0xFFFFFFFF),
        ],
      );
    case 'super_fun':
      return const _BurstTheme(
        emojiGlyphs: ['🎉', '🎊', '🥳', '🎈', '😂', '😄'],
        palette: [
          Color(0xFF4DD0E1),
          Color(0xFF5CDB95),
          Color(0xFFFFC233),
          Color(0xFFFF79B6),
          Color(0xFFFFFFFF),
        ],
      );
    case 'inspired':
      return const _BurstTheme(
        emojiGlyphs: ['⭐', '✨', '🌟', '💫', '🌠', '🪄'],
        palette: [
          Color(0xFF5CDB95),
          Color(0xFF4DD0E1),
          Color(0xFFA78BFA),
          Color(0xFFFFFFFF),
        ],
      );
    case 'bad_experience':
    default:
      return const _BurstTheme(
        emojiGlyphs: ['💔', '😞', '😢', '👎', '💧', '😔'],
        palette: [
          Color(0xFF5C5CE6),
          Color(0xFF7B7B9E),
          Color(0xFFB0B0C0),
          Color(0xFFFFFFFF),
        ],
        gravityMult: 1.8,
        reachMult: 0.65,
        ringAlphaMult: 0.5,
      );
  }
}

enum _ParticleType { circle, confetti, star5, heart, emoji, streak }

class _BurstPainter extends CustomPainter {
  _BurstPainter({
    required this.progress,
    required this.baseColor,
    required this.seed,
    required this.amount,
    required this.reactionId,
  }) : _theme = _burstThemeFor(reactionId);

  final double progress;
  final Color baseColor;
  final int seed;
  final double amount;
  final String reactionId;
  final _BurstTheme _theme;

  static final Map<String, TextPainter> _emojiCache = {};

  static TextPainter _emojiPainter(String glyph) {
    return _emojiCache.putIfAbsent(glyph, () {
      final tp = TextPainter(
        text: TextSpan(
          text: glyph,
          style: const TextStyle(fontSize: 22, height: 1.0),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      return tp;
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final rng = math.Random(seed);
    // TUNE: max intensity clamp — keep >= last entry of _comboAmounts
final intensity = amount.clamp(0.4, 2.8);

    // Fast-out travel, gentle coast.
    final burstEase = Curves.easeOutCubic.transform(progress);
    // Stronger gravity so particles fall like real confetti.
    final gravity = math.pow(progress, 2.1) * 46.0 * (0.8 + intensity * 0.2) * _theme.gravityMult;

    // Smooth fade-out — no hard step.
    final fadeAlpha = progress < 0.6
        ? 1.0
        : Curves.easeOutCubic.transform(
            (1.0 - (progress - 0.6) / 0.4).clamp(0.0, 1.0));

    // Elastic pop-in with overshoot.
    final popIn = progress < 0.16
        ? Curves.easeOutBack.transform((progress / 0.16).clamp(0.0, 1.0))
        : 1.0;

    final glowPulse = progress < 0.2
        ? progress / 0.2
        : progress < 0.75
            ? 1.0
            : (1.0 - (progress - 0.75) / 0.25).clamp(0.0, 1.0);

    // ── POP flash — bright white bloom at t=0 ──────────────
    if (progress < 0.18) {
      // TUNE: 0.85 = base flash brightness · (0.6 + 0.4·intensity) = tier scale
      final flashAlpha =
          (1.0 - progress / 0.18) * 0.95 * (0.7 + 0.4 * intensity);
      canvas.drawCircle(
        center,
        22.0 + progress * 90.0,
        Paint()
          ..color = const Color.fromARGB(255, 255, 255, 255).withValues(alpha: flashAlpha)
          ..blendMode = BlendMode.plus
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14.0),
      );
    }

    // ── Shockwave ring — soft halo + crisp core ────────────
    if (progress < 0.6) {
      final rp = progress / 0.6;
      final rpEase = Curves.easeOutQuart.transform(rp);
      final ringFade = (1.0 - rp) * (1.0 - rp);
      final radius = 10.0 + rpEase * (62.0 + 8.0 * intensity);

      canvas.drawCircle(
        center,
        radius,
        Paint()
          // TUNE: 0.55 = ring halo alpha — lower for subtler glow
          ..color = baseColor.withValues(
              alpha: (ringFade * 0.42 * (0.7 + 0.3 * intensity) * _theme.ringAlphaMult)
                  .clamp(0.0, 1.0))
          ..style = PaintingStyle.stroke
          // TUNE: 10.0 = base ring width · 2.0 = intensity bonus
          ..strokeWidth = (9.0 + 2.5 * intensity) * (1.0 - rp)
          // TUNE: ring halo blur — lower = crisper, higher = hazier
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = Colors.white.withValues(alpha: ringFade * 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0 * (1.0 - rp),
      );
    }

    // ── Particle count grows with intensity ────────────────
    // TUNE: particle count curve — (slope × intensity) + base, then clamp
    // tier-0 ≈ 56  ·  tier-max ≈ 98
    final particleCount =
        (30 * intensity + 26).round().clamp(30, 100);

    for (var i = 0; i < particleCount; i++) {
      final baseAngle = (i / particleCount) * 2 * math.pi;
      final angle = baseAngle + (rng.nextDouble() - 0.5) * 0.55;

      final isOuter = i % 3 != 0;
      final reach = (isOuter
              ? (55.0 + rng.nextDouble() * 58.0) * (0.85 + 0.15 * intensity)
              : (18.0 + rng.nextDouble() * 36.0) * (0.85 + 0.15 * intensity)) *
          _theme.reachMult;

      final drift = (rng.nextDouble() - 0.5) * 16.0 * burstEase;
      final driftAngle = angle + math.pi / 2;

      final dist = reach * burstEase;
      final dx = center.dx +
          math.cos(angle) * dist +
          math.cos(driftAngle) * drift;
      final dy = center.dy +
          math.sin(angle) * dist +
          math.sin(driftAngle) * drift -
          (burstEase * 18.0) +
          gravity;

      final shrink = 1.0 - progress * progress * 0.5;
      final scale = popIn * shrink;

      // ── Colourful palette pick ──────────────────────────
      final roll = rng.nextDouble();
      final Color pick = roll < 0.25
          ? baseColor
          : _theme.palette[rng.nextInt(_theme.palette.length)];
      final particleColor = pick.withValues(alpha: fadeAlpha);

      // ── Shape pick (weighted) ───────────────────────────
      final tr = rng.nextDouble();
      final _ParticleType type;
      if (tr < 0.22) {
        type = _ParticleType.emoji;      // ✨🎉⭐💖🎊
      } else if (tr < 0.4) {
        type = _ParticleType.star5;
      } else if (tr < 0.55) {
        type = _ParticleType.heart;
      } else if (tr < 0.75) {
        type = _ParticleType.confetti;
      } else if (tr < 0.9) {
        type = _ParticleType.circle;
      } else {
        type = _ParticleType.streak;
      }

      // TUNE: size growth per tier — 1.00 at tier-0 → 1.42 at tier-max
      final sizeBoost = 0.85 + 0.20 * intensity;
      final baseSize = (4.5 + rng.nextDouble() * 5.5) * sizeBoost;
      final pSize = baseSize * scale;
      final spin = (rng.nextDouble() - 0.5) * 10.0 * progress;
      final phase = rng.nextDouble() * math.pi * 2;

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(angle + spin);

      // ── Glow halo behind EVERY particle ────────────────
      if (pSize > 0.8 && glowPulse > 0.05) {
        canvas.drawCircle(
          Offset.zero,
          // TUNE: 1.5 = halo radius multiplier (was 1.9)
          pSize * 0.1,
          Paint()
            // TUNE: 0.22 base glow alpha (was 0.35) — lower = crisper particles
            // TUNE: 0.18 intensity bonus (was 0.35)
            ..color = pick.withValues(
                alpha: (fadeAlpha * glowPulse * (0.22 + 0.18 * intensity))
                    .clamp(0.0, 0.75))
            ..blendMode = BlendMode.plus
            ..maskFilter = MaskFilter.blur(
              BlurStyle.normal,
              // TUNE: glow blur radius — lower = tighter halo
              (2.4 + pSize * 0.45) * (0.65 + 0.35 * intensity),
            ),
        );
      }

      final paint = Paint()..color = particleColor;

      switch (type) {
        case _ParticleType.circle:
          canvas.drawCircle(Offset.zero, pSize * 0.6, paint);
          canvas.drawCircle(
            Offset.zero,
            pSize * 0.25,
            Paint()
              ..color = Colors.white.withValues(alpha: fadeAlpha * 0.9)
              ..blendMode = BlendMode.plus,
          );
          break;

        case _ParticleType.confetti:
          final flip = math.cos(progress * 14.0 + phase);
          final w = (pSize * 1.5 * flip.abs()).clamp(0.8, pSize * 1.5);
          final h = (pSize * 0.75).clamp(1.2, pSize);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: w, height: h),
              const Radius.circular(1.5),
            ),
            paint,
          );
          break;

        case _ParticleType.star5:
          final twinkle =
              0.75 + 0.25 * math.sin(progress * math.pi * 5 + phase);
          _draw5Star(canvas, pSize * 1.1 * twinkle, paint);
          canvas.drawCircle(
            Offset.zero,
            pSize * 0.28 * twinkle,
            Paint()
              ..color = Colors.white.withValues(alpha: fadeAlpha * 0.9)
              ..blendMode = BlendMode.plus,
          );
          break;

        case _ParticleType.heart:
          _drawHeart(canvas, pSize * 1.4, paint);
          break;

        case _ParticleType.emoji:
          final glyph =
              _theme.emojiGlyphs[rng.nextInt(_theme.emojiGlyphs.length)];
          final tp = _emojiPainter(glyph);
          final emojiSize = (20.0 + rng.nextDouble() * 10.0) * scale;
          final emojiScale = emojiSize / 22.0;
          canvas.save();
          canvas.scale(emojiScale * (0.9 + 0.1 * math.sin(progress * 8)));
          canvas.translate(-tp.width / 2, -tp.height / 2);
          tp.paint(canvas, Offset.zero);
          canvas.restore();
          break;

        case _ParticleType.streak:
          canvas.rotate(-spin);
          final streakLen = (1.0 - progress) * 16.0 + 5.0;
          final strokeW = (2.6 * scale).clamp(0.8, 4.5);
          final path = Path()
            ..moveTo(-streakLen, 0)
            ..lineTo(0, -strokeW / 2)
            ..lineTo(0, strokeW / 2)
            ..close();
          paint.maskFilter = MaskFilter.blur(BlurStyle.normal, 1.0);
          canvas.drawPath(path, paint);
          canvas.drawCircle(
            Offset.zero,
            strokeW * 0.55,
            Paint()
              ..color = Colors.white.withValues(alpha: fadeAlpha * 0.9)
              ..blendMode = BlendMode.plus,
          );
          break;
      }

      canvas.restore();
    }
  }

  void _draw5Star(Canvas canvas, double radius, Paint paint) {
    final path = Path();
    final inner = radius * 0.42;
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : inner;
      final a = -math.pi / 2 + (i * math.pi) / 5;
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

  void _drawHeart(Canvas canvas, double size, Paint paint) {
    final s = size;
    final path = Path()
      ..moveTo(0, s * 0.5)
      ..cubicTo(-s * 0.9, -s * 0.3, -s * 0.5, -s * 1.1, 0, -s * 0.45)
      ..cubicTo(s * 0.5, -s * 1.1, s * 0.9, -s * 0.3, 0, s * 0.5)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.baseColor != baseColor ||
        oldDelegate.seed != seed ||
        oldDelegate.amount != amount ||
        oldDelegate.reactionId != reactionId;
  }
}


// ──────────────────────────────────────────────────────────────
// Bar chart — compact + compact count formatting
// ──────────────────────────────────────────────────────────────
class _BarChartBox extends StatelessWidget {
  const _BarChartBox({
    required this.counts,
    required this.maxCount,
    this.scale = 0.78,
  });
  final Map<String, int> counts;
  final int maxCount;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale.clamp(0.5, 1.2);
    return _TransBox(
      alpha: 0.06,
      borderAlpha: 0.28,
      padding: EdgeInsets.all(5 * s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionHeader(
            icon: Icons.insights_rounded,
            label: 'LIVE FEEDBACK',
            badgeText: 'TODAY',
          ),
          SizedBox(height: 3 * s),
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
                      scale: s,
                    ),
                  ),
                  if (i < _reactions.length - 1) SizedBox(height: 1.5 * s),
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
    this.scale = 0.78,
  });
  final _Reaction reaction;
  final Color chartColor;
  final int count;
  final int maxCount;
  final double scale;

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
    final s = widget.scale;
    final accent = widget.chartColor;
    final rawRatio = widget.count == 0
        ? 0.0
        : (widget.count / widget.maxCount).clamp(0.0, 1.0);
    final barHeightBase = 10.5 * s.clamp(0.65, 1.2);
    final iconSize = 20.0 * s.clamp(0.75, 1.15);

    return Row(
      children: [
        SizedBox(
          width: 24.0 * s.clamp(0.75, 1.15),
          child: Center(
            child: SvgPicture.string(
              widget.reaction.svg,
              width: iconSize,
              height: iconSize,
            ),
          ),
        ),
        SizedBox(width: 5.0 * s),
        Expanded(
          child: LayoutBuilder(
            builder: (ctx, c) {
              final barH = math.min(barHeightBase, c.maxHeight);
              final minBar = widget.count > 0 ? math.min(8.0 * s, barH) : 0.0;
              final targetW = math.max(c.maxWidth * rawRatio, minBar);
              return Container(
                height: barH,
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(7 * s),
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
                      height: barH,
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(7 * s),
                        boxShadow: [
                          if (widget.count > 0)
                            BoxShadow(
                              color: accent.withValues(
                                alpha: _pulse ? 0.85 : 0.45,
                              ),
                              blurRadius: (_pulse ? 16 : 8) * s,
                              spreadRadius: (_pulse ? 2 : 0) * s,
                            ),
                        ],
                      ),
                    ),
                    if (targetW > 4)
                      Positioned(
                        left: 0,
                        top: 0,
                        width: targetW,
                        height: barH,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(7 * s),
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
                        top: -15,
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
        const SizedBox(width: 5),
        SizedBox(
          width: 38,
          child: AnimatedScale(
            scale: _pulse ? 1.22 : 1.0,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutBack,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                _formatCount(widget.count),
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: widget.count > 0 ? accent : AppColors.textSecondary,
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
  const _PieChartBox({
    required this.counts,
    this.scale = 0.78,
    this.detailScale = 1.15,
  });
  final Map<String, int> counts;
  final double scale;
  final double detailScale;

  @override
  Widget build(BuildContext context) {
    final s = scale.clamp(0.5, 1.2);
    return _TransBox(
      alpha: 0.06,
      borderAlpha: 0.28,
      padding: EdgeInsets.all(5 * s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionHeader(
            icon: Icons.donut_large_rounded,
            label: 'DISTRIBUTION',
            badgeText: 'LIVE',
          ),
          SizedBox(height: 3 * s),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 45,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: _AnimatedPieChart(
                        counts: counts,
                        scale: s,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                Expanded(
                  flex: 55,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < _reactions.length; i++) ...[
                        _PieLegendRow(
                          reaction: _reactions[i],
                          color: _chartColors[i],
                          count: counts[_reactions[i].id] ?? 0,
                          detailScale: detailScale,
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
    this.detailScale = 1.15,
  });
  final _Reaction reaction;
  final Color color;
  final int count;
  final double detailScale;

  @override
  Widget build(BuildContext context) {
    final tScale = detailScale.clamp(0.8, 1.6);
    return Row(
      children: [
        Container(
          width: 7.5,
          height: 7.5,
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
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 8.5 * tScale,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
              letterSpacing: 0.3,
            ),
          ),
        ),
        const SizedBox(width: 2),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 18, maxWidth: 26),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              _formatCount(count),
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontSize: 9.5 * tScale,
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
  const _AnimatedPieChart({
    required this.counts,
    this.scale = 0.78,
  });
  final Map<String, int> counts;
  final double scale;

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
        final size =
            math.min(c.maxWidth, c.maxHeight) * widget.scale.clamp(0.90, 1.0);
        final innerHoleDiameter = size * 0.54;

        return Center(
          child: SizedBox(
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
                SizedBox(
                  width: innerHoleDiameter,
                  height: innerHoleDiameter * 0.72,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: AnimatedBuilder(
                          animation: _ctrl,
                          builder: (_, __) => FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _formatCount((total * _ctrl.value).round()),
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                fontSize: size * 0.17,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                                height: 1.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 1),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'VOTES',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: (size * 0.068).clamp(6.5, 11.0),
                            fontWeight: FontWeight.w800,
                            color: AppColors.textSecondary,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
    final curvedProgress =
        Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));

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
      final sweep = (values[i] / total) * 2 * math.pi * curvedProgress;
      canvas.drawArc(rect, startAngle, sweep, true, Paint()..color = colors[i]);
      startAngle += sweep;
    }

    canvas.drawCircle(
      center,
      radius * 0.58,
      Paint()..color = AppColors.surface,
    );
    canvas.drawCircle(
      center,
      radius * 0.58,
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
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
              fontSize: 8,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 0.9,
            ),
          ),
        ],
      ),
    );
  }
}
