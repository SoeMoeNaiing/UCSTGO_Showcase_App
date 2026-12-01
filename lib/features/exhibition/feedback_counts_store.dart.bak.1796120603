import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/showcase_providers.dart';

const String _kFeedbackCountsKey = 'exhibition_feedback_counts_v1';

/// Persisted counts of every reaction tapped on the kiosk.
/// Survives app restart — the chart is a real running total, not a session count.
class FeedbackCountsNotifier extends StateNotifier<Map<String, int>> {
  FeedbackCountsNotifier(this._prefs) : super(_read(_prefs));

  final SharedPreferences _prefs;

  static Map<String, int> _read(SharedPreferences prefs) {
    final raw = prefs.getString(_kFeedbackCountsKey);
    if (raw == null) return <String, int>{};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (k, v) => MapEntry(k, (v as num).toInt()),
      );
    } catch (_) {
      return <String, int>{};
    }
  }

  Future<void> increment(String id) async {
    final updated = Map<String, int>.from(state);
    updated[id] = (updated[id] ?? 0) + 1;
    state = updated;
    await _prefs.setString(_kFeedbackCountsKey, jsonEncode(updated));
  }

  /// Use this if you ever want to reset the running total (e.g. start of a
  /// new showcase day). Call from a settings button or on app launch.
  Future<void> reset() async {
    state = <String, int>{};
    await _prefs.remove(_kFeedbackCountsKey);
  }
}

final feedbackCountsProvider =
    StateNotifierProvider<FeedbackCountsNotifier, Map<String, int>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return FeedbackCountsNotifier(prefs);
});
