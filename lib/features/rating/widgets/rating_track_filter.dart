import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Horizontal scroll row of track filter chips (ALL + each track).
class RatingTrackFilter extends StatelessWidget {
  const RatingTrackFilter({
    super.key,
    required this.tracks,
    required this.selected,
    required this.onSelect,
  });

  final List<String> tracks;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tracks.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final t = tracks[i];
          final isSel = t == selected;
          return GestureDetector(
            onTap: () => onSelect(t),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: isSel ? AppColors.royalCobalt : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      isSel ? AppColors.royalCobalt : AppColors.borderSubtle,
                ),
              ),
              child: Text(
                t,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: isSel ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
