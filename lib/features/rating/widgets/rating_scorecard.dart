import 'package:flutter/material.dart';

import '../../../core/providers/showcase_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../rating_controller.dart';

/// "MY SCORECARD" panel — collapse to 3 rows, expand to all.
/// Shows per-project average score + vote count from local DB
/// (i.e. this device's ratings only — cross-device rankings would
/// need a separate `doGet?action=rankings` endpoint).
class RatingScorecard extends StatefulWidget {
  const RatingScorecard({
    super.key,
    required this.projects,
    required this.scoresById,
  });

  final List<ShowcaseProject> projects;
  final Map<String, ProjectScoreStat> scoresById;

  @override
  State<RatingScorecard> createState() => _RatingScorecardState();
}

class _RatingScorecardState extends State<RatingScorecard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final sorted = List<ShowcaseProject>.from(widget.projects)
      ..sort((a, b) {
        final sa = widget.scoresById[a.id];
        final sb = widget.scoresById[b.id];
        final avgA = sa?.avg ?? 0.0;
        final avgB = sb?.avg ?? 0.0;
        if (avgB.compareTo(avgA) != 0) return avgB.compareTo(avgA);
        return (sb?.count ?? 0).compareTo(sa?.count ?? 0);
      });
    final visible = _expanded ? sorted : sorted.take(3).toList();
    final ratedCount = sorted
        .where((p) => (widget.scoresById[p.id]?.count ?? 0) > 0)
        .length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.military_tech_rounded,
                    color: AppColors.solarGold,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'MY SCORECARD',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$ratedCount rated',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _expanded
                        ? 'COLLAPSE'
                        : 'EXPAND (${sorted.length})',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecondary,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Column(
              children: [
                for (var i = 0; i < visible.length; i++) ...[
                  _RankRow(
                    rank: i + 1,
                    project: visible[i],
                    stat: widget.scoresById[visible[i].id],
                  ),
                  if (i < visible.length - 1)
                    const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.rank,
    required this.project,
    required this.stat,
  });

  final int rank;
  final ShowcaseProject project;
  final ProjectScoreStat? stat;

  Color _rankColor() {
    switch (rank) {
      case 1:
        return AppColors.solarGold;
      case 2:
        return const Color(0xFF94A3B8);
      case 3:
        return const Color(0xFFB45309);
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasVotes = stat != null && stat!.count > 0;
    final avgText = hasVotes ? stat!.avg.toStringAsFixed(1) : '--';
    final rankColor = _rankColor();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: rankColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '#$rank',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: rankColor,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  project.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  project.track,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.star_rounded,
                size: 14,
                color: AppColors.solarGold,
              ),
              const SizedBox(width: 3),
              Text(
                avgText,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 2),
              Text(
                '(${stat?.count ?? 0})',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
