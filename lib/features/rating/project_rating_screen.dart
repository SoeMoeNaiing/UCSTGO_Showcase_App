
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:ucstgo_showcase_flutter_app/core/widgets/vote_celebration_overlay.dart';
import 'package:uuid/uuid.dart';

import '../../core/controllers/kiosk_idle_controller.dart';
import '../../core/providers/showcase_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/exhibition_stage.dart';
import '../../core/widgets/pop_modal.dart';
import '../../core/widgets/rating_momentum_widgets.dart';
import 'rating_controller.dart';

const _svgStarFilled = '''
<svg viewBox="0 0 24 24" fill="currentColor" xmlns="http://www.w3.org/2000/svg">
  <path d="M12 2.5l2.95 6.08 6.7.97-4.85 4.72 1.15 6.68L12 17.77l-5.95 3.18 1.14-6.68L2.35 9.55l6.7-.97L12 2.5z"/>
</svg>
''';

class ProjectRatingScreen extends ConsumerStatefulWidget {
  const ProjectRatingScreen({super.key});

  @override
  ConsumerState<ProjectRatingScreen> createState() =>
      _ProjectRatingScreenState();
}

class _ProjectRatingScreenState extends ConsumerState<ProjectRatingScreen> {
  late final RatingController _controller;
  late final KioskIdleController _idle;
  final ScrollController _scrollController = ScrollController();
  ShowcaseProject? _lastRatedProject;
  bool _showNextBoothBar = false;

