import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/showcase_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/exhibition_stage.dart';
import '../../core/widgets/pop_modal.dart';
import 'rating_controller.dart';
import 'widgets/rating_brand_bar.dart';
import 'widgets/rating_dialog.dart';
import 'widgets/rating_hero_copy.dart';
import 'widgets/rating_project_card.dart';
import 'widgets/rating_track_filter.dart';

/// Aggregate scores + this device's own scores.
final _ratingStatsProvider = FutureProvider.autoDispose<({
  Map<String, ProjectScoreStat> scores,
  Map<String, int> myRatings,
})>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  final deviceId =
      await ref.read(deviceIdServiceProvider).getOrCreateDeviceId();
  final summary = await db.getRatingsSummary();
  final mine = await db.getMyRatings(deviceId);
  return (
    scores: summary.map(
      (k, v) => MapEntry(k, ProjectScoreStat(avg: v.avg, count: v.count)),
    ),
    myRatings: mine,
  );
});

class ProjectRatingScreen extends ConsumerStatefulWidget {
  const ProjectRatingScreen({super.key, this.idleTimeout});

  /// Kept for call-site compatibility. Teacher flow does not use
  /// an idle timer.
  final Duration? idleTimeout;

  @override
  ConsumerState<ProjectRatingScreen> createState() =>
      _ProjectRatingScreenState();
}

class _ProjectRatingScreenState extends ConsumerState<ProjectRatingScreen> {
  late final RatingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = RatingController(ref);
    _controller.addListener(_onControllerChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller.triggerInitialSync();
    });
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openRatingModal(ShowcaseProject project) async {
    await showMaximalistPopDialog<void>(
      context: context,
      borderColor: project.accent,
      shadowColor: AppColors.electricCyan,
      builder: (_) => RatingDialog(project: project),
    );
    if (!mounted) return;
    ref.invalidate(ratedProjectIdsProvider);
    ref.invalidate(_ratingStatsProvider);
  }

  void _goHome() {
    // Rating screen is pushed via context.go('/rating'), so there is
    // no stack to pop — navigate explicitly to home.
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final allProjects = ref.watch(showcaseProjectsProvider);
    final ratedIds =
        ref.watch(ratedProjectIdsProvider).asData?.value ?? const <String>{};
    final shuffleSeed = ref.watch(projectShuffleSeedProvider);
    final statsAsync = ref.watch(_ratingStatsProvider);
    final isWide = MediaQuery.of(context).size.width >= 900;

    final tracks = <String>[
      'ALL',
      ...{for (final p in allProjects) p.track},
    ];

    final ordered = List<ShowcaseProject>.from(allProjects)
      ..sort((a, b) => a.id.compareTo(b.id))
      ..shuffle(Random(shuffleSeed));
    final filtered = _controller.selectedTrack == 'ALL'
        ? ordered
        : ordered
            .where((p) => p.track == _controller.selectedTrack)
            .toList();

    final scoresMap = statsAsync.asData?.value.scores ??
        const <String, ProjectScoreStat>{};
    final myRatings =
        statsAsync.asData?.value.myRatings ?? const <String, int>{};

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        children: [
          const Positioned.fill(
            child: Opacity(opacity: 0.55, child: ExhibitionStage()),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 48 : AppSpacing.lg,
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RatingBrandBar(onBack: _goHome),
                  SizedBox(height: isWide ? 36 : 24),
                  RatingHeroCopy(isWide: isWide),
                  SizedBox(height: isWide ? 24 : 18),
                  RatingTrackFilter(
                    tracks: tracks,
                    selected: _controller.selectedTrack,
                    onSelect: (t) {
                      setState(() => _controller.selectTrack(t));
                    },
                  ),
                  const SizedBox(height: 14),
                  _ProgressLine(
                    rated: ratedIds.length,
                    total: allProjects.length,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < filtered.length; i++) ...[
                    RatingProjectCard(
                      project: filtered[i],
                      stat: scoresMap[filtered[i].id],
                      myScore: myRatings[filtered[i].id],
                      onRate: () =>
                          unawaited(_openRatingModal(filtered[i])),
                    ),
                    if (i < filtered.length - 1)
                      const SizedBox(height: AppSpacing.md),
                  ],
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.rated, required this.total});
  final int rated;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : rated / total;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Text(
            '$rated OF $total RATED',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: AppColors.surfaceElevated,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.emeraldPop,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
