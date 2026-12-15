import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [FeedbackEntries, ProjectRatings, ShowcaseProjects, ProjectMarks])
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
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Safe migration: protects against PARTIAL MIGRATIONS where a
      // column exists but the version wasn't bumped (or vice versa).
      //
      // Reason: drift migrations are NOT transactional by default. If
      // ALTER TABLE succeeds for one column but the process crashes
      // before `user_version` is bumped, the next launch sees the old
      // version but the new column — and `addColumn` throws
      // "duplicate column name".
      //
      // Wrapping each `addColumn` in try/catch makes migration safe
      // regardless of what state the DB is in.
      if (from < 2) {
        await m.createTable(showcaseProjects);
      }
      if (from < 3) {
        await m.createTable(projectMarks);
      }
      if (from < 4) {
        try {
          await m.addColumn(projectMarks, projectMarks.category);
        } catch (_) {}
      }
      if (from < 5) {
        try {
          await m.addColumn(projectMarks, projectMarks.remarkC1);
        } catch (_) {}
        try {
          await m.addColumn(projectMarks, projectMarks.remarkC2);
        } catch (_) {}
        try {
          await m.addColumn(projectMarks, projectMarks.remarkC3);
        } catch (_) {}
        try {
          await m.addColumn(projectMarks, projectMarks.remarkC4);
        } catch (_) {}
        try {
          await m.addColumn(projectMarks, projectMarks.remarkC5);
        } catch (_) {}
        try {
          await m.addColumn(projectMarks, projectMarks.overallRemark);
        } catch (_) {}
      }
      if (from < 6) {
        // project_marks: int columns → real (fractional marks).
        // SQLite doesn't support ALTER COLUMN type directly — recreate.
        // Data restored automatically via pullTeacherMarks on next login.
        try { await m.deleteTable('project_marks'); } catch (_) {}
        try { await m.createTable(projectMarks); } catch (_) {}
      }
      if (from < 7) {
        // teacherType column on project_marks
        try {
          await m.addColumn(projectMarks, projectMarks.teacherType);
        } catch (_) {}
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

  // ───────────────────────────────────────────────────────────
  // Project Marks (100-mark criteria-based evaluation)
  // ───────────────────────────────────────────────────────────

  Future<int> insertMark({
    required String eventId,
    required String teacherName,
    required String projectId,
    required String teacherType,
    required String projectTitle,
    required String category,
    required double c1,
    required double c2,
    required double c3,
    required double c4,
    required double c5,
    required double total,
    required String remarkC1,
    required String remarkC2,
    required String remarkC3,
    required String remarkC4,
    required String remarkC5,
    required String overallRemark,
    DateTime? createdAt,
  }) {
    return into(projectMarks).insert(
      ProjectMarksCompanion.insert(
        eventId: eventId,
        teacherName: teacherName,
        projectId: projectId,
      teacherType: Value(teacherType),
        projectTitle: projectTitle,
        category: Value(category),
        c1: Value(c1),
        c2: Value(c2),
        c3: Value(c3),
        c4: Value(c4),
        c5: Value(c5),
        total: Value(total),
        remarkC1: Value(remarkC1),
        remarkC2: Value(remarkC2),
        remarkC3: Value(remarkC3),
        remarkC4: Value(remarkC4),
        remarkC5: Value(remarkC5),
        overallRemark: Value(overallRemark),
        createdAt: createdAt ?? DateTime.now().toUtc(),
      ),
    );
  }

  Future<bool> insertMarkIfAbsent({
    required String eventId,
    required String teacherName,
    required String projectId,
    required String teacherType,
    required String projectTitle,
    required String category,
    required double c1,
    required double c2,
    required double c3,
    required double c4,
    required double c5,
    required double total,
    required String remarkC1,
    required String remarkC2,
    required String remarkC3,
    required String remarkC4,
    required String remarkC5,
    required String overallRemark,
    DateTime? createdAt,
  }) async {
    final existing = await (select(projectMarks)
          ..where((t) =>
              t.teacherName.equals(teacherName) & t.projectId.equals(projectId))
          ..limit(1))
        .getSingleOrNull();
    if (existing != null) return false;
    await insertMark(
      eventId: eventId,
      teacherName: teacherName,
      projectId: projectId,
      teacherType: teacherType,
      projectTitle: projectTitle,
      category: category,
      c1: c1,
      c2: c2,
      c3: c3,
      c4: c4,
      c5: c5,
      total: total,
      remarkC1: remarkC1,
      remarkC2: remarkC2,
      remarkC3: remarkC3,
      remarkC4: remarkC4,
      remarkC5: remarkC5,
      overallRemark: overallRemark,
      createdAt: createdAt,
    );
    return true;
  }

  /// Insert if (teacherName, projectId) doesn't exist yet, otherwise
  /// update the existing row. Marks `synced=false` so the change re-syncs.
  Future<bool> upsertMark({
    required String eventId,
    required String teacherName,
    required String teacherType,
    required String projectId,
    required String projectTitle,
    required String category,
    required double c1,
    required double c2,
    required double c3,
    required double c4,
    required double c5,
    required double total,
    required String remarkC1,
    required String remarkC2,
    required String remarkC3,
    required String remarkC4,
    required String remarkC5,
    required String overallRemark,
    DateTime? createdAt,
  }) async {
    final existing = await (select(projectMarks)
          ..where((t) =>
              t.teacherName.equals(teacherName) & t.projectId.equals(projectId))
          ..limit(1))
        .getSingleOrNull();

    if (existing != null) {
      // Update — keep original eventId, re-sync
      await (update(projectMarks)..where((t) => t.id.equals(existing.id))).write(
        ProjectMarksCompanion(
          teacherType: Value(teacherType),
          category: Value(category),
          c1: Value(c1),
          c2: Value(c2),
          c3: Value(c3),
          c4: Value(c4),
          c5: Value(c5),
          total: Value(total),
          remarkC1: Value(remarkC1),
          remarkC2: Value(remarkC2),
          remarkC3: Value(remarkC3),
          remarkC4: Value(remarkC4),
          remarkC5: Value(remarkC5),
          overallRemark: Value(overallRemark),
          createdAt: Value(createdAt ?? DateTime.now().toUtc()),
          synced: const Value(false),
        ),
      );
      return true;
    }

    await into(projectMarks).insert(
      ProjectMarksCompanion.insert(
        eventId: eventId,
        teacherName: teacherName,
        teacherType: Value(teacherType),
        projectId: projectId,
        projectTitle: projectTitle,
        category: Value(category),
        c1: Value(c1),
        c2: Value(c2),
        c3: Value(c3),
        c4: Value(c4),
        c5: Value(c5),
        total: Value(total),
        remarkC1: Value(remarkC1),
        remarkC2: Value(remarkC2),
        remarkC3: Value(remarkC3),
        remarkC4: Value(remarkC4),
        remarkC5: Value(remarkC5),
        overallRemark: Value(overallRemark),
        createdAt: createdAt ?? DateTime.now().toUtc(),
      ),
    );
    return true;
  }

  Future<List<ProjectMark>> getUnsyncedMarks() {
    return (select(projectMarks)..where((t) => t.synced.equals(false))).get();
  }

  Future<void> markMarksSynced(Iterable<String> eventIds) async {
    final ids = eventIds.toList();
    if (ids.isEmpty) return;
    await (update(projectMarks)..where((t) => t.eventId.isIn(ids)))
        .write(const ProjectMarksCompanion(synced: Value(true)));
  }

  Future<Set<String>> getMarkedProjectIds(String teacherName) async {
    final rows = await (select(projectMarks)
          ..where((t) => t.teacherName.equals(teacherName)))
        .get();
    return rows.map((r) => r.projectId).toSet();
  }

  Future<Map<String, ({
    double total,
    double c1, double c2, double c3, double c4, double c5,
    String teacherType,
    String category,
    String remarkC1,
    String remarkC2,
    String remarkC3,
    String remarkC4,
    String remarkC5,
    String overallRemark,
  })>> getMyMarks(String teacherName) async {
    final rows = await (select(projectMarks)
          ..where((t) => t.teacherName.equals(teacherName)))
        .get();
    return {
      for (final r in rows)
        r.projectId: (
          total: r.total,
          c1: r.c1, c2: r.c2, c3: r.c3, c4: r.c4, c5: r.c5,
          teacherType: r.teacherType,
          category: r.category,
          remarkC1: r.remarkC1,
          remarkC2: r.remarkC2,
          remarkC3: r.remarkC3,
          remarkC4: r.remarkC4,
          remarkC5: r.remarkC5,
          overallRemark: r.overallRemark,
        ),
    };
  }

  Future<List<ProjectMark>> getAllMarksByTeacher(String teacherName) async {
    return (select(projectMarks)
          ..where((t) => t.teacherName.equals(teacherName))
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.createdAt,
                  mode: OrderingMode.desc,
                ),
          ]))
        .get();
  }

  Future<Map<String, ({double avg, int count})>> getMarksSummary({
    String? teacherType,
  }) async {
    final query = select(projectMarks);
    if (teacherType != null && teacherType.isNotEmpty) {
      // Cascade operator: `..where` mutates in place, returns the query
      query.where((t) => t.teacherType.equals(teacherType));
    }
    final rows = await query.get();
    final grouped = <String, List<double>>{};
    for (final r in rows) {
      (grouped[r.projectId] ??= <double>[]).add(r.total);
    }
    return grouped.map((k, v) {
      final sum = v.fold<double>(0.0, (a, b) => a + b);
      return MapEntry(k, (avg: sum / v.length, count: v.length));
    });
  }

  Future<int> deleteMyMarks(String teacherName) async {
    return await (delete(projectMarks)
          ..where((t) => t.teacherName.equals(teacherName)))
        .go();
  }

  /// Delete only marks that are already synced to the sheet.
  /// Safe for logout — the sheet holds the source of truth.
  /// Unsynced marks are preserved for retry on next login.
  Future<int> deleteMySyncedMarks(String teacherName) async {
    return await (delete(projectMarks)
          ..where((t) =>
              t.teacherName.equals(teacherName) & t.synced.equals(true)))
        .go();
  }

  /// Insert marks from the server (already synced) into local DB.
  /// Skips if eventId already exists, otherwise inserts with synced=true.
  Future<int> upsertSyncedMarks(List<ProjectMarksCompanion> items) async {
    var count = 0;
    await transaction(() async {
      for (final item in items) {
        final eventId = item.eventId.value;
        final existing = await (select(projectMarks)
              ..where((t) => t.eventId.equals(eventId))
              ..limit(1))
            .getSingleOrNull();
        if (existing == null) {
          await into(projectMarks)
              .insert(item.copyWith(synced: const Value(true)));
          count++;
        }
      }
    });
    return count;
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