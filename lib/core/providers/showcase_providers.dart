import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import '../services/cooldown_service.dart';
import '../services/device_id_service.dart';
import '../services/teacher_identity_service.dart';
import '../services/sheets_sync_service.dart';
import '../theme/app_colors.dart';

class ShowcaseProject {
  const ShowcaseProject({
    required this.id,
    required this.title,
    required this.track,
    required this.summary,
    required this.team,
    required this.techStack,
    required this.accent,
    this.booth = '',
    this.imageUrl,
  });

  final String id;
  final String title;
  final String track;
  final String summary;
  final String team;
  final List<String> techStack;
  final Color accent;
  final String booth;
  final String? imageUrl;

  

  factory ShowcaseProject.fromRow(ShowcaseProjectRow row) {
    final parsedStack = _decodeTechStack(row.techStackJson);
    return ShowcaseProject(
      id: row.projectId,
      title: row.title,
      track: row.track,
      summary: row.summary,
      team: row.team,
      booth: row.booth,
      imageUrl: row.imageUrl,
      techStack: parsedStack,
      accent: _parseHexColor(row.accentHex),
    );
  }

  static List<String> _decodeTechStack(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is List) {
        return decoded
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  static Color _parseHexColor(String hex) {
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length == 6 || cleaned.length == 8) {
      final fullHex = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
      final value = int.tryParse(fullHex, radix: 16);
      if (value != null) {
        return Color(value);
      }
    }
    return AppColors.electricCyan;
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final deviceIdServiceProvider = Provider<DeviceIdService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return DeviceIdService(prefs);
});

final cooldownServiceProvider = Provider<CooldownService>((ref) {
  return CooldownService(cooldownDuration: const Duration(seconds: 15));
});

final sheetsSyncServiceProvider = Provider<SheetsSyncService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SheetsSyncService(database: db);
});

/// Stable shuffle seed — computed once per app launch.
final projectShuffleSeedProvider = Provider<int>((ref) {
  return DateTime.now().microsecondsSinceEpoch;
});

/// Reactive stream of approved showcase projects stored in local SQLite.
final approvedProjectsStreamProvider = StreamProvider<List<ShowcaseProject>>((
  ref,
) {
  final db = ref.watch(appDatabaseProvider);
  return db.watchApprovedProjects().map(
    (rows) => rows.map(ShowcaseProject.fromRow).toList(),
  );
});
/// Tracks project IDs already rated during the current walk-up kiosk session.
/// Resets automatically when returning to the Home screen (`/`).
final sessionShuffleSeedProvider = NotifierProvider<SessionShuffleSeedNotifier, int>(
  SessionShuffleSeedNotifier.new,
);

class SessionShuffleSeedNotifier extends Notifier<int> {
  @override
  int build() => DateTime.now().microsecondsSinceEpoch;

  void rotateSeed() {
    state = (state ^ DateTime.now().microsecondsSinceEpoch) + 1;
  }
}

class SessionRatedProjectsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const <String>{};

  void markRated(String projectId) {
    final trimmed = projectId.trim();
    if (trimmed.isEmpty || state.contains(trimmed)) return;
    state = <String>{...state, trimmed};
  }

  void resetSession() {
    ref.read(sessionShuffleSeedProvider.notifier).rotateSeed();
    if (state.isEmpty) return;
    state = const <String>{};
  }
}

final sessionRatedProjectsProvider =
    NotifierProvider<SessionRatedProjectsNotifier, Set<String>>(
      SessionRatedProjectsNotifier.new,
    );
/// Synchronous snapshot list for screens expecting `List<ShowcaseProject>`.
final showcaseProjectsProvider = Provider<List<ShowcaseProject>>((ref) {
  final asyncProjects = ref.watch(approvedProjectsStreamProvider);
  return asyncProjects.maybeWhen(
    data: (items) => items,
    orElse: () => const [],
  );
});

/// Dynamic tracks derived from approved SQLite projects.
final activeTracksProvider = FutureProvider<List<String>>((ref) async {
  ref.watch(approvedProjectsStreamProvider);
  final db = ref.watch(appDatabaseProvider);
  return db.getActiveTracks();
});

/// Device-scoped rated-project set. Reads from SQLite.
/// Source of truth for "one rating per project per device".


// ───────────────────────────────────────────────────────────
// Remote rankings — aggregate across all teachers via the sheet
// ───────────────────────────────────────────────────────────

const _kRankingsCacheKey = 'remote_rankings_v1';

class RankingsCache {
  RankingsCache(this._prefs);
  final SharedPreferences _prefs;

