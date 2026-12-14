import 'dart:math';

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Pop-in badge and geometric burst animation shown when a vote or feedback lands.
class VoteCelebrationBurst extends StatefulWidget {
  const VoteCelebrationBurst({
    super.key,
    required this.title,
    this.subtitle = 'Saved locally & queued for sync',
  });

  final String title;
  final String subtitle;

  @override
  State<VoteCelebrationBurst> createState() => _VoteCelebrationBurstState();
}

class _VoteCelebrationBurstState extends State<VoteCelebrationBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _popScale;
  late final Animation<double> _burstProgress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();

    _popScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
    );
    _burstProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.15, 1.0, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 140,
              height: 140,
              child: CustomPaint(
                painter: _BurstPainter(progress: _burstProgress.value),
              ),
            ),
            Transform.scale(
              scale: _popScale.value.clamp(0.0, 1.15),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.emeraldPop.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.emeraldPop,
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: AppColors.emeraldPop,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.textPrimary,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.progress});

  final double progress;

  static const List<Color> _sparks = [
    AppColors.emeraldPop,
    AppColors.amberStar,
    AppColors.royalCobalt,
    AppColors.electricCyan,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final opacity = (1.0 - progress).clamp(0.0, 1.0);
    const rays = 12;

    for (var i = 0; i < rays; i++) {
      final angle = (2 * pi * i) / rays;
      final innerR = 26 + (16 * progress);
      final outerR = innerR + (14 * (1 - progress * 0.4));
      final p1 = Offset(
        center.dx + cos(angle) * innerR,
        center.dy + sin(angle) * innerR,
      );
      final p2 = Offset(
        center.dx + cos(angle) * outerR,
        center.dy + sin(angle) * outerR,
      );

      final paint = Paint()
        ..color = _sparks[i % _sparks.length].withValues(alpha: opacity)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(p1, p2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
