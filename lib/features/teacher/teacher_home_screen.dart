import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/showcase_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/pale_category_colors.dart';
import '../../core/services/csv_export_service.dart';
import '../../core/widgets/exhibition_stage.dart';

final _homeStatsProvider = FutureProvider<({
  Map<String, ({double avg, int count})> summary,
  Set<String> marked,
})>((ref) async {
  final marking = await ref.watch(teacherMarkingStateProvider.future);

  // Try remote first (aggregate all teachers from sheet).
  // Fall back to local marks if the network/cache is empty.
  Map<String, ({double avg, int count})> summary;
  try {
    final remote = await ref.watch(remoteMarksSummaryProvider.future);
    if (remote.isNotEmpty) {
      summary = remote;
    } else {
      summary = await ref.watch(allMarksSummaryProvider.future);
    }
  } catch (_) {
    summary = await ref.watch(allMarksSummaryProvider.future);
  }

  return (summary: summary, marked: marking.markedIds);
});

class TeacherHomeScreen extends ConsumerStatefulWidget {
  const TeacherHomeScreen({super.key});

  @override
  ConsumerState<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends ConsumerState<TeacherHomeScreen>
    with WidgetsBindingObserver {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Capture the ProviderContainer — survives widget disposal,
    // unlike `ref` which throws after deactivation.
    final container = ProviderScope.containerOf(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      // 1. Push pending marks
      try {
        await container.read(sheetsSyncServiceProvider).syncPending();
      } catch (_) {}
      if (!mounted) return;

      // 2. Refresh rankings (fire-and-forget pull)
      try {
        await container.read(rankingsProvider.notifier).refresh();
      } catch (_) {}
      if (!mounted) return;

      // 3. Pull this teacher's marks from server for cross-device sync
      final teacherName = container.read(teacherNameProvider);
      if (teacherName != null) {
        try {
          await container
              .read(teacherMarksPullerProvider(teacherName).future);
        } catch (_) {}
        if (!mounted) return;

        container.invalidate(teacherMarkingStateProvider);
        container.invalidate(allMarksSummaryProvider);
        container.invalidate(allMarksCompletionProvider);
      }
    });

      // Check that this teacher is still registered in the sheet
      if (mounted) {
        _checkTeacherStillExists();
      }

