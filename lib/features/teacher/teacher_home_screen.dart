import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/showcase_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/exhibition_stage.dart';

const String _kUcstLogoUrl =
    'https://upload.wikimedia.org/wikipedia/en/5/5d/Logo_ucst.png';

final _homeStatsProvider = FutureProvider.autoDispose<({
  Map<String, ({double avg, int count})> summary,
  Set<String> rated,
})>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  final deviceId =
      await ref.read(deviceIdServiceProvider).getOrCreateDeviceId();

  // Both are SQLite reads (a few ms).
  final rated = await db.getRatedProjectIds(deviceId);
  final localSummary = await db.getRatingsSummary();

  // Cache-first remote aggregate. If the network hasn't caught up yet,
  // we still want the user to see *something* for the projects they
  // just rated — otherwise they think the app ate their rating.
  final remote = ref.watch(rankingsProvider);

  // Merge strategy:
  //   - Prefer remote (aggregate across devices).
  //   - For any project not yet in remote (unsynced / first vote),
  //     fall back to the local row so the user sees their action.
  final merged = Map<String, ({double avg, int count})>.from(remote);
  localSummary.forEach((pid, stat) {
    if (!merged.containsKey(pid)) {
      merged[pid] = stat;
    }
  });

  return (summary: merged, rated: rated);
});

class TeacherHomeScreen extends ConsumerStatefulWidget {
  const TeacherHomeScreen({super.key});

