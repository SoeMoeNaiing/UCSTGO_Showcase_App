import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/providers/showcase_providers.dart';
import '../../core/theme/app_colors.dart';
import 'marking_criteria.dart';

/// Threshold at or above which a criterion is considered "high" and
/// requires a justification remark.
const int _kHighMarkThreshold = 9;

class MarkingDialog extends ConsumerStatefulWidget {
  const MarkingDialog({super.key, required this.project});
  final ShowcaseProject project;

  @override
  ConsumerState<MarkingDialog> createState() => _MarkingDialogState();
}

class _MarkingDialogState extends ConsumerState<MarkingDialog> {
  late final Map<String, int> _marks = {
    for (final c in kMarkingCriteria) c.key: 0,
  };
  late final Map<String, TextEditingController> _criterionRemarks = {
    for (final c in kMarkingCriteria) c.key: TextEditingController(),
  };
  final _overallRemarkCtrl = TextEditingController();
  bool _submitting = false;
  String? _error;

  int get _total => _marks.values.fold(0, (a, b) => a + b);

  /// True when any criterion is at or above the high-mark threshold.
  bool get _anyHigh => _marks.values.any((v) => v >= _kHighMarkThreshold);

  /// True when every criterion at or above the threshold has a filled remark.
  bool get _allCriterionRemarksFilled {
    for (final c in kMarkingCriteria) {
      final v = _marks[c.key] ?? 0;
      if (v >= _kHighMarkThreshold &&
          _criterionRemarks[c.key]!.text.trim().isEmpty) {
        return false;
      }
    }
    return true;
  }

  @override
  void dispose() {
    for (final ctrl in _criterionRemarks.values) {
      ctrl.dispose();
    }
    _overallRemarkCtrl.dispose();
    super.dispose();
  }

