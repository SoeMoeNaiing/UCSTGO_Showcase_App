import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/showcase_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/theme/pale_category_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/exhibition_stage.dart';
import '../../core/widgets/pop_modal.dart';
import '../marking/marking_dialog.dart';

class ProjectRatingScreen extends ConsumerStatefulWidget {
  const ProjectRatingScreen({super.key, this.idleTimeout});
  final Duration? idleTimeout;

  @override
  ConsumerState<ProjectRatingScreen> createState() =>
      _ProjectRatingScreenState();
}

class _ProjectRatingScreenState extends ConsumerState<ProjectRatingScreen> {
  bool _dialogOpen = false;
  String _selectedTrack = 'ALL';

  void _selectTrack(String t) {
    if (_selectedTrack == t) return;
    setState(() => _selectedTrack = t);
  }

  Future<void> _openMarkingDialog(ShowcaseProject project) async {
    // Prevent double-dialog when MARK is tapped rapidly.
    if (_dialogOpen) return;
    _dialogOpen = true;
    try {
      // Verify teacher account still valid before opening the dialog.
      final teacherName = ref.read(teacherNameProvider);
      if (teacherName != null && teacherName.isNotEmpty) {
        try {
          final service = ref.read(sheetsSyncServiceProvider);
          if (service.isConfigured) {
            final status = await service.checkTeacher(teacherName);
            if (status != null && (!status.exists || !status.active)) {
              // Account gone — clear local and bounce to login
              // ignore: avoid_print
              print('=== account gone before marking — clearing ===');
              try {
                await ref.read(appDatabaseProvider).deleteMyMarks(teacherName);
              } catch (_) {}
              await ref.read(teacherNameProvider.notifier).clear();
              await ref.read(teacherTypeProvider.notifier).clear();
              return;
            }
          }
        } catch (_) {}
      }

      if (!mounted) return;
      await showMaximalistPopDialog<void>(
        context: context,
        borderColor: project.accent,
        shadowColor: AppColors.electricCyan,
        builder: (_) => MarkingDialog(project: project),
      );
      if (!mounted) return;
      ref.invalidate(teacherMarkingStateProvider);
      ref.invalidate(allMarksSummaryProvider);
    } finally {
      _dialogOpen = false;
    }
  }

  void _goHome() => context.go('/');

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(showcaseProjectsProvider);
    final markingAsync = ref.watch(teacherMarkingStateProvider);
    final summaryAsync = ref.watch(allMarksSummaryProvider);

    final markedIds =
        markingAsync.asData?.value.markedIds ?? const <String>{};
    final myMarks = markingAsync.asData?.value.myMarks ?? const {};
    final summary = summaryAsync.asData?.value ?? const {};

