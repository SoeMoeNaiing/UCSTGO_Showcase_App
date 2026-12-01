import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/providers/showcase_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/exhibition_stage.dart';

const String _kUcstLogoUrl =
    'https://upload.wikimedia.org/wikipedia/en/5/5d/Logo_ucst.png';

/// Entry point of the UCSTGO exhibition flow.
///
/// Primary action: SHARE YOUR FEEDBACK → /feedback → /rating
class ExhibitionLandingScreen extends ConsumerWidget {
  const ExhibitionLandingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(showcaseProjectsProvider);
    final db = ref.watch(appDatabaseProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        children: [
          const Positioned.fill(child: ExhibitionStage()),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 900;
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 48 : 20,
                    vertical: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _BrandBar()
                          .animate()
                          .fadeIn(duration: 500.ms)
                          .slideY(begin: 0.1, end: 0),
                      SizedBox(height: isWide ? 48 : 32),
                      _HeroCopy(isWide: isWide)
                          .animate()
                          .fadeIn(delay: 100.ms, duration: 500.ms)
                          .slideY(begin: 0.15, end: 0),
                      SizedBox(height: isWide ? 32 : 24),
                      _BentoSection(
                        isWide: isWide,
                        projects: projects,
                        db: db,
                      ).animate().fadeIn(delay: 200.ms, duration: 600.ms),
                      SizedBox(height: isWide ? 40 : 28),
                      const _FeedbackCta()
                          .animate()
                          .fadeIn(delay: 320.ms, duration: 500.ms)
                          .slideY(begin: 0.2, end: 0),
                      SizedBox(height: isWide ? 32 : 20),
                      const _Footer()
                          .animate()
                          .fadeIn(delay: 420.ms, duration: 500.ms),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Brand bar
// ──────────────────────────────────────────────────────────────
class _BrandBar extends StatelessWidget {
  const _BrandBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderSubtle),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              _kUcstLogoUrl,
              width: 42,
              height: 42,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox(
                width: 42,
                height: 42,
                child: Icon(
                  Icons.school_rounded,
                  color: AppColors.royalCobalt,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'University of Computer Studies',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'TAUNGOO · UCSTGO',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
        ),
        const _StatusPill(),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
          _PulsingDot(color: AppColors.emeraldPop),
          const SizedBox(width: 6),
          const Text(
            'LIVE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.emeraldPop,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _PulsingDot extends StatelessWidget {
  const _PulsingDot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(begin: 0.7, end: 1.2, duration: 1200.ms, curve: Curves.easeInOut);
  }
}

// ──────────────────────────────────────────────────────────────
// Hero copy
// ──────────────────────────────────────────────────────────────
class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.isWide});
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.royalCobalt.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.royalCobalt.withValues(alpha: 0.3),
            ),
          ),
          child: const Text(
            'SHOWCASE 2026 // LIVE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.royalCobalt,
              letterSpacing: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'UCSTGO\nPROJECT SHOW',
          style: TextStyle(
            fontSize: isWide ? 56 : 36,
            height: 1.05,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -1.5,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Explore students projects and share your feedback and rate projects to help them improve.',
          style: TextStyle(
            fontSize: isWide ? 17 : 15,
            height: 1.5,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Bento section
// ──────────────────────────────────────────────────────────────
class _BentoSection extends StatelessWidget {
  const _BentoSection({
    required this.isWide,
    required this.projects,
    required this.db,
  });

  final bool isWide;
  final List<ShowcaseProject> projects;
  final AppDatabase db;

  @override
  Widget build(BuildContext context) {
    final leaderboard = _LeaderboardCard(projects: projects, db: db);
    // final stats = _StatsCard(projects: projects);

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: leaderboard),
          const SizedBox(width: 16),
          // Expanded(flex: 1, child: stats),
        ],
      );
    }

    return Column(
      children: [
        leaderboard,
        const SizedBox(height: 14),
        // stats,
      ],
    );
  }
}

class _LeaderboardRow {
  const _LeaderboardRow({
    required this.project,
    required this.avg,
    required this.count,
  });
  final ShowcaseProject project;
  final double avg;
  final int count;
}

class _LeaderboardCard extends StatelessWidget {
  const _LeaderboardCard({required this.projects, required this.db});

  final List<ShowcaseProject> projects;
  final AppDatabase db;

  Future<List<_LeaderboardRow>> _load() async {
    if (projects.isEmpty) return const [];
    final rows = await db.getUnsyncedRatings();
    final map = <String, List<int>>{};
    for (final r in rows) {
      (map[r.projectId] ??= []).add(r.score);
    }
    final items = [
      for (final p in projects)
        _LeaderboardRow(
          project: p,
          avg: () {
            final s = map[p.id] ?? const <int>[];
            return s.isEmpty ? 0.0 : s.reduce((a, b) => a + b) / s.length;
          }(),
          count: (map[p.id] ?? const <int>[]).length,
        ),
    ];
    items.sort((a, b) {
      final c = b.avg.compareTo(a.avg);
      return c != 0 ? c : b.count.compareTo(a.count);
    });
    return items.take(3).toList();
  }