  Future<bool> _confirmFinal() async {
    final c = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Confirm marks',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$_total / $kTotalMaxMarks',
              style: const TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w900,
                color: AppColors.royalCobalt,
                letterSpacing: -1.0,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This submission is final and cannot be changed.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.royalCobalt,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'CONFIRM',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    return c == true;
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final teacherName = ref.read(teacherNameProvider);
    if (teacherName == null) return;

    if (_total == 0) {
      setState(() => _error = 'Give marks on at least one criterion.');
      return;
    }
    if (!_allCriterionRemarksFilled) {
      setState(() =>
          _error = 'Add a remark for each criterion scoring 9 or above.');
      return;
    }
    if (!await _confirmFinal()) return;
    if (!mounted) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final db = ref.read(appDatabaseProvider);
      String _criterionRemark(String key) {
        final v = _marks[key] ?? 0;
        if (v < _kHighMarkThreshold) return '';
        return _criterionRemarks[key]!.text.trim();
      }

      final inserted = await db.insertMarkIfAbsent(
        eventId: 'mk-${const Uuid().v4()}',
        teacherName: teacherName,
        projectId: widget.project.id,
        projectTitle: widget.project.title,
        category: widget.project.track,
        c1: _marks['c1'] ?? 0,
        c2: _marks['c2'] ?? 0,
        c3: _marks['c3'] ?? 0,
        c4: _marks['c4'] ?? 0,
        c5: _marks['c5'] ?? 0,
        total: _total,
        remarkC1: _criterionRemark('c1'),
        remarkC2: _criterionRemark('c2'),
        remarkC3: _criterionRemark('c3'),
        remarkC4: _criterionRemark('c4'),
        remarkC5: _criterionRemark('c5'),
        overallRemark: _overallRemarkCtrl.text.trim(),
      );
      if (!inserted) {
        if (mounted) {
          setState(() {
            _error = 'Already marked this project.';
            _submitting = false;
          });
        }
        return;
      }
      ref.invalidate(teacherMarkingStateProvider);
      ref.invalidate(allMarksSummaryProvider);
      final container = ProviderScope.containerOf(context, listen: false);
      unawaited(() async {
        try {
          await container.read(sheetsSyncServiceProvider).syncPending();
        } catch (_) {}
      }());
      await HapticFeedback.mediumImpact();
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 6),
            child: Row(
              children: [
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: widget.project.accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      widget.project.track,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: widget.project.accent,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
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
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.project.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.2,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.project.team,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.borderSubtle),
          // Scrollable criteria list
          Flexible(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              children: [
                for (final c in kMarkingCriteria) ...[
                  _CriterionBlock(
                    criterion: c,
                    value: _marks[c.key] ?? 0,
                    remarkCtrl: _criterionRemarks[c.key]!,
                    enabled: !_submitting,
                    onChanged: (v) {
                      setState(() {
                        _marks[c.key] = v;
                        _error = null;
                      });
                    },
                    onRemarkChanged: () {
                      if (_error != null) setState(() => _error = null);
                    },
                  ),
                  const SizedBox(height: 22),
                ],
                // Overall remark — only when any criterion is high
                if (_anyHigh) ...[
                  Divider(height: 1, color: AppColors.borderSubtle),
                  const SizedBox(height: 14),
                  const Row(
                    children: [
                      Icon(
                        Icons.notes_rounded,
                        size: 14,
                        color: AppColors.royalCobalt,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'OVERALL NOTES',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.royalCobalt,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(width: 6),
                      Text(
                        '(optional)',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _overallRemarkCtrl,
                    enabled: !_submitting,
                    maxLines: 3,
                    maxLength: 300,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(fontSize: 13, height: 1.4),
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    decoration: _remarkDecoration(
                      hint: 'Any extra notes? (optional)',
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
              ],
            ),
          ),
          // Sticky footer: total + submit
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              border: Border(
                top: BorderSide(color: AppColors.borderSubtle),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text(
                      'TOTAL',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$_total / $kTotalMaxMarks',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: _total > 0
                            ? AppColors.royalCobalt
                            : AppColors.textSecondary,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.coralAlert,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submitting ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.royalCobalt,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _submitting ? 'SAVING…' : 'SAVE MARKS',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration _remarkDecoration({required String hint}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      fontSize: 12,
      color: AppColors.textSecondary.withValues(alpha: 0.8),
    ),
    filled: true,
    fillColor: AppColors.surfaceElevated,
    contentPadding:
        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.borderSubtle),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide:
          const BorderSide(color: AppColors.royalCobalt, width: 1.5),
    ),
    counterText: '',
  );
}

/// One criterion: label + chip + slider + conditional remark field.
class _CriterionBlock extends StatelessWidget {
  const _CriterionBlock({
    required this.criterion,
    required this.value,
    required this.remarkCtrl,
    required this.enabled,
    required this.onChanged,
    required this.onRemarkChanged,
  });

  final MarkingCriterion criterion;
  final int value;
  final TextEditingController remarkCtrl;
  final bool enabled;
  final ValueChanged<int> onChanged;
  final VoidCallback onRemarkChanged;

  bool get _isHigh => value >= _kHighMarkThreshold;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                criterion.label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: (_isHigh
                        ? AppColors.emeraldPop
                        : AppColors.royalCobalt)
                    .withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$value / ${criterion.max}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _isHigh
                      ? AppColors.emeraldPop
                      : AppColors.royalCobalt,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: _isHigh
                ? AppColors.emeraldPop
                : AppColors.royalCobalt,
            inactiveTrackColor: AppColors.surfaceElevated,
            thumbColor:
                _isHigh ? AppColors.emeraldPop : AppColors.royalCobalt,
            overlayColor: (_isHigh
                    ? AppColors.emeraldPop
                    : AppColors.royalCobalt)
                .withValues(alpha: 0.15),
            trackHeight: 6,
            thumbShape: const RoundSliderThumbShape(
              enabledThumbRadius: 10,
              elevation: 2,
            ),
            overlayShape: const RoundSliderOverlayShape(
              overlayRadius: 22,
            ),
            tickMarkShape: const RoundSliderTickMarkShape(
              tickMarkRadius: 1.5,
            ),
            activeTickMarkColor: Colors.white.withValues(alpha: 0.6),
            inactiveTickMarkColor:
                AppColors.textSecondary.withValues(alpha: 0.3),
          ),
          child: Slider(
            value: value.toDouble(),
            min: 0,
            max: criterion.max.toDouble(),
            divisions: criterion.max,
            label: '$value',
            onChanged: enabled ? (nv) => onChanged(nv.round()) : null,
          ),
        ),
        if (_isHigh) ...[
          const SizedBox(height: 8),
          TextField(
            controller: remarkCtrl,
            enabled: enabled,
            maxLines: 3,
            minLines: 2,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontSize: 13, height: 1.45),
            onChanged: (_) => onRemarkChanged(),
            decoration: InputDecoration(
              hintText: 'Why $value/${criterion.max}? (required)',
              hintStyle: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary.withValues(alpha: 0.8),
              ),
              filled: true,
              fillColor: AppColors.surfaceElevated,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColors.borderSubtle),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.royalCobalt,
                  width: 1.5,
                ),
              ),
              counterText: '',
            ),
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}