    // Auto-refresh every 30s while home is visible.
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      try {
        ref.read(rankingsProvider.notifier).refresh();
      } catch (_) {}
      // Also check teacher is still valid every 30s
      _checkTeacherStillExists();
    });
  }

  Future<void> _forceSync() async {
    // Verify teacher still exists before this action
    if (!await _checkTeacherStillExists()) return;
    final service = ref.read(sheetsSyncServiceProvider);
    if (!service.isConfigured) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Webhook URL not set. Pass --dart-define-from-file=dart_defines.json',
          ),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 5),
        ),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Syncing…'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
    final report = await service.syncPending();
    if (!mounted) return;
    final msg = report.failedCount > 0
        ? 'Synced ${report.syncedMarks} marks, ${report.syncedFeedback} feedback, ${report.syncedRatings} ratings. Failed: ${report.failedCount}'
        : 'Synced ${report.syncedMarks} marks, ${report.syncedFeedback} feedback, ${report.syncedRatings} ratings. All good ✓';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 5),
      ),
    );
    // Refresh rankings after push
    ref.invalidate(remoteMarksSummaryProvider);
    ref.invalidate(allMarksSummaryProvider);
  }

  /// Verify the current teacher still exists and is active.
  /// Returns `true` if valid (or check skipped due to network error),
  /// `false` if the account was deleted/deactivated — in which case local
  /// storage is cleared and the app returns to the login screen.
  Future<bool> _checkTeacherStillExists() async {
    final teacherName = ref.read(teacherNameProvider);
    if (teacherName == null || teacherName.isEmpty) return true;

    final service = ref.read(sheetsSyncServiceProvider);
    if (!service.isConfigured) return true;

    try {
      final status = await service.checkTeacher(teacherName);
      // Network error — skip (don't wipe on transient failures)
      if (status == null) return true;

      // Teacher still exists and active → all good
      if (status.exists && status.active) return true;

      // Teacher deleted or deactivated — clear local storage
      // ignore: avoid_print
      print('=== teacher "$teacherName" no longer valid — clearing local ===');

      // Delete this teacher's marks from local DB
      final db = ref.read(appDatabaseProvider);
      try {
        await db.deleteMyMarks(teacherName);
      } catch (_) {}

      // Also clear any cached rankings that might be stale
      try {
        await ref.read(marksRankingsCacheProvider).write(const {});
      } catch (_) {}

      // Clear identity → main_teacher gate shows login screen
      await ref.read(teacherNameProvider.notifier).clear();
      await ref.read(teacherTypeProvider.notifier).clear();
      // Same invalidation as logout for consistency
      ref.invalidate(teacherMarkingStateProvider);
      ref.invalidate(allMarksSummaryProvider);
      ref.invalidate(remoteMarksSummaryProvider);
      ref.invalidate(allMarksCompletionProvider);
      return false;
    } catch (_) {
      return true;
    }
  }

  Future<void> _downloadMyMarks() async {
    // Verify teacher still exists before this action
    if (!await _checkTeacherStillExists()) return;
    final teacherName = ref.read(teacherNameProvider);
    if (teacherName == null) return;
    final db = ref.read(appDatabaseProvider);
    final marks = await db.getAllMarksByTeacher(teacherName);
    if (marks.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No marks yet — mark a project first.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }
    final csv = CsvExportService.buildMyMarksCsv(marks);
    final stamp = DateTime.now().toIso8601String().substring(0, 10);
    final safeName = CsvExportService.safeFilenamePart(teacherName);
    final path = await CsvExportService.saveCsv(
      filename: 'ucstgo_my_marks_${safeName}_$stamp.csv',
      csv: csv,
    );
    if (!mounted) return;
    if (path != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved to: $path'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save. Go to Settings → Apps → Project Evaluation → '
            'Permissions → All files access → Allow.',
          ),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 6),
        ),
      );
    }
  }

  Future<void> _downloadAllMarks() async {
    // Verify teacher still exists before this action
    if (!await _checkTeacherStillExists()) return;
    final service = ref.read(sheetsSyncServiceProvider);
    final teacherType = ref.read(teacherTypeProvider) ?? '';
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fetching marks from sheet…'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
    final marks = await service.pullAllMarks(
      type: teacherType.isEmpty ? null : teacherType,
    );
    if (!mounted) return;
    if (marks == null || marks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not fetch marks — check network.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final csv = CsvExportService.buildAllMarksCsv(marks);
    final stamp = DateTime.now().toIso8601String().substring(0, 10);
    final typePart = teacherType.isEmpty
        ? 'all'
        : CsvExportService.safeFilenamePart(teacherType);
    final path = await CsvExportService.saveCsv(
      filename: 'ucstgo_${typePart}_marks_$stamp.csv',
      csv: csv,
    );
    if (!mounted) return;
    if (path != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved to: $path'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save. Check storage permission in Settings.',
          ),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 6),
        ),
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed && mounted) {
      // App returned to foreground — immediately verify teacher still valid
      _checkTeacherStillExists();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(showcaseProjectsProvider);
    final statsAsync = ref.watch(_homeStatsProvider);

    final summary = statsAsync.value?.summary ??
        const <String, ({double avg, int count})>{};

    // ignore: avoid_print
    print('DEBUG home summary: type=${ref.read(teacherTypeProvider)} '
        'count=${summary.length} entries=${summary.entries.take(3).map((e) => "${e.key}=${e.value.avg.toStringAsFixed(1)}(${e.value.count})").toList()}');
    final ratedIds = statsAsync.value?.marked ?? const <String>{};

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

    // Group projects by category (track)
    final Map<String, List<ShowcaseProject>> byTrack = {};
    for (final p in projects) {
      (byTrack[p.track] ??= []).add(p);
    }

    final Map<String, List<ShowcaseProject>> rankedByTrack = {};
    final Map<String, List<ShowcaseProject>> unrankedByTrack = {};
    for (final entry in byTrack.entries) {
      final track = entry.key;
      final trackProjects = entry.value;
      final rated = trackProjects
          .where((p) => (summary[p.id]?.count ?? 0) > 0)
          .toList()
        ..sort((a, b) {
          final cmp = scoreOf(b).compareTo(scoreOf(a));
          if (cmp != 0) return cmp;
          return (summary[b.id]?.count ?? 0)
              .compareTo(summary[a.id]?.count ?? 0);
        });
      final unrated = trackProjects
          .where((p) => (summary[p.id]?.count ?? 0) == 0)
          .toList()
        ..sort((a, b) => a.title.compareTo(b.title));
      rankedByTrack[track] = rated;
      unrankedByTrack[track] = unrated;
    }

    final sortedTracks = byTrack.keys.toList()
      ..sort((a, b) {
        final aCount = rankedByTrack[a]?.length ?? 0;
        final bCount = rankedByTrack[b]?.length ?? 0;
        if (aCount != bCount) return bCount.compareTo(aCount);
        return a.compareTo(b);
      });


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
                  await ref
                      .read(sheetsSyncServiceProvider)
                      .syncPending();
                  final tName = ref.read(teacherNameProvider);
                  if (tName != null) {
                    await ref
                        .read(teacherMarksPullerProvider(tName).future);
                  }
                  ref.invalidate(remoteMarksSummaryProvider);
                  ref.invalidate(allMarksSummaryProvider);
                  ref.invalidate(teacherMarkingStateProvider);
                  ref.invalidate(allMarksCompletionProvider);
                  ref.invalidate(allMarksCompletionProvider);
                  await ref.read(remoteMarksSummaryProvider.future);
                } catch (_) {}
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
                      context.go('/rating');
                    },
                  ),
                  const SizedBox(height: 28),
                  _TopProjectsByCategory(
                    tracks: sortedTracks,
                    rankedByTrack: rankedByTrack,
                    unrankedByTrack: unrankedByTrack,
                    summary: summary,
                  ),
                  const SizedBox(height: 28),
                  _DownloadButtons(
                    teacherName: ref.watch(teacherNameProvider),
                    onDownloadMine: _downloadMyMarks,
                    onDownloadAll: _downloadAllMarks,
                  ),
                  const SizedBox(height: 10),
                  _SyncButton(onSync: _forceSync),
                  const SizedBox(height: 20),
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
class _BrandBar extends ConsumerWidget {
  const _BrandBar();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(teacherNameProvider) ?? '';
    final type = ref.watch(teacherTypeProvider) ?? '';
    final displaySubtitle = name.isEmpty
        ? ''
        : (type.isEmpty ? 'Signed in as $name' : 'Signed in as $name · $type');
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
            child: Image.asset(
              'assets/images/Logo_ucst.png',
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'JUDGE DESK',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                displaySubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
        if (name.isNotEmpty)
          TextButton.icon(
            onPressed: () => _confirmLogout(context, ref),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(
              Icons.logout_rounded,
              size: 14,
              color: AppColors.coralAlert,
            ),
            label: const Text(
              'Log out',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.coralAlert,
              ),
            ),
          ),
      ],
    );
  }
}

Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surface,
      title: const Text(
        'Log out?',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      content: const Text(
        'Your marks are saved under your name. '
        'You can sign back in anytime with the same credentials.',
        style: TextStyle(fontSize: 13, height: 1.4),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('CANCEL'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.coralAlert,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('LOG OUT'),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await ref.read(teacherNameProvider.notifier).clear();
    await ref.read(teacherTypeProvider.notifier).clear();
    // Clear sets provider to null → TeacherApp rebuilds → entry screen.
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF042F2E),
                Color(0xFF0891B2),
                Color(0xFF0F172A),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0891B2).withValues(alpha: 0.30),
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
                allDone ? 'VIEW MARKS' : 'MARK PROJECT',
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
class _TopProjectsByCategory extends StatelessWidget {
  const _TopProjectsByCategory({
    required this.tracks,
    required this.rankedByTrack,
    required this.unrankedByTrack,
    required this.summary,
  });

  final List<String> tracks;
  final Map<String, List<ShowcaseProject>> rankedByTrack;
  final Map<String, List<ShowcaseProject>> unrankedByTrack;
  final Map<String, ({double avg, int count})> summary;

  @override
  Widget build(BuildContext context) {
    if (tracks.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < tracks.length; i++) ...[
          _CategoryRankingCard(
            track: tracks[i],
            ranked: rankedByTrack[tracks[i]] ?? const [],
            unranked: unrankedByTrack[tracks[i]] ?? const [],
            summary: summary,
          ),
          if (i < tracks.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _CategoryRankingCard extends StatelessWidget {
  const _CategoryRankingCard({
    required this.track,
    required this.ranked,
    required this.unranked,
    required this.summary,
  });

  final String track;
  final List<ShowcaseProject> ranked;
  final List<ShowcaseProject> unranked;
  final Map<String, ({double avg, int count})> summary;

  void _openAll(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CategoryRankingSheet(
        track: track,
        ranked: ranked,
        unranked: unranked,
        summary: summary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topThree = ranked.take(3).toList();
    final totalInTrack = ranked.length + unranked.length;
    final hasRanked = ranked.isNotEmpty;
    // Pale color from the top-ranked project's accentHex — falls back to
    // first unranked, then hash-based (only for empty categories)
    final Color paleColor;
    if (ranked.isNotEmpty) {
      paleColor = paleFromAccent(ranked.first.accent);
    } else if (unranked.isNotEmpty) {
      paleColor = paleFromAccent(unranked.first.accent);
    } else {
      paleColor = paleColorForCategory(track);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: paleGradient(paleColor),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: paleColor.withValues(alpha: 0.35),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: paleColor.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: icon + name + count + VIEW ALL (right) ──
          Row(
            children: [
              Icon(
                Icons.leaderboard_rounded,
                size: 16,
                color: paleColor.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  track,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: paleColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${ranked.length}/$totalInTrack',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: paleColor.withValues(alpha: 0.95),
                  ),
                ),
              ),
              if (totalInTrack > 0) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => _openAll(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'VIEW ALL',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: AppColors.royalCobalt,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(width: 1),
                        const Icon(
                          Icons.keyboard_arrow_right_rounded,
                          color: AppColors.royalCobalt,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          // ── Body ──
          if (!hasRanked)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                totalInTrack > 0
                    ? 'No marks yet in this category. Tap VIEW ALL to see projects.'
                    : 'No projects yet in this category.',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else
            for (var i = 0; i < topThree.length; i++) ...[
              _RankRow(
                rank: i + 1,
                project: topThree[i],
                stat: summary[topThree[i].id]!,
              ),
              if (i < topThree.length - 1) const SizedBox(height: 8),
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

  Color get _paleColor => paleFromAccent(project.accent);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _paleColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _paleColor.withValues(alpha: 0.30),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _paleColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$rank',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: _paleColor.withValues(alpha: 0.95),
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

        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Modal — full scrollable list of all projects
// ──────────────────────────────────────────────────────────────
class _CategoryRankingSheet extends StatelessWidget {
  const _CategoryRankingSheet({
    required this.track,
    required this.ranked,
    required this.unranked,
    required this.summary,
  });

  final String track;
  final List<ShowcaseProject> ranked;
  final List<ShowcaseProject> unranked;
  final Map<String, ({double avg, int count})> summary;

  @override
  Widget build(BuildContext context) {
    final all = [...ranked, ...unranked];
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
                Icon(
                  Icons.leaderboard_rounded,
                  size: 20,
                  color: (ranked.isNotEmpty
                          ? paleFromAccent(ranked.first.accent)
                          : unranked.isNotEmpty
                              ? paleFromAccent(unranked.first.accent)
                              : paleColorForCategory(track))
                      .withValues(alpha: 0.9),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        track,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ranked by average · ${ranked.length} rated',
                        style: const TextStyle(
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
              itemCount: all.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final p = all[i];
                return _ModalRow(
                  rank: i + 1,
                  project: p,
                  stat: summary[p.id],
                );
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

  Color get _paleColor => paleFromAccent(project.accent);

  @override
  Widget build(BuildContext context) {
    final hasVotes = stat != null && stat!.count > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _paleColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _paleColor.withValues(alpha: 0.30),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _paleColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$rank',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: _paleColor.withValues(alpha: 0.95),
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

// ──────────────────────────────────────────────────────────────
// Download buttons
// ──────────────────────────────────────────────────────────────
class _DownloadButtons extends ConsumerWidget {
  const _DownloadButtons({
    required this.teacherName,
    required this.onDownloadMine,
    required this.onDownloadAll,
  });

  final String? teacherName;
  final Future<void> Function() onDownloadMine;
  final Future<void> Function() onDownloadAll;

  /// Pluralize "External Judge" → "External Judges"
  static String _pluralType(String type, int count) {
    if (type.isEmpty) return count == 1 ? 'teacher' : 'teachers';
    if (type.endsWith('s') || type.endsWith('S')) return type;
    return '${type}s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final markingAsync = ref.watch(teacherMarkingStateProvider);
    final myMarkCount = markingAsync.value?.myMarks.length ?? 0;
    final canDownloadMine = myMarkCount > 0;

    final completionAsync = ref.watch(allMarksCompletionProvider);
    final completion = completionAsync.value;
    final currentType = ref.watch(teacherTypeProvider) ?? '';

    final isChecking = completionAsync.isLoading && completion == null;
    final serverOk = completion?.ok == true;
    final allComplete = completion?.allComplete == true;
    final teachers = completion?.teachers ?? const [];
    final totalTeachers = teachers.length;
    final completeCount = teachers.where((t) => t.complete).length;
    final remaining = totalTeachers - completeCount;
    final plural = _pluralType(currentType, totalTeachers);

    // Dynamic label — type scoped
    final String allTitle;
    if (currentType.isEmpty) {
      allTitle = "Download all teachers' marks";
    } else {
      allTitle = "Download all $plural' marks";
    }

    String allSubtitle;
    IconData allIcon;
    Color? allAccent;
    bool allEnabled;

    if (isChecking) {
      allSubtitle = 'Checking $plural…';
      allIcon = Icons.hourglass_empty_rounded;
      allAccent = null;
      allEnabled = false;
    } else if (!serverOk) {
      allSubtitle = 'Offline · pull to refresh';
      allIcon = Icons.refresh_rounded;
      allAccent = null;
      allEnabled = false;
    } else if (totalTeachers == 0) {
      allSubtitle = 'No $plural marks yet';
      allIcon = Icons.lock_outline_rounded;
      allAccent = null;
      allEnabled = false;
    } else if (allComplete) {
      allSubtitle =
          'All $totalTeachers $plural · ${completion?.totalProjects ?? 0} projects';
      allIcon = Icons.groups_rounded;
      allAccent = AppColors.emeraldPop;
      allEnabled = true;
    } else {
      allSubtitle = '$completeCount/$totalTeachers · $remaining left';
      allIcon = Icons.lock_outline_rounded;
      allAccent = null;
      allEnabled = false;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DownloadCard(
          icon: Icons.person_rounded,
          title: 'Download my marks',
          subtitle: canDownloadMine
              ? '$myMarkCount project${myMarkCount == 1 ? "" : "s"} marked'
              : 'No marks yet',
          enabled: canDownloadMine,
          onTap: onDownloadMine,
        ),
        const SizedBox(height: 10),
        _DownloadCard(
          icon: allIcon,
          title: allTitle,
          subtitle: allSubtitle,
          enabled: allEnabled,
          onTap: onDownloadAll,
          accent: allAccent,
          locked: !allEnabled,
        ),
      ],
    );
  }
}

class _DownloadCard extends StatelessWidget {
  const _DownloadCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onTap,
    this.accent,
    this.locked = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final Future<void> Function() onTap;
  final Color? accent;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final color = enabled
        ? (accent ?? AppColors.royalCobalt)
        : AppColors.textSecondary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? () => onTap() : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: enabled
                  ? color.withValues(alpha: 0.45)
                  : AppColors.borderSubtle,
              width: enabled ? 1.3 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: enabled ? 0.14 : 0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: enabled
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                locked
                    ? Icons.lock_rounded
                    : (enabled
                        ? Icons.download_rounded
                        : Icons.lock_rounded),
                size: 18,
                color: enabled ? color : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyncButton extends ConsumerWidget {
  const _SyncButton({required this.onSync});
  final Future<void> Function() onSync;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(sheetsSyncServiceProvider);
    final configured = service.isConfigured;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: configured ? () => onSync() : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Row(
            children: [
              Icon(
                configured ? Icons.sync_rounded : Icons.wifi_off_rounded,
                size: 16,
                color: configured
                    ? AppColors.royalCobalt
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  configured
                      ? 'Sync now (push to sheet)'
                      : 'Webhook not configured',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: configured
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              if (configured)
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 14,
                  color: AppColors.royalCobalt,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
