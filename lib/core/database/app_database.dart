import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [FeedbackEntries, ProjectRatings, ShowcaseProjects])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Persistent local SQLite database for app/kiosk runtime.
  factory AppDatabase.open({String name = 'ucstgo_showcase_db'}) {
    return AppDatabase(driftDatabase(name: name));
  }

  /// Ephemeral in-memory database for unit tests.
  factory AppDatabase.memory() {
    return AppDatabase(NativeDatabase.memory());
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(showcaseProjects);
      }
    },
  );

  // ---------------------------------------------------------------------------
  // Visitor Feedback
  // ---------------------------------------------------------------------------

  Future<int> insertFeedback({
    required String eventId,
    required String deviceId,
    required String sentiment,
    String note = '',
    DateTime? createdAt,
  }) {
    return into(feedbackEntries).insert(
      FeedbackEntriesCompanion.insert(
        eventId: eventId,
        deviceId: deviceId,
        sentiment: sentiment,
        note: Value(note),
        createdAt: createdAt ?? DateTime.now().toUtc(),
      ),
    );
  }

  Future<List<FeedbackEntry>> getUnsyncedFeedback() {
    return (select(
      feedbackEntries,
    )..where((t) => t.synced.equals(false))).get();
  }

  Future<void> markFeedbackSynced(Iterable<String> eventIds) async {
    final ids = eventIds.toList();
    if (ids.isEmpty) {
      return;
    }
    await (update(feedbackEntries)..where((t) => t.eventId.isIn(ids))).write(
      const FeedbackEntriesCompanion(synced: Value(true)),
    );
  }

  // ---------------------------------------------------------------------------
  // Project Ratings
  // ---------------------------------------------------------------------------

  Future<int> insertRating({
    required String eventId,
    required String deviceId,
    required String projectId,
    required String projectTitle,
    required int score,
    DateTime? createdAt,
  }) {
    return into(projectRatings).insert(
      ProjectRatingsCompanion.insert(
        eventId: eventId,
        deviceId: deviceId,
        projectId: projectId,
        projectTitle: projectTitle,
        score: score,
        createdAt: createdAt ?? DateTime.now().toUtc(),
      ),
    );
  }

  Future<List<ProjectRating>> getUnsyncedRatings() {
    return (select(projectRatings)..where((t) => t.synced.equals(false))).get();
  }

  Future<void> markRatingsSynced(Iterable<String> eventIds) async {
    final ids = eventIds.toList();
    if (ids.isEmpty) {
      return;
    }
    await (update(projectRatings)..where((t) => t.eventId.isIn(ids))).write(
      const ProjectRatingsCompanion(synced: Value(true)),
    );
  }
    /// Project IDs already rated by [deviceId]. Survives restart.
  Future<Set<String>> getRatedProjectIds(String deviceId) async {
    final rows = await (select(projectRatings)
          ..where((t) => t.deviceId.equals(deviceId)))
        .get();
    return rows.map((r) => r.projectId).toSet();
  }

  Future<bool> insertRatingIfAbsent({
    required String eventId,
    required String deviceId,
    required String projectId,
    required String projectTitle,
    required int score,
    DateTime? createdAt,
  }) async {
    final existing = await (select(projectRatings)
          ..where((t) =>
              t.deviceId.equals(deviceId) & t.projectId.equals(projectId))
          ..limit(1))
        .getSingleOrNull();
    if (existing != null) return false;
    await into(projectRatings).insert(
      ProjectRatingsCompanion.insert(
        eventId: eventId,
        deviceId: deviceId,
        projectId: projectId,
        projectTitle: projectTitle,
        score: score,
        createdAt: createdAt ?? DateTime.now().toUtc(),
      ),
    );
    return true;
  }

  /// Map of projectId -> score for [deviceId] only.
  Future<Map<String, int>> getMyRatings(String deviceId) async {
    final rows = await (select(projectRatings)
          ..where((t) => t.deviceId.equals(deviceId)))
        .get();
    return {for (final r in rows) r.projectId: r.score};
  }

  /// Delete all ratings from [deviceId]. Testing/reset only.
  Future<int> deleteMyRatings(String deviceId) async {
    return await (delete(projectRatings)
          ..where((t) => t.deviceId.equals(deviceId)))
        .go();
  }

  Future<Map<String, ({double avg, int count})>> getRatingsSummary() async {
    final rows = await select(projectRatings).get();
    final grouped = <String, List<int>>{};
    for (final r in rows) {
      (grouped[r.projectId] ??= <int>[]).add(r.score);
    }
    return grouped.map((k, v) {
      final sum = v.fold<int>(0, (a, b) => a + b);
      return MapEntry(k, (avg: sum / v.length, count: v.length));
    });
  }

  // ---------------------------------------------------------------------------
  // Controlled Project Catalog (Synced from Google Sheets / Web Uploader)
  // ---------------------------------------------------------------------------

 Future<void> upsertProjects(
    List<ShowcaseProjectsCompanion> items, {
    bool pruneMissing = false,
  }) async {
    await transaction(() async {
      final existingRows = await select(showcaseProjects).get();
      final existingById = <String, ShowcaseProjectRow>{
        for (final row in existingRows) row.projectId: row,
      };
      final incomingIds = <String>{};
      for (final item in items) {
        if (item.projectId.present) {
          incomingIds.add(item.projectId.value);
        }
        final existing =
            item.projectId.present ? existingById[item.projectId.value] : null;
        if (existing == null) {
          await into(showcaseProjects).insert(item);
        } else {
          final merged = item.copyWith(
            id: Value(existing.id),
            title: item.title.present ? item.title : Value(existing.title),
            track: item.track.present ? item.track : Value(existing.track),
            summary:
                item.summary.present ? item.summary : Value(existing.summary),
            team: item.team.present ? item.team : Value(existing.team),
            booth: item.booth.present ? item.booth : Value(existing.booth),
            imageUrl: item.imageUrl.present
                ? item.imageUrl
                : Value(existing.imageUrl),
            techStackJson: item.techStackJson.present
                ? item.techStackJson
                : Value(existing.techStackJson),
            accentHex: item.accentHex.present
                ? item.accentHex
                : Value(existing.accentHex),
            sortOrder: item.sortOrder.present
                ? item.sortOrder
                : Value(existing.sortOrder),
            approved: item.approved.present
                ? item.approved
                : Value(existing.approved),
            updatedAt: item.updatedAt.present
                ? item.updatedAt
                : Value(existing.updatedAt),
          );
          await into(showcaseProjects).insertOnConflictUpdate(merged);
        }
      }

      if (pruneMissing) {
        if (incomingIds.isEmpty) {
          await delete(showcaseProjects).go();
        } else {
          await (delete(
            showcaseProjects,
          )..where((t) => t.projectId.isNotIn(incomingIds))).go();
        }
      }
    });
  }

  Future<List<ShowcaseProjectRow>> getApprovedProjects() {
    return (select(showcaseProjects)
          ..where((t) => t.approved.equals(true))
          ..orderBy([
            (t) => OrderingTerm(expression: t.sortOrder),
            (t) => OrderingTerm(expression: t.title),
          ]))
        .get();
  }

  Stream<List<ShowcaseProjectRow>> watchApprovedProjects() {
    return (select(showcaseProjects)
          ..where((t) => t.approved.equals(true))
          ..orderBy([
            (t) => OrderingTerm(expression: t.sortOrder),
            (t) => OrderingTerm(expression: t.title),
          ]))
        .watch();
  }

  Future<List<String>> getActiveTracks() async {
    final rows = await getApprovedProjects();
    final seen = <String>{};
    for (final row in rows) {
      final track = row.track.trim();
      if (track.isNotEmpty) {
        seen.add(track);
      }
    }
    return seen.toList();
  }
}