import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:uuid/uuid.dart';

import '../../../core/providers/showcase_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/vote_celebration_overlay.dart';
import 'star_labels.dart';

const _svgStarFilled = '''
<svg viewBox="0 0 24 24" fill="currentColor" xmlns="http://www.w3.org/2000/svg">
  <path d="M12 2.5l2.95 6.08 6.7.97-4.85 4.72 1.15 6.68L12 17.77l-5.95 3.18 1.14-6.68L2.35 9.55l6.7-.97L12 2.5z"/>
</svg>
''';

const _svgStarOutline = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M12 2.5l2.95 6.08 6.7.97-4.85 4.72 1.15 6.68L12 17.77l-5.95 3.18 1.14-6.68L2.35 9.55l6.7-.97L12 2.5z"
        stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/>
</svg>
''';

/// Modal dialog for rating a single project.
/// Shows stars, star label under them, and a confirmation step
/// ("This is final") before writing to DB + sheet.
class RatingDialog extends ConsumerStatefulWidget {
  const RatingDialog({super.key, required this.project});
  final ShowcaseProject project;

  @override
  ConsumerState<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends ConsumerState<RatingDialog> {
  int _stars = 0;
  bool _submitting = false;
  bool _celebrating = false;
  String? _statusLine;
  Color _statusColor = AppColors.acidLime;

  /// Show the "confirm — this is final" dialog. Returns true if confirmed.
  Future<bool> _confirmFinal() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: AppColors.borderSubtle.withValues(alpha: 0.7),
          ),
        ),
        title: const Text(
          'Confirm your rating',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$_stars\u2605',
              style: const TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w900,
                color: AppColors.solarGold,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              kStarLabels[_stars] ?? '',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'This rating is final and cannot be changed.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'CANCEL',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.royalCobalt,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'CONFIRM',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _submit() async {
    if (_submitting || _stars < 1) return;

    // Guard: is this project already rated on this device?
    final alreadyRated = ref
            .read(ratedProjectIdsProvider)
            .asData
            ?.value
            ?.contains(widget.project.id) ??
        false;
    if (alreadyRated) {
      setState(() {
        _statusColor = AppColors.solarGold;
        _statusLine = 'ALREADY RATED THIS PROJECT';
      });
      return;
    }

    if (!await _confirmFinal()) return;
    if (!mounted) return;

    setState(() {
      _submitting = true;
      _statusLine = null;
    });

    try {
      final db = ref.read(appDatabaseProvider);
      final deviceId =
          await ref.read(deviceIdServiceProvider).getOrCreateDeviceId();

      final inserted = await db.insertRatingIfAbsent(
        eventId: 'rt-${const Uuid().v4()}',
        deviceId: deviceId,
        projectId: widget.project.id,
        projectTitle: widget.project.title,
        score: _stars,
      );

      if (!inserted) {
        if (mounted) {
          setState(() {
            _statusColor = AppColors.solarGold;
            _statusLine = 'ALREADY RATED THIS PROJECT';
          });
        }
        return;
      }

      ref.invalidate(ratedProjectIdsProvider);

      // BUG FIX: this widget is disposed after the celebration (1.5s),
      // but syncPending() can take up to 8s. Once `ref` is dead,
      // ref.read() throws and refresh() never runs.
      // Capture the app-level ProviderContainer instead — it survives
      // this widget's disposal.
      final container = ProviderScope.containerOf(context, listen: false);
      unawaited(() async {
        try {
          await container.read(sheetsSyncServiceProvider).syncPending();
          await container.read(rankingsProvider.notifier).refresh();
        } catch (_) {/* logged by container */}
      }());

      await HapticFeedback.mediumImpact();

      if (!mounted) return;
      setState(() => _celebrating = true);

      // Show celebration, then auto-close.
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    final textTheme = Theme.of(context).textTheme;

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
        // Header: track chip + close
        Row(
          children: [
            Flexible(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
              onPressed:
                  _submitting ? null : () => Navigator.of(context).pop(),
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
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
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          project.summary,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),

        // Stars row
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var s = 1; s <= 5; s++)
              GestureDetector(
                onTap: _submitting
                    ? null
                    : () => setState(() => _stars = s),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: SvgPicture.string(
                    s <= _stars ? _svgStarFilled : _svgStarOutline,
                    width: 36,
                    height: 36,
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
        const SizedBox(height: 10),
        Text(
          _stars == 0
              ? 'Select a rating'
              : (_stars == 1
                  ? '${kStarLabels[_stars]} \u00b7 $_stars star'
                  : '${kStarLabels[_stars]} \u00b7 $_stars stars'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color:
                _stars == 0 ? AppColors.textSecondary : AppColors.solarGold,
          ),
        ),
        const SizedBox(height: 18),

        // Submit
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.royalCobalt,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            minimumSize: const Size(0, 48),
          ),
          onPressed:
              (!_submitting && _stars > 0) ? () => unawaited(_submit()) : null,
          child: Text(
            _submitting ? 'SAVING...' : 'SUBMIT RATING',
            style: const TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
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