  Color _rankColor(int rank) {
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
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.solarGold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.solarGold,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'TOP RANKED',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.4,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.emeraldPop.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppColors.emeraldPop.withValues(alpha: 0.35),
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
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'LIVE',
                      style: TextStyle(
                        fontSize: 10,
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
          const SizedBox(height: 16),
          FutureBuilder<List<_LeaderboardRow>>(
            future: _load(),
            builder: (context, snap) {
              final rows = snap.data ?? const <_LeaderboardRow>[];
              if (rows.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(
                    'No ratings recorded yet — be the first to vote.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              }
              return Column(
                children: [
                  for (var i = 0; i < rows.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i < rows.length - 1 ? 12 : 0,
                      ),
                      child: _RankRow(
                        rank: i + 1,
                        row: rows[i],
                        rankColor: _rankColor(i + 1),
                      )
                          .animate()
                          .fadeIn(
                            delay: (i * 80).ms,
                            duration: 400.ms,
                          )
                          .slideX(
                            begin: 0.15,
                            end: 0,
                            delay: (i * 80).ms,
                            duration: 400.ms,
                            curve: Curves.easeOutCubic,
                          ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.rank,
    required this.row,
    required this.rankColor,
  });

  final int rank;
  final _LeaderboardRow row;
  final Color rankColor;

  @override
  Widget build(BuildContext context) {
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
                  row.project.title,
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
                  row.project.track,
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
                size: 15,
                color: AppColors.solarGold,
              ),
              const SizedBox(width: 3),
              Text(
                row.count == 0 ? '—' : row.avg.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                '(${row.count})',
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

// class _StatsCard extends StatelessWidget {
//   const _StatsCard({required this.projects});
//   final List<ShowcaseProject> projects;

//   @override
//   Widget build(BuildContext context) {
//     final trackCount = projects.map((p) => p.track).toSet().length;
//     final boothCount = projects
//         .map((p) => p.booth)
//         .where((b) => b.isNotEmpty)
//         .toSet()
//         .length;

//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: AppColors.surface,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: AppColors.borderSubtle),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.textPrimary.withValues(alpha: 0.03),
//             blurRadius: 20,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               _PulsingDot(color: AppColors.emeraldPop),
//               const SizedBox(width: 8),
//               const Text(
//                 'EXHIBITION LIVE',
//                 style: TextStyle(
//                   fontSize: 10,
//                   fontWeight: FontWeight.w800,
//                   color: AppColors.emeraldPop,
//                   letterSpacing: 1.4,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 18),
//           _StatRow(
//             icon: Icons.folder_special_rounded,
//             label: 'Projects',
//             value: '${projects.length}',
//           ),
//           const SizedBox(height: 14),
//           _StatRow(
//             icon: Icons.storefront_rounded,
//             label: 'Booths',
//             value: '$boothCount',
//           ),
//           const SizedBox(height: 14),
//           _StatRow(
//             icon: Icons.category_rounded,
//             label: 'Tracks',
//             value: '$trackCount',
//           ),
//         ],
//       ),
//     );
//   }
// }

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Feedback CTA
// ──────────────────────────────────────────────────────────────
class _FeedbackCta extends StatelessWidget {
  const _FeedbackCta();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => context.go('/feedback'),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 44,
                vertical: 26,
              ),
              decoration: BoxDecoration(
                color: AppColors.royalCobalt,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.royalCobalt.withValues(alpha: 0.55),
                    blurRadius: 56,
                    spreadRadius: 2,
                    offset: const Offset(0, 18),
                  ),
                  BoxShadow(
                    color: AppColors.royalCobalt.withValues(alpha: 0.25),
                    blurRadius: 24,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.rate_review_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'SHARE YOUR FEEDBACK',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 1.4,
                    ),
                  ),
                  SizedBox(width: 10),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 15,
                  ),
                ],
              ),
            ),
          ),
        )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .scaleXY(
              begin: 1.0,
              end: 1.015,
              duration: 2400.ms,
              curve: Curves.easeInOut,
            ),
        const SizedBox(height: 14),
        const Text(
          'Takes 10 seconds · Then optionally rate projects.',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Footer
// ──────────────────────────────────────────────────────────────
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.borderSubtle.withValues(alpha: 0.0),
                AppColors.borderSubtle,
                AppColors.borderSubtle.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'UCSTGO · COMPUTER UNIVERSITY · TAUNGOO\nDEVELOPED BY SOEMOENAING',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
            letterSpacing: 1.6,
          ),
        ),
      ],
    );
  }
}