  Map<String, ({double avg, int count})> read() {
    final raw = _prefs.getString(_kRankingsCacheKey);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (
            avg: (v['avg'] as num).toDouble(),
            count: (v['count'] as num).toInt(),
          )));
    } catch (_) {
      return const {};
    }
  }

  Future<void> write(Map<String, ({double avg, int count})> data) async {
    final m = data.map(
      (k, v) => MapEntry(k, {'avg': v.avg, 'count': v.count}),
    );
    await _prefs.setString(_kRankingsCacheKey, jsonEncode(m));
  }
}

final rankingsCacheProvider = Provider<RankingsCache>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return RankingsCache(prefs);
});

/// Pulls aggregate rankings from the sheet; falls back to cache on failure.
/// Trigger a refresh by `ref.invalidate(remoteRankingsProvider)`.
final remoteRankingsProvider = FutureProvider.autoDispose<
    Map<String, ({double avg, int count})>>((ref) async {
  final cache = ref.watch(rankingsCacheProvider);
  final sync = ref.watch(sheetsSyncServiceProvider);
  final fresh = await sync.pullRankings();
  if (fresh != null && fresh.isNotEmpty) {
    await cache.write(fresh);
    return fresh;
  }
  return cache.read();
});

final catalogSyncProvider = FutureProvider.autoDispose<CatalogSyncResult>((

  ref,
) async {
  final syncService = ref.watch(sheetsSyncServiceProvider);
  return syncService.pullCatalog();
});


/// Backport of Riverpod's `AsyncValue.valueOrNull` for versions
/// that don't provide it yet. Returns the wrapped value when the
/// state is `AsyncData`, otherwise `null`.
extension AsyncValueOrNull<T> on AsyncValue<T> {
  T? get valueOrNull => asData?.value;
}
// ───────────────────────────────────────────────────────────
// Rankings StateNotifier — cache-first, auto-refreshing
// ───────────────────────────────────────────────────────────

/// Holds current rankings in memory, initialized from cache (sync).
/// Constructor kicks off a background refresh.
/// Call `refresh()` after a rating or on a timer.
class RankingsNotifier
    extends StateNotifier<Map<String, ({double avg, int count})>> {
  RankingsNotifier(this._cache, this._sync) : super(_cache.read()) {
    // Fire-and-forget initial pull (don't block constructor).
    // ignore: discarded_futures
    refresh();
  }

  final RankingsCache _cache;
  final SheetsSyncService _sync;

  /// Guard against concurrent refreshes. If one is already in flight,
  /// return the same Future so callers await the same outcome instead
  /// of stacking duplicate network calls.
  Future<void>? _inflight;

  Future<void> refresh() {
    if (_inflight != null) return _inflight!;
    _inflight = _doRefresh().whenComplete(() => _inflight = null);
    return _inflight!;
  }

  Future<void> _doRefresh() async {
    try {
      final fresh = await _sync.pullRankings();
      if (fresh != null && fresh.isNotEmpty) {
        await _cache.write(fresh);
        if (mounted) state = fresh;
      }
    } catch (_) {
      // Silent — keep stale cache
    }
  }
}

final rankingsProvider = StateNotifierProvider<
    RankingsNotifier, Map<String, ({double avg, int count})>>((ref) {
  return RankingsNotifier(
    ref.watch(rankingsCacheProvider),
    ref.watch(sheetsSyncServiceProvider),
  );
});

// ───────────────────────────────────────────────────────────
// Ranking math — Bayesian weighted score
// ───────────────────────────────────────────────────────────

/// Returns the weighted Bayesian score for a given average + count.
///
/// [m] is the "confidence threshold": with fewer than [m] votes, the
/// score is pulled toward [globalAvg]. With many more than [m], the
/// project's own average dominates.
///
/// Common choices:
///   m = 3  → lenient (trusts small samples a bit)
///   m = 5  → balanced (recommended for classroom / small-jury)
///   m = 10 → strict (needs a lot of votes to rank high)
double bayesianScore({
  required double avg,
  required int count,
  required double globalAvg,
  int m = 5,
}) {
  if (count <= 0) return 0;
  final v = count.toDouble();
  final mm = m.toDouble();
  return (v / (v + mm)) * avg + (mm / (v + mm)) * globalAvg;
}

/// Compute the global average across all entries in a summary map.
/// Falls back to 3.5 (middle of 1–5 scale) if there are no votes yet.
double computeGlobalAvg(Map<String, ({double avg, int count})> summary) {
  var totalCount = 0;
  var totalScore = 0.0;
  for (final s in summary.values) {
    totalCount += s.count;
    totalScore += s.avg * s.count;
  }
  return totalCount > 0 ? totalScore / totalCount : 3.5;
}

// ───────────────────────────────────────────────────────────
// Teacher identity + marks
// ───────────────────────────────────────────────────────────