  @override
  ConsumerState<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends ConsumerState<TeacherHomeScreen> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Kick a fresh pull once the page mounts (fixes the "0 for a few
    // seconds" flash after returning from rating).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Fire-and-forget sync (bounded internally by per-request timeouts).
      // ignore: discarded_futures
      ref.read(sheetsSyncServiceProvider).syncPending();
      // Kick a fresh pull immediately — the notifier's own serialization
      // ensures this doesn't stack with the periodic timer.
      // ignore: discarded_futures
      ref.read(rankingsProvider.notifier).refresh();
    });
    // Auto-refresh every 30s while home is visible.
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        ref.read(rankingsProvider.notifier).refresh();
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(showcaseProjectsProvider);
    final statsAsync = ref.watch(_homeStatsProvider);

    final summary = statsAsync.asData?.value.summary ??
        const <String, ({double avg, int count})>{};
    final ratedIds = statsAsync.asData?.value.rated ?? const <String>{};

    final total = projects.length;
    final rated = projects.where((p) => ratedIds.contains(p.id)).length;
    final remaining = total - rated;
    final progress = total == 0 ? 0.0 : rated / total;
    final allDone = total > 0 && remaining == 0;

    final globalAvg = computeGlobalAvg(summary);
    double scoreOf(ShowcaseProject p) {
      final stat = summary[p.id];
      if (stat == null || stat.count == 0) return 0.0;
      return bayesianScore(
        avg: stat.avg,
        count: stat.count,
        globalAvg: globalAvg,
        m: 5, // ← tune: 3 lenient, 5 balanced, 10 strict
      );
    }

    final ranked = projects
        .where((p) => (summary[p.id]?.count ?? 0) > 0)
        .toList()
      ..sort((a, b) {
        final cmp = scoreOf(b).compareTo(scoreOf(a));
        if (cmp != 0) return cmp;
        // Tiebreak by raw vote count (more votes wins).
        return (summary[b.id]?.count ?? 0)
            .compareTo(summary[a.id]?.count ?? 0);
      });

    final topThree = ranked.take(3).toList();
    final unrated = projects
        .where((p) => (summary[p.id]?.count ?? 0) == 0)
        .toList()
      ..sort((a, b) => a.title.compareTo(b.title));
    final allOrdered = <ShowcaseProject>[...ranked, ...unrated];

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        children: [
          const Positioned.fill(
            child: Opacity(opacity: 0.55, child: ExhibitionStage()),
          ),
          SafeArea(
            child: RefreshIndicator(
              color: AppColors.royalCobalt,
              onRefresh: () async {
                try {
                  // Fire-and-forget — sync can take many seconds if
                  // there are multiple pending items. Don't block the
                  // spinner on it.
                  // ignore: discarded_futures
                  ref.read(sheetsSyncServiceProvider).syncPending();

                  // Await only the fast pull, with a hard timeout so
                  // the spinner can never hang.
                  await ref
                      .read(rankingsProvider.notifier)
                      .refresh()
                      .timeout(
                        const Duration(seconds: 8),
                        onTimeout: () {},
                      );
                } catch (_) {
                  // Silent — spinner must always dismiss.
                } finally {
                  // Short delay so fast refreshes don't flicker.
                  await Future<void>.delayed(
                    const Duration(milliseconds: 350),
                  );
                }
              },
              child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _BrandBar(),
                  const SizedBox(height: 24),
                  _ProgressCard(
                    total: total,
                    rated: rated,
                    remaining: remaining,
                    progress: progress,
                    allDone: allDone,
                  ),
                  const SizedBox(height: 20),
                  _RateButton(
                    enabled: total > 0,
                    allDone: allDone,
                    onTap: () {
                      ref.invalidate(ratedProjectIdsProvider);
                      context.go('/rating');
                    },
                  ),
                  const SizedBox(height: 28),
                  _TopProjects(
                    projects: topThree,
                    summary: summary,
                    allProjects: allOrdered,
                  ),
                  const SizedBox(height: 28),
                  const _Footer(),
                ],
              ),
            ),
          ),
          ),
        ],
      ),
    );
  }
}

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
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.network(
              _kUcstLogoUrl,
              width: 38,
              height: 38,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox(
                width: 38,
                height: 38,
                child: Icon(
                  Icons.school_rounded,
                  color: AppColors.royalCobalt,
                  size: 22,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PROJECT EVALUATION',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: 1.4,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'UCSTGO · SHOWCASE 2025',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.total,
    required this.rated,
    required this.remaining,
    required this.progress,
    required this.allDone,
  });
  final int total, rated, remaining;
  final double progress;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          _Ring(progress: progress, allDone: allDone),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  allDone
                      ? 'All projects evaluated'
                      : '$rated of $total rated',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  allDone ? 'Nothing left to do.' : '$remaining remaining',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _Chip(
                      label: 'RATED',
                      value: '$rated',
                      color: AppColors.emeraldPop,
                    ),
                    const SizedBox(width: 8),
                    _Chip(
                      label: 'LEFT',
                      value: '$remaining',
                      color: AppColors.royalCobalt,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.progress, required this.allDone});
  final double progress;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final color = allDone ? AppColors.emeraldPop : AppColors.royalCobalt;
    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 8,
              backgroundColor: AppColors.surfaceElevated,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              strokeCap: StrokeCap.round,
            ),
          ),
          allDone
              ? Icon(Icons.check_rounded, color: color, size: 28)
              : Text(
                  '${(progress * 100).round()}%',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: color,
                    letterSpacing: -0.6,
                  ),
                ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label, value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _RateButton extends StatelessWidget {
  const _RateButton({
    required this.enabled,
    required this.allDone,
    required this.onTap,
  });
  final bool enabled;
  final bool allDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = allDone ? AppColors.emeraldPop : AppColors.royalCobalt;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: bg.withValues(alpha: 0.28),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                allDone ? Icons.replay_rounded : Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                allDone ? 'VIEW RATINGS' : 'RATE PROJECTS',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1.0,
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
// TOP PROJECTS (top 3 inline) + VIEW ALL opens a modal
// ──────────────────────────────────────────────────────────────
class _TopProjects extends StatelessWidget {
  const _TopProjects({
    required this.projects,
    required this.summary,
    required this.allProjects,
  });
  final List<ShowcaseProject> projects;
  final Map<String, ({double avg, int count})> summary;
  final List<ShowcaseProject> allProjects;

  void _openAll(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AllProjectsSheet(
        projects: allProjects,
        summary: summary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          Row(
            children: [
              const Icon(
                Icons.leaderboard_rounded,
                size: 18,
                color: AppColors.royalCobalt,
              ),
              const SizedBox(width: 8),
              const Text(
                'TOP PROJECTS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.4,
                ),
              ),
              const Spacer(),
              if (allProjects.length > 3)
                InkWell(
                  onTap: () => _openAll(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'VIEW ALL (${allProjects.length})',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppColors.royalCobalt,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.keyboard_arrow_right_rounded,
                          color: AppColors.royalCobalt,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (projects.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No ratings yet. Start rating to see the leaderboard.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            for (var i = 0; i < projects.length; i++) ...[
              _RankRow(
                rank: i + 1,
                project: projects[i],
                stat: summary[projects[i].id]!,
              ),
              if (i < projects.length - 1) const SizedBox(height: 8),
            ],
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
  final ({double avg, int count}) stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.royalCobalt.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$rank',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.royalCobalt,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              project.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.star_rounded,
            size: 14,
            color: AppColors.amberStar,
          ),
          const SizedBox(width: 3),
          Text(
            stat.avg.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 2),
          Text(
            '(${stat.count})',
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
          if (stat.count < 5) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 1,
              ),
              decoration: BoxDecoration(
                color: AppColors.textSecondary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'PROVISIONAL',
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Modal — full scrollable list of all projects
// ──────────────────────────────────────────────────────────────
class _AllProjectsSheet extends StatelessWidget {
  const _AllProjectsSheet({
    required this.projects,
    required this.summary,
  });
  final List<ShowcaseProject> projects;
  final Map<String, ({double avg, int count})> summary;

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.of(context).size.height * 0.88;
    return Container(
      constraints: BoxConstraints(maxHeight: maxH),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderSubtle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 12, 12),
            child: Row(
              children: [
                const Icon(
                  Icons.leaderboard_rounded,
                  size: 20,
                  color: AppColors.royalCobalt,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ALL PROJECTS',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Ranked by average score',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.borderSubtle),
          Flexible(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              itemCount: projects.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final p = projects[i];
                return _ModalRow(rank: i + 1, project: p, stat: summary[p.id]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ModalRow extends StatelessWidget {
  const _ModalRow({
    required this.rank,
    required this.project,
    required this.stat,
  });
  final int rank;
  final ShowcaseProject project;
  final ({double avg, int count})? stat;

  @override
  Widget build(BuildContext context) {
    final hasVotes = stat != null && stat!.count > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.royalCobalt.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$rank',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.royalCobalt,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  project.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  project.booth.isNotEmpty
                      ? '${project.track} · Booth ${project.booth}'
                      : project.track,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (hasVotes)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star_rounded,
                  size: 16,
                  color: AppColors.amberStar,
                ),
                const SizedBox(width: 3),
                Text(
                  stat!.avg.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  '(${stat!.count})',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            )
          else
            const Text(
              'Not rated',
              style: TextStyle(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();
  @override
  Widget build(BuildContext context) {
    return const Text(
      'UCSTGO · COMPUTER UNIVERSITY · TAUNGOO',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
        letterSpacing: 1.4,
      ),
    );
  }
}
