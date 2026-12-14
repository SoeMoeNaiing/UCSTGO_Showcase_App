import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Big headline + subtitle shown above the project list.
class RatingHeroCopy extends StatelessWidget {
  const RatingHeroCopy({super.key, required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rate projects',
          style: TextStyle(
            fontSize: isWide ? 42 : 30,
            height: 1.1,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Rate each project once. Your score is final.',
          style: TextStyle(
            fontSize: isWide ? 16 : 14,
            height: 1.5,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
