import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

const String kUcstLogoUrl =
    'https://upload.wikimedia.org/wikipedia/en/5/5d/Logo_ucst.png'
    '?utm_source=en.wikipedia.org&utm_campaign=parser&utm_content=thumbnail_unscaled';

/// Renders a subtle animated exhibition backdrop with drifting code fragments,
/// `UCSTGO`, and `COMPUTER UNIVERSITY` watermarks over the gallery canvas.
class ExhibitionAmbientBackdrop extends StatefulWidget {
  const ExhibitionAmbientBackdrop({super.key});

  @override
  State<ExhibitionAmbientBackdrop> createState() =>
      _ExhibitionAmbientBackdropState();
}

class _ExhibitionAmbientBackdropState extends State<ExhibitionAmbientBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 15),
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
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _ExhibitionBackdropPainter(progress: _controller.value),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _ExhibitionBackdropPainter extends CustomPainter {
  _ExhibitionBackdropPainter({required this.progress});

  final double progress;

  static const List<String> _tokens = [
    'UCSTGO',
    'COMPUTER UNIVERSITY',
    '{ code }',
    '010110',
    '</>',
    'SELECT *',
    'async/await',
    'AI & ML',
    'UCSTGO',
    'COMPUTER UNIVERSITY',
    'fn main()',
    'git push',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * math.pi * 2;
    final gridPaint = Paint()
      ..color = AppColors.borderSubtle.withValues(alpha: 0.45)
      ..strokeWidth = 1;

    const spacing = 48.0;
    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    for (var i = 0; i < _tokens.length; i++) {
      final token = _tokens[i];
      final isBrand = token == 'UCSTGO' || token == 'COMPUTER UNIVERSITY';
      final baseX = ((i * 137.0) % math.max(size.width - 80, 120)) + 20;
      final baseY = ((i * 193.0) % math.max(size.height - 60, 140)) + 30;

      final dx = math.cos(angle + i * 0.9) * (isBrand ? 22 : 17);
      final dy = math.sin(angle * 1.15 + i * 1.15) * (isBrand ? 22 : 17);

      final x = (baseX + dx).clamp(8.0, math.max(size.width - 140, 8.0));
      final y = (baseY + dy).clamp(8.0, math.max(size.height - 32, 8.0));

      final span = TextSpan(
        text: token,
        style: TextStyle(
          color: isBrand
              ? AppColors.royalCobalt.withValues(alpha: 0.085)
              : AppColors.textSecondary.withValues(alpha: 0.065),
          fontSize: isBrand ? 13 : 11.5,
          fontWeight: isBrand ? FontWeight.w700 : FontWeight.w600,
          letterSpacing: isBrand ? 1.8 : 0.6,
          fontFamily: isBrand ? null : 'monospace',
        ),
      );
      final tp = TextPainter(
        text: span,
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      tp.paint(canvas, Offset(x.toDouble(), y.toDouble()));
    }
  }

  @override
  bool shouldRepaint(covariant _ExhibitionBackdropPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Clean photo slot for the University of Computer Studies logo with fallback.
class UniversityLogoSlot extends StatelessWidget {
  const UniversityLogoSlot({
    super.key,
    this.imageUrl = kUcstLogoUrl,
    this.size = 54,
  });

  final String imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          imageUrl,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.school_rounded,
            color: AppColors.royalCobalt,
            size: 26,
          ),
        ),
      ),
    );
  }
}