final teacherIdentityServiceProvider =
    Provider<TeacherIdentityService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return TeacherIdentityService(prefs);
});

/// Current teacher name (from SharedPreferences). Null = not entered yet.
final teacherNameProvider =
    StateNotifierProvider<TeacherNameNotifier, String?>((ref) {
  return TeacherNameNotifier(ref.watch(teacherIdentityServiceProvider));
});

class TeacherNameNotifier extends StateNotifier<String?> {
  TeacherNameNotifier(this._service) : super(_service.currentName);
  final TeacherIdentityService _service;

  /// Called after successful login. Stores both name and teacherId.
  Future<void> setIdentity({
    required String name,
    required String teacherId,
    String type = '',
  }) async {
    final n = name.trim();
    final t = teacherId.trim();
    if (n.isEmpty || t.isEmpty) return;
    await _service.setIdentity(name: n, teacherId: t, type: type);
    state = n;
  }

  /// Legacy setter — kept for backward compat.
  Future<void> set(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await _service.setIdentity(name: trimmed, teacherId: 'legacy');
    state = trimmed;
  }

  Future<void> clear() async {
    await _service.clear();
    state = null;
  }
}

// ───────────────────────────────────────────────────────────
// Marking state — teacher-scoped (not device-scoped)
// ───────────────────────────────────────────────────────────

final teacherMarkingStateProvider = FutureProvider<({
  Set<String> markedIds,
  Map<String, ({
    double total,
    double c1, double c2, double c3, double c4, double c5,
    String teacherType,
    String category,
    String remarkC1, String remarkC2, String remarkC3,
    String remarkC4, String remarkC5,
    String overallRemark,
  })> myMarks,
})>((ref) async {
  final name = ref.watch(teacherNameProvider);
  if (name == null) {
    return (
      markedIds: <String>{},
      myMarks: <String, ({
        double total,
        double c1, double c2, double c3, double c4, double c5,
        String teacherType,
        String category,
        String remarkC1, String remarkC2, String remarkC3,
        String remarkC4, String remarkC5,
        String overallRemark,
      })>{},
    );
  }
  final db = ref.watch(appDatabaseProvider);
  final markedIds = await db.getMarkedProjectIds(name);
  final myMarks = await db.getMyMarks(name);
  return (markedIds: markedIds, myMarks: myMarks);
});

/// Aggregate marks summary from THIS device only (SQLite).
/// Use remoteMarksSummaryProvider for cross-teacher aggregate.
final allMarksSummaryProvider =
    FutureProvider<Map<String, ({double avg, int count})>>(
        (ref) async {
  final db = ref.watch(appDatabaseProvider);
  return db.getMarksSummary();
});

// ───────────────────────────────────────────────────────────
// Remote marks summary — aggregate across all teachers
// ───────────────────────────────────────────────────────────

const _kMarksCacheKey = 'remote_marks_summary_v1';

class MarksRankingsCache {
  MarksRankingsCache(this._prefs, this._type);
  final SharedPreferences _prefs;
  final String _type;

  // Cache namespace per teacher type — prevents stale data when switching
  // between Teacher and External Judge accounts on the same device.
  String get _key =>
      'remote_marks_summary_v2_${_type.isEmpty ? 'default' : _type}';

  Map<String, ({double avg, int count})> read() {
    final raw = _prefs.getString(_key);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (
            avg: (v['avg'] as num).toDouble(),
            count: (v['count'] as num).toInt(),
          )));
    } catch (_) {
      return const {};
    }
  }

  Future<void> write(Map<String, ({double avg, int count})> data) async {
    final m = data.map(
      (k, v) => MapEntry(k, {'avg': v.avg, 'count': v.count}),
    );
    await _prefs.setString(_key, jsonEncode(m));
  }
}

final marksRankingsCacheProvider = Provider<MarksRankingsCache>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final type = ref.watch(teacherTypeProvider) ?? '';
  return MarksRankingsCache(prefs, type);
});

/// Pulls aggregate marks rankings from the sheet (type-scoped), falls back
/// to per-type cache. Rebuilds when teacher type changes.
final remoteMarksSummaryProvider = FutureProvider<
    Map<String, ({double avg, int count})>>((ref) async {
  final cache = ref.watch(marksRankingsCacheProvider);
  final sync = ref.watch(sheetsSyncServiceProvider);
  final type = ref.watch(teacherTypeProvider) ?? '';
  // ignore: avoid_print
  print('DEBUG pullMarksRankings: type="${type}"');
  final fresh = await sync.pullMarksRankings(
    type: type.isEmpty ? null : type,
  );
  // ignore: avoid_print
  print('DEBUG pullMarksRankings result: ${fresh?.length ?? 0} entries, '
      'sample=${fresh?.entries.take(3).map((e) => "${e.key}=${e.value.avg.toStringAsFixed(1)}").toList()}');
  if (fresh != null) {
    await cache.write(fresh);
    return fresh;
  }
  return cache.read();
});