    final tracks = <String>['ALL', ...{for (final p in projects) p.track}];
    final ordered = List<ShowcaseProject>.from(projects)
      ..sort((a, b) => a.id.compareTo(b.id));
    final filtered = _selectedTrack == 'ALL'
        ? ordered
        : ordered.where((p) => p.track == _selectedTrack).toList();
    final isWide = MediaQuery.of(context).size.width >= 900;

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
                  _Header(onBack: _goHome),
                  SizedBox(height: isWide ? 28 : 18),
                  Text(
                    'Judge Desk',
                    style: TextStyle(
                      fontSize: isWide ? 36 : 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Score each criterion out of its max. Update anytime.'
                    ,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: isWide ? 24 : 16),
                  _TrackFilter(
                    tracks: tracks,
                    selected: _selectedTrack,
                    onSelect: _selectTrack,
                  ),
                  const SizedBox(height: 14),
                  _ProgressLine(
                    marked: markedIds.length,
                    total: projects.length,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < filtered.length; i++) ...[
                    _MarkingCard(
                      project: filtered[i],
                      myMark: myMarks[filtered[i].id],
                      aggregate: summary[filtered[i].id],
                      onTap: () =>
                          unawaited(_openMarkingDialog(filtered[i])),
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

class _Header extends StatelessWidget {
  const _Header({required this.onBack});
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
                'MARK PROJECTS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.royalCobalt,
                  letterSpacing: 1.4,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '50-MARK RUBRIC',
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

class _TrackFilter extends StatelessWidget {
  const _TrackFilter({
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
        itemBuilder: (_, i) {
          final t = tracks[i];
          final sel = t == selected;
          return GestureDetector(
            onTap: () => onSelect(t),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: sel ? kButtonGradient : null,
                color: sel ? null : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: sel
                      ? Colors.transparent
                      : AppColors.borderSubtle,
                ),
                boxShadow: sel
                    ? [
                        BoxShadow(
                          color: const Color(0xFF0891B2)
                              .withValues(alpha: 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                t,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: sel ? FontWeight.w800 : FontWeight.w700,
                  letterSpacing: 0.8,
                  color:
                      sel ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.marked, required this.total});
  final int marked;
  final int total;
  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : marked / total;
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
            '$marked OF $total MARKED',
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
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.emeraldPop),
            ),
          ),
        ),
      ],
    );
  }
}

class _MarkingCard extends StatelessWidget {
  const _MarkingCard({
    required this.project,
    required this.myMark,
    required this.aggregate,
    required this.onTap,
  });
  final ShowcaseProject project;
  final ({double total, double c1, double c2, double c3, double c4, double c5, String teacherType, String category, String remarkC1, String remarkC2, String remarkC3, String remarkC4, String remarkC5, String overallRemark})? myMark;
  final ({double avg, int count})? aggregate;
  final VoidCallback onTap;

  bool get _marked => myMark != null;

  @override
  Widget build(BuildContext context) {
    final paleColor = paleFromAccent(project.accent);

    return Container(
      decoration: BoxDecoration(
        gradient: paleGradient(paleColor),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _marked
              ? AppColors.emeraldPop.withValues(alpha: 0.55)
              : paleColor.withValues(alpha: 0.30),
          width: _marked ? 1.5 : 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: paleColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    project.track,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                      color: project.accent,
                    ),
                  ),
                ),
              ),
              if (project.booth.isNotEmpty) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Text(
                      'BOOTH ${project.booth}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            project.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              height: 1.25,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.4,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            project.team,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            project.summary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              height: 1.45,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (aggregate != null && aggregate!.count > 0) ...[
                const Icon(
                  Icons.leaderboard_rounded,
                  size: 14,
                  color: AppColors.amberStar,
                ),
                const SizedBox(width: 3),
                Text(
                  '${aggregate!.avg.toStringAsFixed(1)} / 50',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  '(${aggregate!.count})',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const Spacer(),
              if (_marked) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldPop.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.emeraldPop.withValues(alpha: 0.55),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_rounded,
                        size: 12,
                        color: AppColors.emeraldPop,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${myMark!.total == myMark!.total.roundToDouble() ? myMark!.total.toInt() : myMark!.total} / 50',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: AppColors.emeraldPop,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                GradientButtonIcon(
                  onPressed: onTap,
                  padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 9),
                  borderRadius: 10,
                  minHeight: 36,
                  icon: const Icon(
                                    Icons.playlist_add_check_rounded,
                                    size: 14,
                                  ),
                  label: const Text(
                                    'UPDATE',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                ),
              ]
              else
                GradientButtonIcon(
                  onPressed: onTap,
                  padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 9),
                  borderRadius: 10,
                  minHeight: 36,
                  icon: const Icon(
                                    Icons.playlist_add_check_rounded,
                                    size: 14,
                                  ),
                  label: const Text(
                                    'MARK',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Compact guide banner — appears under the hero copy
// ──────────────────────────────────────────────────────────────
class _MarkingTipBanner extends StatelessWidget {
  const _MarkingTipBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.royalCobalt.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.royalCobalt.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_outline_rounded,
            size: 15,
            color: AppColors.royalCobalt,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Score each criterion out of its max. Update anytime.'
              'You can update your marks anytime.',
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

