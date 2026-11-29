import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Rich "exhibition stage" backdrop:
///  • Giant UCSTGO / COMPUTER UNIVERSITY watermarks
///  • Drifting code tokens & university names
///  • Subtle grid + soft exhibition lighting orbs
///
/// Wrapped in [IgnorePointer] + [RepaintBoundary] so it never blocks touches
/// and repaints cheaply on kiosk devices.
class ExhibitionStage extends StatefulWidget {
  const ExhibitionStage({super.key});

  @override
  State<ExhibitionStage> createState() => _ExhibitionStageState();
}

class _ExhibitionStageState extends State<ExhibitionStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ExhibitionStagePainter(phase: _controller),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _ExhibitionStagePainter extends CustomPainter {
  _ExhibitionStagePainter({required this.phase}) : super(repaint: phase);

  final Animation<double> phase;

  static const List<String> _tokens = [
    'UCSTGO',
    'COMPUTER UNIVERSITY',
    'TAUNGOO',
    'fn main()',
    'async/await',
    'SELECT * FROM projects',
    '{ feedback }',
    'git push',
    '01001 ///',
    'AI & ML',
    '</>',
    'build_log',
    'showcase 2025',
    'let rating = 5;',
    'for (auto &p : projects)',
    'UCSTGO',
    'COMPUTER UNIVERSITY',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = phase.value;
    _paintGrid(canvas, size);
    _paintWatermarks(canvas, size);
    _paintTokens(canvas, size, t);
    _paintLightOrbs(canvas, size, t);
  }

  void _paintGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.borderSubtle.withValues(alpha: 0.32)
      ..strokeWidth = 1;
    const step = 64.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _paintWatermarks(Canvas canvas, Size size) {
    // Giant UCSTGO watermark, tilted
    final tp1 = TextPainter(
      text: TextSpan(
        text: 'UCSTGO',
        style: TextStyle(
          fontSize: size.shortestSide * 0.42,
          fontWeight: FontWeight.w900,
          letterSpacing: -8,
          color: AppColors.royalCobalt.withValues(alpha: 0.05),
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.4);
    canvas.rotate(-0.12);
    tp1.paint(canvas, Offset(-tp1.width / 2, -tp1.height / 2));
    canvas.restore();

    // Secondary COMPUTER UNIVERSITY watermark
    final tp2 = TextPainter(
      text: TextSpan(
        text: 'COMPUTER UNIVERSITY',
        style: TextStyle(
          fontSize: size.shortestSide * 0.09,
          fontWeight: FontWeight.w900,
          letterSpacing: 6,
          color: AppColors.emeraldPop.withValues(alpha: 0.04),
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.78);
    canvas.rotate(0.05);
    tp2.paint(canvas, Offset(-tp2.width / 2, -tp2.height / 2));
    canvas.restore();
  }

  void _paintTokens(Canvas canvas, Size size, double t) {
    for (var i = 0; i < _tokens.length; i++) {
      final token = _tokens[i];
      final isBrand = token == 'UCSTGO' ||
          token == 'COMPUTER UNIVERSITY' ||
          token == 'TAUNGOO';

      final baseX = ((i * 173.0) % math.max(size.width - 160, 160)) + 20;
      final baseY = ((i * 211.0) % math.max(size.height - 80, 140)) + 30;

      final angle = t * math.pi * 2 + i * 0.7;
      final dx = math.cos(angle) * (isBrand ? 26 : 20);
      final dy = math.sin(angle * 1.1 + i) * (isBrand ? 26 : 20);

      final x = (baseX + dx).clamp(8.0, math.max(size.width - 180, 8.0));
      final y = (baseY + dy).clamp(8.0, math.max(size.height - 40, 8.0));

      final tp = TextPainter(
        text: TextSpan(
          text: token,
          style: TextStyle(
            color: isBrand
                ? AppColors.royalCobalt.withValues(alpha: 0.075)
                : AppColors.textSecondary.withValues(alpha: 0.055),
            fontSize: isBrand ? 13 : 11,
            fontWeight: isBrand ? FontWeight.w800 : FontWeight.w600,
            letterSpacing: isBrand ? 2.0 : 0.8,
            fontFamily: isBrand ? null : 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      tp.paint(canvas, Offset(x.toDouble(), y.toDouble()));
    }
  }

  void _paintLightOrbs(Canvas canvas, Size size, double t) {
    final c1 = Offset(
      size.width * 0.15 + math.cos(t * math.pi * 2) * 40,
      size.height * 0.25 + math.sin(t * math.pi * 2) * 40,
    );
    final r1 = size.shortestSide * 0.35;
    canvas.drawCircle(
      c1,
      r1,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.royalCobalt.withValues(alpha: 0.06),
            AppColors.royalCobalt.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: c1, radius: r1)),
    );

    final c2 = Offset(
      size.width * 0.85 + math.cos(t * math.pi * 2 + 1.5) * 40,
      size.height * 0.7 + math.sin(t * math.pi * 2 + 1.5) * 40,
    );
    final r2 = size.shortestSide * 0.3;
    canvas.drawCircle(
      c2,
      r2,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.emeraldPop.withValues(alpha: 0.05),
            AppColors.emeraldPop.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: c2, radius: r2)),
    );
  }

  @override
  bool shouldRepaint(covariant _ExhibitionStagePainter oldDelegate) =>
      oldDelegate.phase != phase;
}