  @override
  void initState() {
    super.initState();
    _controller = RatingController(ref);
    _idle = KioskIdleController(ref: ref, timeout: const Duration(seconds: 30));
    _controller.addListener(_onControllerChanged);
    _idle.attach(context: context, isMounted: () => mounted);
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
    _scrollController.dispose();
    _idle.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openRatingModal(ShowcaseProject project) async {
    _idle.ping();
    _idle.pause();
    try {
      await showMaximalistPopDialog<void>(
        context: context,
        borderColor: project.accent,
        shadowColor: AppColors.electricCyan,
        builder: (dialogContext) => _GlassRatingDialog(project: project),
      );
    } finally {
      if (mounted) {
        final ratedNow =
            ref.read(sessionRatedProjectsProvider).contains(project.id);
        _idle.resume();
        setState(() {
          if (ratedNow) {
            _lastRatedProject = project;
            _showNextBoothBar = true;
          }
        });
      }
    }
  }

  ShowcaseProject? _findNextUnrated(
    List<ShowcaseProject> candidates,
    Set<String> ratedIds,
  ) {
    for (final p in candidates) {
      if (!ratedIds.contains(p.id)) return p;
    }
    return null;
  }

  void _goHome() => _idle.goHomeNow(context);

  @override
  Widget build(BuildContext context) {
    final allProjects = ref.watch(showcaseProjectsProvider);
    final db = ref.watch(appDatabaseProvider);
    final tracks = <String>[
      'ALL',
      ...{for (final p in allProjects) p.track},
    ];
    final ratedIds = ref.watch(sessionRatedProjectsProvider);
    final shuffleSeed = ref.watch(sessionShuffleSeedProvider);
    final sessionOrdered = List<ShowcaseProject>.from(allProjects)
      ..sort((a, b) => a.id.compareTo(b.id))
      ..shuffle(Random(shuffleSeed));
    final filtered = _controller.selectedTrack == 'ALL'
        ? sessionOrdered
        : sessionOrdered
            .where((p) => p.track == _controller.selectedTrack)
            .toList();
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        children: [
          const Positioned.fill(
            child: Opacity(opacity: 0.55, child: ExhibitionStage()),
          ),
          Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) => _idle.ping(),
            onPointerMove: (_) => _idle.ping(),
            child: NotificationListener<ScrollNotification>(
              onNotification: (_) {
                _idle.ping();
                return false;
              },
              child: SafeArea(
                child: FutureBuilder(
                  future: _controller.loadProjectScores(db),
                  builder: (context, snapshot) {
                    final scoresMap =
                        snapshot.data ?? const <String, ProjectScoreStat>{};

                    return SingleChildScrollView(
                      key: const PageStorageKey<String>('rating_scroll'),
                      controller: _scrollController,
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 48 : AppSpacing.lg,
                        vertical: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _RatingBrandBar(onBack: _goHome),
                          SizedBox(height: isWide ? 36 : 24),
                          _HeroCopy(isWide: isWide),
                          SizedBox(height: isWide ? 24 : 18),
                          _ExpandableRatingLeaderboard(
                            projects: allProjects,
                            scoresById: scoresMap,
                          ),
                          SizedBox(height: isWide ? 24 : 18),
                          _TrackFilterRow(
                            tracks: tracks,
                            selected: _controller.selectedTrack,
                            onSelect: (t) {
                              _idle.ping();
                              setState(() => _controller.selectTrack(t));
                            },
                          ),
                          const SizedBox(height: 14),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: SessionProgressPill(
                              ratedCount: ratedIds.length,
                              totalCount: allProjects.length,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          for (var i = 0; i < filtered.length; i++) ...[
                            _GlassProjectCard(
                              project: filtered[i],
                              stat: scoresMap[filtered[i].id],
                              isRated: ratedIds.contains(filtered[i].id),
                              onRate: () =>
                                  unawaited(_openRatingModal(filtered[i])),
                            ),
                            if (i < filtered.length - 1)
                              const SizedBox(height: AppSpacing.md),
                          ],
                          const SizedBox(height: 40),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          if (_showNextBoothBar && _lastRatedProject != null)
            Builder(
              builder: (context) {
                final nextProject = _findNextUnrated(filtered, ratedIds);
                final remaining =
                    filtered.where((p) => !ratedIds.contains(p.id)).length;
                if (nextProject == null) return const SizedBox.shrink();
                return Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: MediaQuery.of(context).padding.bottom + AppSpacing.md,
                  child: NextUnratedBoothBar(
                    lastRatedTitle: _lastRatedProject!.title,
                    remainingCount: remaining,
                    nextProjectTitle: nextProject.title,
                    onRateNext: () {
                      setState(() => _showNextBoothBar = false);
                      unawaited(_openRatingModal(nextProject));
                    },
                    onDismiss: () =>
                        setState(() => _showNextBoothBar = false),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _RatingBrandBar extends StatelessWidget {
  const _RatingBrandBar({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 18,
                color: AppColors.textPrimary,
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
                'RATE PROJECTS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.royalCobalt,
                  letterSpacing: 1.6,
                ),
              ),
              SizedBox(height: 1),
              Text(
                'STEP 02 OF 02',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.royalCobalt.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.royalCobalt.withValues(alpha: 0.3),
            ),
          ),
          child: const Text(
            'UCSTGO',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.royalCobalt,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.isWide});
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Which project stood out?',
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
          'Tap any project to give it 1-5 stars. Rate as many as you like.',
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

class _TrackFilterRow extends StatelessWidget {
  const _TrackFilterRow({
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
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final t = tracks[i];
          final isSel = t == selected;
          return GestureDetector(
            onTap: () => onSelect(t),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSel ? AppColors.royalCobalt : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSel ? AppColors.royalCobalt : AppColors.borderSubtle,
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

class _ExpandableRatingLeaderboard extends StatefulWidget {
  const _ExpandableRatingLeaderboard({
    required this.projects,
    required this.scoresById,
  });

  final List<ShowcaseProject> projects;
  final Map<String, ProjectScoreStat> scoresById;

  @override
  State<_ExpandableRatingLeaderboard> createState() =>
      _ExpandableRatingLeaderboardState();
}

class _ExpandableRatingLeaderboardState
    extends State<_ExpandableRatingLeaderboard> {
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

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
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
                    Icons.emoji_events_rounded,
                    color: AppColors.solarGold,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'LIVE STANDINGS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _expanded ? 'COLLAPSE' : 'EXPAND (${sorted.length})',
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
                  _LeaderboardRankRow(
                    rank: i + 1,
                    project: visible[i],
                    stat: widget.scoresById[visible[i].id],
                  ),
                  if (i < visible.length - 1) const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderboardRankRow extends StatelessWidget {
  const _LeaderboardRankRow({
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

class _GlassProjectCard extends StatelessWidget {
  const _GlassProjectCard({
    required this.project,
    required this.stat,
    required this.isRated,
    required this.onRate,
  });

  final ShowcaseProject project;
  final ProjectScoreStat? stat;
  final bool isRated;
  final VoidCallback onRate;

  @override
  Widget build(BuildContext context) {
    final hasVotes = stat != null && stat!.count > 0;
    final hasImage = project.imageUrl != null &&
        project.imageUrl!.trim().startsWith('https://');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isRated
              ? AppColors.emeraldPop.withValues(alpha: 0.4)
              : AppColors.borderSubtle,
          width: isRated ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasImage)
            SizedBox(
              height: 168,
              width: double.infinity,
              child: Image.network(
                project.imageUrl!.trim(),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.surfaceElevated,
                  alignment: Alignment.center,
                  child: Text(
                    'IMAGE OFFLINE // ${project.booth.isNotEmpty ? project.booth : project.track}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: project.accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          project.track,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: project.accent,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    ProjectVoteStatusBadge(
                      isRatedInSession: isRated,
                      accentColor: project.accent,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  project.title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  project.team,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  project.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: AppColors.solarGold,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      hasVotes ? stat!.avg.toStringAsFixed(1) : '--',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '(${stat?.count ?? 0} votes)',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      height: 42,
                      child: isRated
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.emeraldPop
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.emeraldPop
                                      .withValues(alpha: 0.4),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 16,
                                    color: AppColors.emeraldPop,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'RATED',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.0,
                                      color: AppColors.emeraldPop,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : FilledButton.icon(
                              onPressed: onRate,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.royalCobalt,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.star_rounded, size: 16),
                              label: const Text(
                                'RATE',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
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

class _GlassRatingDialog extends ConsumerStatefulWidget {
  const _GlassRatingDialog({required this.project});

  final ShowcaseProject project;

  @override
  ConsumerState<_GlassRatingDialog> createState() => _GlassRatingDialogState();
}

class _GlassRatingDialogState extends ConsumerState<_GlassRatingDialog> {
  int _stars = 0;
  bool _submitting = false;
  bool _celebrating = false;
  String? _statusLine;
  Color _statusColor = AppColors.acidLime;

  String get _svgStarOutline => '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M12 2.5l2.95 6.08 6.7.97-4.85 4.72 1.15 6.68L12 17.77l-5.95 3.18 1.14-6.68L2.35 9.55l6.7-.97L12 2.5z" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/>
</svg>
''';

  Future<void> _closeWithTransition({
    required VoidCallback onBeforeClose,
    Duration hold = const Duration(milliseconds: 220),
  }) async {
    if (!mounted) {
      return;
    }
    onBeforeClose();
    await Future<void>.delayed(hold);
    if (!mounted) {
      return;
    }
    Navigator.of(context, rootNavigator: true).pop();
  }

  Future<void> _submitRating() async {
    if (_submitting || _stars < 1) {
      return;
    }

    if (ref.read(sessionRatedProjectsProvider).contains(widget.project.id)) {
      setState(() {
        _statusColor = AppColors.solarGold;
        _statusLine = 'ALREADY RATED IN THIS SESSION';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _statusLine = null;
    });

    try {
      final db = ref.read(appDatabaseProvider);
      final deviceId = await ref
          .read(deviceIdServiceProvider)
          .getOrCreateDeviceId();

      await db.insertRating(
        eventId: 'rt-${const Uuid().v4()}',
        deviceId: deviceId,
        projectId: widget.project.id,
        projectTitle: widget.project.title,
        score: _stars,
      );

      ref
          .read(sessionRatedProjectsProvider.notifier)
          .markRated(widget.project.id);
      unawaited(ref.read(sheetsSyncServiceProvider).syncPending());
      await HapticFeedback.mediumImpact();

      await _closeWithTransition(
        hold: const Duration(milliseconds: 700),
        onBeforeClose: () {
          setState(() {
            _celebrating = true;
            _statusColor = AppColors.acidLime;
            _statusLine = 'RATED $_stars/5';
          });
        },
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final project = widget.project;

    if (_celebrating) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        child: VoteCelebrationBurst(
          title: 'Rated $_stars/5!',
          subtitle: project.title,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: project.accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  project.track,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: project.accent,
                  ),
                ),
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
        const SizedBox(height: 6),
        Text(
          project.title,
          style: textTheme.headlineMedium?.copyWith(
            fontSize: 21,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          project.team,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 10),
        Text(
          project.summary,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var s = 1; s <= 5; s++)
              GestureDetector(
                onTap: _submitting ? null : () => setState(() => _stars = s),
                child:
                    Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: SvgPicture.string(
                            s <= _stars ? _svgStarFilled : _svgStarOutline,
                            width: 34,
                            height: 34,
                            colorFilter: ColorFilter.mode(
                              s <= _stars
                                  ? AppColors.solarGold
                                  : AppColors.textSecondary,
                              BlendMode.srcIn,
                            ),
                          ),
                        )
                        .animate(target: s <= _stars ? 1 : 0)
                        .scaleXY(
                          begin: 1.0,
                          end: 1.18,
                          duration: 160.ms,
                          curve: Curves.easeOutBack,
                        ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.royalCobalt,
            foregroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: (!_submitting && _stars > 0)
              ? () => unawaited(_submitRating())
              : null,
          child: Text(
            _submitting ? 'SAVING...' : 'SUBMIT RATING',
            style: const TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (_statusLine != null) ...[
          const SizedBox(height: 10),
          Text(
            _statusLine!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _statusColor,
            ),
          ),
        ],
      ],
    );
  }
}