// ───────────────────────────────────────────────────────────
// Teacher completion — for "Download all" button
// ───────────────────────────────────────────────────────────

typedef TeacherCompletion = ({String name, int count, bool complete});

final allMarksCompletionProvider = FutureProvider.autoDispose<({
  bool ok,
  bool allComplete,
  List<TeacherCompletion> teachers,
  int totalProjects,
  String type,
})>((ref) async {
  // Completion is scoped by the current teacher's type.
  // External judges only count other External Judges; rankings stay global.
  final currentType = ref.watch(teacherTypeProvider) ?? '';
  final service = ref.watch(sheetsSyncServiceProvider);
  final res = await service.pullTeacherCompletion(
    type: currentType.isEmpty ? null : currentType,
  );
  if (res == null) {
    return (
      ok: false,
      allComplete: false,
      teachers: <TeacherCompletion>[],
      totalProjects: 0,
      type: currentType,
    );
  }
  final total = res.totalProjects;
  final teachers = res.teachers
      .map(
        (t) => (
          name: t.name,
          count: t.count,
          complete: total > 0 && t.count >= total,
        ),
      )
      .toList();
  final allComplete =
      teachers.isNotEmpty && teachers.every((t) => t.complete);
  return (
    ok: true,
    allComplete: allComplete,
    teachers: teachers,
    totalProjects: total,
    type: currentType,
  );
});

// ───────────────────────────────────────────────────────────
// Pull teacher's own marks from server (for cross-device sync)
// ───────────────────────────────────────────────────────────

final teacherMarksPullerProvider =
    FutureProvider.family<int, String>((ref, teacherName) async {
  final sync = ref.watch(sheetsSyncServiceProvider);
  final db = ref.watch(appDatabaseProvider);

  final raw = await sync.pullTeacherMarks(teacherName);
  if (raw == null || raw.isEmpty) return 0;

  final companions = <ProjectMarksCompanion>[];
  for (final m in raw) {
    final eventId = (m['eventId'] ?? '').toString().trim();
    final projectId = (m['projectId'] ?? '').toString().trim();
    if (eventId.isEmpty || projectId.isEmpty) continue;

    final createdAtRaw = (m['createdAt'] ?? '').toString().trim();
    final createdAt =
        DateTime.tryParse(createdAtRaw) ?? DateTime.now().toUtc();

    companions.add(ProjectMarksCompanion.insert(
      eventId: eventId,
      teacherName: teacherName,
      teacherType: Value((m['teacherType'] ?? '').toString()),
      projectId: projectId,
      projectTitle: (m['projectTitle'] ?? '').toString().trim(),
      category: Value((m['category'] ?? '').toString().trim()),
      c1: Value((m['c1'] as num?)?.toDouble() ?? 0.0),
      c2: Value((m['c2'] as num?)?.toDouble() ?? 0.0),
      c3: Value((m['c3'] as num?)?.toDouble() ?? 0.0),
      c4: Value((m['c4'] as num?)?.toDouble() ?? 0.0),
      c5: Value((m['c5'] as num?)?.toDouble() ?? 0.0),
      total: Value((m['total'] as num?)?.toDouble() ?? 0.0),
      remarkC1: Value((m['remarkC1'] ?? '').toString()),
      remarkC2: Value((m['remarkC2'] ?? '').toString()),
      remarkC3: Value((m['remarkC3'] ?? '').toString()),
      remarkC4: Value((m['remarkC4'] ?? '').toString()),
      remarkC5: Value((m['remarkC5'] ?? '').toString()),
      overallRemark: Value((m['overallRemark'] ?? '').toString()),
      createdAt: createdAt,
    ));
  }

  if (companions.isEmpty) return 0;
  return db.upsertSyncedMarks(companions);
});

// ───────────────────────────────────────────────────────────
// Teacher type — "teacher", "industry teacher", etc.
// Empty string when the sheet doesn't provide a type.
// ───────────────────────────────────────────────────────────

final teacherTypeProvider =
    StateNotifierProvider<TeacherTypeNotifier, String?>((ref) {
  return TeacherTypeNotifier(ref.watch(teacherIdentityServiceProvider));
});

class TeacherTypeNotifier extends StateNotifier<String?> {
  TeacherTypeNotifier(this._service) : super(_service.currentTeacherType);
  final TeacherIdentityService _service;

  void set(String? type) => state = type;

  Future<void> clear() async {
    await _service.clear();
    state = null;
  }
}
