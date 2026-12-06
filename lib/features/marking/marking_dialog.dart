import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/providers/showcase_providers.dart';
import '../../core/theme/app_colors.dart';
import 'marking_criteria.dart';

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
  bool _submitting = false;
  String? _error;

  int get _total => _marks.values.fold(0, (a, b) => a + b);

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
              '$_total / 100',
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
    if (!await _confirmFinal()) return;
    if (!mounted) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final db = ref.read(appDatabaseProvider);
      final inserted = await db.insertMarkIfAbsent(
        eventId: 'mk-${const Uuid().v4()}',
        teacherName: teacherName,
        projectId: widget.project.id,
        projectTitle: widget.project.title,
        c1: _marks['c1'] ?? 0,
        c2: _marks['c2'] ?? 0,
        c3: _marks['c3'] ?? 0,
        c4: _marks['c4'] ?? 0,
        c5: _marks['c5'] ?? 0,
        c6: _marks['c6'] ?? 0,
        c7: _marks['c7'] ?? 0,
        c8: _marks['c8'] ?? 0,
        total: _total,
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
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 6),
            child: Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 3),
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
          Flexible(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              itemCount: kMarkingCriteria.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (ctx, i) {
                final c = kMarkingCriteria[i];
                final v = _marks[c.key] ?? 0;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            c.label,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                              height: 1.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.royalCobalt
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$v / ${c.max}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.royalCobalt,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.royalCobalt,
                        inactiveTrackColor: AppColors.surfaceElevated,
                        thumbColor: AppColors.royalCobalt,
                        overlayColor:
                            AppColors.royalCobalt.withValues(alpha: 0.15),
                        trackHeight: 4,
                      ),
                      child: Slider(
                        value: v.toDouble(),
                        min: 0,
                        max: c.max.toDouble(),
                        divisions: c.max,
                        label: '$v',
                        onChanged: _submitting
                            ? null
                            : (nv) => setState(
                                  () => _marks[c.key] = nv.round(),
                                ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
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
                      '$_total / 100',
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
