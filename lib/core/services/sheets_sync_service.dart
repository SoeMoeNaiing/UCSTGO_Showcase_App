import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../config/showcase_config.dart';
import '../database/app_database.dart';

class SyncReport {
  const SyncReport({
    required this.syncedFeedback,
    required this.syncedRatings,
    required this.syncedMarks,
    required this.failedCount,
  });

  const SyncReport.empty()
    : syncedFeedback = 0,
      syncedRatings = 0,
      syncedMarks = 0,
      failedCount = 0;

  final int syncedFeedback;
  final int syncedRatings;
  final int syncedMarks;
  final int failedCount;

  int get totalSynced => syncedFeedback + syncedRatings + syncedMarks;
}

class CatalogSyncResult {
  const CatalogSyncResult({
    required this.ok,
    required this.upsertedCount,
    this.error,
  });

  final bool ok;
  final int upsertedCount;
  final String? error;
}

/// Pushes unsynced local Drift records to a Google Apps Script webhook
/// and pulls approved showcase projects into local SQLite storage.
class SheetsSyncService {
  SheetsSyncService({
    required AppDatabase database,
    http.Client? httpClient,
    String? webhookUrl,
  }) : _db = database,
       _http = httpClient ?? http.Client(),
       _webhookUrl = webhookUrl ?? ShowcaseConfig.googleSheetsWebhookUrl;

  final AppDatabase _db;
  final http.Client _http;
  final String _webhookUrl;

  bool get isConfigured => _webhookUrl.trim().startsWith('https://');

  Future<SyncReport> syncPending() async {
    if (!isConfigured) {
      // ignore: avoid_print
      print('=== syncPending: webhook not configured ===');
      return const SyncReport.empty();
    }

    // Fetch all three pending lists up-front
    final pendingFeedback = await _db.getUnsyncedFeedback();
    final pendingRatings = await _db.getUnsyncedRatings();
    final pendingMarks = await _db.getUnsyncedMarks();

    // ignore: avoid_print
    print('=== syncPending: '
        'feedback=${pendingFeedback.length} '
        'ratings=${pendingRatings.length} '
        'marks=${pendingMarks.length} ===');

    // Only short-circuit if ALL three are empty
    if (pendingFeedback.isEmpty &&
        pendingRatings.isEmpty &&
        pendingMarks.isEmpty) {
      return const SyncReport.empty();
    }

    var failedCount = 0;

    // ── Feedback ──
    final okFeedbackIds = <String>[];
    for (final item in pendingFeedback) {
      final sent = await _postPayload({
        'type': 'feedback',
        'id': item.eventId,
        'deviceId': item.deviceId,
        'sentiment': item.sentiment,
        'note': item.note,
        'timestamp': item.createdAt.toIso8601String(),
      });
      if (sent) {
        okFeedbackIds.add(item.eventId);
      } else {
        failedCount++;
      }
    }
    if (okFeedbackIds.isNotEmpty) {
      await _db.markFeedbackSynced(okFeedbackIds);
    }

    // ── Ratings (legacy) ──
    final okRatingIds = <String>[];
    for (final item in pendingRatings) {
      final sent = await _postPayload({
        'type': 'rating',
        'id': item.eventId,
        'deviceId': item.deviceId,
        'projectId': item.projectId,
        'projectTitle': item.projectTitle,
        'score': item.score,
        'timestamp': item.createdAt.toIso8601String(),
      });
      if (sent) {
        okRatingIds.add(item.eventId);
      } else {
        failedCount++;
      }
    }
    if (okRatingIds.isNotEmpty) {
      await _db.markRatingsSynced(okRatingIds);
    }

    // ── Marks (5-criteria, per-criterion remarks) ──
    final okMarkIds = <String>[];
    for (final item in pendingMarks) {
      final sent = await _postPayload({
        'type': 'mark',
        'id': item.eventId,
        'teacherName': item.teacherName,
        'projectId': item.projectId,
        'projectTitle': item.projectTitle,
        'category': item.category,
        'c1': item.c1,
        'c2': item.c2,
        'c3': item.c3,
        'c4': item.c4,
        'c5': item.c5,
        'total': item.total,
        'remarkC1': item.remarkC1,
        'remarkC2': item.remarkC2,
        'remarkC3': item.remarkC3,
        'remarkC4': item.remarkC4,
        'remarkC5': item.remarkC5,
        'overallRemark': item.overallRemark,
        'timestamp': item.createdAt.toIso8601String(),
      });
      if (sent) {
        okMarkIds.add(item.eventId);
      } else {
        failedCount++;
      }
    }
    if (okMarkIds.isNotEmpty) {
      await _db.markMarksSynced(okMarkIds);
    }

    final report = SyncReport(
      syncedFeedback: okFeedbackIds.length,
      syncedRatings: okRatingIds.length,
      syncedMarks: okMarkIds.length,
      failedCount: failedCount,
    );
    // ignore: avoid_print
    print('=== syncPending result: '
        'feedback=${report.syncedFeedback} '
        'ratings=${report.syncedRatings} '
        'marks=${report.syncedMarks} '
        'failed=${report.failedCount} ===');
    return report;
  }

  Future<CatalogSyncResult> pullCatalog({bool pruneMissing = true}) async {
    if (!isConfigured) {
      return const CatalogSyncResult(
        ok: false,
        upsertedCount: 0,
        error: 'Webhook URL is not configured.',
      );
    }

    try {
      final baseUri = Uri.parse(_webhookUrl.trim());
      final catalogUri = baseUri.replace(
        queryParameters: {
          ...baseUri.queryParameters,
          'action': 'projects',
        },
      );

      final response = await _http
          .get(catalogUri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return CatalogSyncResult(
          ok: false,
          upsertedCount: 0,
          error: 'HTTP ${response.statusCode}',
        );
      }

      final decoded = jsonDecode(response.body);
      final rawList = decoded is Map<String, dynamic>
          ? (decoded['projects'] as List<dynamic>? ?? const [])
          : (decoded is List<dynamic> ? decoded : const []);

      final companions = <ShowcaseProjectsCompanion>[];
      for (var i = 0; i < rawList.length; i++) {
        final item = rawList[i];
        if (item is! Map<String, dynamic>) {
          continue;
        }
        final id = (item['id'] ?? item['projectId'] ?? '').toString().trim();
        final title = (item['title'] ?? '').toString().trim();
        final track = (item['track'] ?? item['category'] ?? '')
            .toString()
            .trim();
        if (id.isEmpty || title.isEmpty || track.isEmpty) {
          continue;
        }

        final approvedRaw = item['approved'];
        final approved = approvedRaw is bool
            ? approvedRaw
            : approvedRaw?.toString().toLowerCase() != 'false';
        if (!approved) {
          continue;
        }

        final rawImage = (item['imageUrl'] ?? item['image_url'] ?? '')
            .toString()
            .trim();
        final validImage = rawImage.startsWith('https://') ? rawImage : null;

        final techRaw = item['techStack'];
        final techJson = techRaw is List
            ? jsonEncode(techRaw.map((e) => e.toString()).toList())
            : (techRaw is String && techRaw.trim().startsWith('[')
                  ? techRaw.trim()
                  : '[]');

        companions.add(
          ShowcaseProjectsCompanion.insert(
            projectId: id,
            title: title,
            track: track,
            summary: Value((item['summary'] ?? '').toString().trim()),
            team: Value((item['team'] ?? '').toString().trim()),
            booth: Value((item['booth'] ?? '').toString().trim()),
            imageUrl: Value(validImage),
            techStackJson: Value(techJson),
            accentHex: Value(
              (item['accentHex'] ?? '#00F5D4').toString().trim(),
            ),
            sortOrder: Value(
              item['sortOrder'] is int ? item['sortOrder'] as int : i,
            ),
            approved: const Value(true),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
      }

      await _db.upsertProjects(companions, pruneMissing: pruneMissing && rawList.isNotEmpty);
      return CatalogSyncResult(ok: true, upsertedCount: companions.length);
    } catch (e) {
      return CatalogSyncResult(
        ok: false,
        upsertedCount: 0,
        error: e.toString(),
      );
    }
  }

  /// Pull aggregate per-project rankings from the sheet.
  /// Returns null on network/config failure (caller should fall back
  /// to cached or local data).
  Future<Map<String, ({double avg, int count})>?> pullRankings() async {
    if (!isConfigured) return null;
    try {
      final base = Uri.parse(_webhookUrl.trim());
      final uri = base.replace(queryParameters: {
        ...base.queryParameters,
        'action': 'rankings',
      });
      final response = await _http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));
      if (response.statusCode < 200 || response.statusCode >= 300) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['ok'] != true) {
        return null;
      }
      final raw = decoded['rankings'] as List<dynamic>? ?? const [];
      final out = <String, ({double avg, int count})>{};
      for (final item in raw) {
        if (item is! Map) continue;
        final pid = (item['projectId'] ?? '').toString().trim();
        final avg = (item['avg'] as num?)?.toDouble() ?? 0.0;
        final count = (item['count'] as num?)?.toInt() ?? 0;
        if (pid.isEmpty || count == 0) continue;
        out[pid] = (avg: avg, count: count);
      }
      return out;
    } catch (_) {
      return null;
    }
  }

  /// Pull every mark row from the sheet's Marks tab.
  /// Returns null on network/config failure.
  Future<List<Map<String, dynamic>>?> pullAllMarks() async {
    if (!isConfigured) return null;
    try {
      final base = Uri.parse(_webhookUrl.trim());
      final uri = base.replace(queryParameters: {
        ...base.queryParameters,
        'action': 'allmarks',
      });
      final response = await _http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['ok'] != true) return null;
      final raw = decoded['marks'] as List<dynamic>? ?? const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return null;
    }
  }

  /// Ask the sheet which teachers have submitted marks and how many each.
  /// Returns null on network/config failure.
  Future<({
    List<({String name, int count})> teachers,
    int totalProjects,
  })?> pullTeacherCompletion() async {
    if (!isConfigured) return null;
    try {
      final base = Uri.parse(_webhookUrl.trim());
      final uri = base.replace(queryParameters: {
        ...base.queryParameters,
        'action': 'teachers',
      });
      final response = await _http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));
      if (response.statusCode < 200 || response.statusCode >= 300) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['ok'] != true) {
        return null;
      }
      final rawTeachers = decoded['teachers'] as List<dynamic>? ?? const [];
      final teachers = rawTeachers
          .whereType<Map>()
          .map((m) => (
                name: (m['name'] ?? '').toString().trim(),
                count: (m['count'] as num?)?.toInt() ?? 0,
              ))
          .where((t) => t.name.isNotEmpty)
          .toList();
      final total = (decoded['totalProjects'] as num?)?.toInt() ?? 0;
      return (teachers: teachers, totalProjects: total);
    } catch (_) {
      return null;
    }
  }

  /// Pull aggregate marks rankings from the sheet (all teachers).
  /// Returns null on network/config failure.
  Future<Map<String, ({double avg, int count})>?> pullMarksRankings() async {
    if (!isConfigured) return null;
    try {
      final base = Uri.parse(_webhookUrl.trim());
      final uri = base.replace(queryParameters: {
        ...base.queryParameters,
        'action': 'marksrankings',
      });
      final response = await _http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));
      if (response.statusCode < 200 || response.statusCode >= 300) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['ok'] != true) {
        return null;
      }
      final raw = decoded['rankings'] as List<dynamic>? ?? const [];
      final out = <String, ({double avg, int count})>{};
      for (final item in raw) {
        if (item is! Map) continue;
        final pid = (item['projectId'] ?? '').toString().trim();
        final avg = (item['avg'] as num?)?.toDouble() ?? 0.0;
        final count = (item['count'] as num?)?.toInt() ?? 0;
        if (pid.isEmpty || count == 0) continue;
        out[pid] = (avg: avg, count: count);
      }
      return out;
    } catch (_) {
      return null;
    }
  }

  /// Authenticate against the Teachers sheet.
  /// Returns ok=false with error message on any failure.

  Future<({bool ok, String? name, String? teacherId, String? error})> login({
    required String username,
    required String password,
  }) async {
    if (!isConfigured) {
      return (
        ok: false,
        name: null,
        teacherId: null,
        error: 'Webhook URL not configured',
      );
    }

    final uri = Uri.parse(_webhookUrl.trim());
    final resp = await _postWithRedirect(uri, {
      'type': 'login',
      'username': username,
      'password': password,
    });

    if (resp == null) {
      return (
        ok: false,
        name: null,
        teacherId: null,
        error: 'Network error',
      );
    }

    final body = resp.body.trim();

    if (body.startsWith('<')) {
      return (
        ok: false,
        name: null,
        teacherId: null,
        error: 'Auth block: set "Who has access" to "Anyone" in Apps Script',
      );
    }

    Map<String, dynamic>? decoded;
    try {
      final raw = jsonDecode(body);
      if (raw is Map<String, dynamic>) decoded = raw;
    } catch (_) {}

    if (decoded != null && decoded['ok'] == true) {
      return (
        ok: true,
        name: (decoded['name'] ?? '').toString().trim(),
        teacherId: (decoded['teacherId'] ?? '').toString().trim(),
        error: null,
      );
    }

    if (decoded != null) {
      return (
        ok: false,
        name: null,
        teacherId: null,
        error: (decoded['error'] ?? 'Login failed').toString(),
      );
    }

    switch (resp.statusCode) {
      case 401:
        return (
          ok: false,
          name: null,
          teacherId: null,
          error: 'Invalid username or password',
        );
      case 403:
        return (
          ok: false,
          name: null,
          teacherId: null,
          error: 'Account is disabled',
        );
    }
    return (
      ok: false,
      name: null,
      teacherId: null,
      error: 'Server error (${resp.statusCode})',
    );
  }

  Future<http.Response?> _postWithRedirect(
    Uri uri,
    Map<String, Object?> payload,
  ) async {
    try {
      final client = http.Client();
      try {
        final request = http.Request('POST', uri)
          ..headers['Content-Type'] = 'application/json'
          ..body = jsonEncode(payload)
          ..followRedirects = false;
        final streamed = await client
            .send(request)
            .timeout(const Duration(seconds: 15));
        final initial = await http.Response.fromStream(streamed);

        // Handle ALL redirects (301/302/303/307/308). Apps Script
        // uses 302 historically but can return 307 for POST requests.
        // Always follow with GET to the Location header.
        if (initial.statusCode >= 300 && initial.statusCode < 400) {
          final location = initial.headers['location'];
          if (location == null || location.isEmpty) return initial;
          return await http
              .get(Uri.parse(location))
              .timeout(const Duration(seconds: 15));
        }
        return initial;
      } finally {
        client.close();
      }
    } catch (_) {
      return null;
    }
  }

  /// Pull all marks for a specific teacher from the sheet.
  Future<List<Map<String, dynamic>>?> pullTeacherMarks(
      String teacherName) async {
    if (!isConfigured) return null;
    try {
      final base = Uri.parse(_webhookUrl.trim());
      final uri = base.replace(queryParameters: {
        ...base.queryParameters,
        'action': 'allmarks',
        'name': teacherName,
      });
      final response = await _http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['ok'] != true) {
        return null;
      }
      final raw = decoded['marks'] as List<dynamic>? ?? const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<bool> _postPayload(Map<String, Object?> payload) async {
    final uri = Uri.parse(_webhookUrl.trim());
    // ignore: avoid_print
    print('=== POST uri=$uri type=${payload['type']} ===');
    final resp = await _postWithRedirect(uri, payload);
    // ignore: avoid_print
    final preview = resp == null ? 'NULL' : (resp.body.length > 200 ? resp.body.substring(0, 200) : resp.body);
    print('=== POST resp: status=${resp?.statusCode} body=$preview ===');
    if (resp == null) return false;
    if (resp.statusCode < 200 || resp.statusCode >= 300) return false;
    final body = resp.body.trim();
    if (body.startsWith('<')) {
      // Apps Script returned an HTML login page → deployment is wrong.
      // See: "Who has access" must be "Anyone".
      return false;
    }
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded['ok'] == true;
      }
    } catch (_) {}
    return false;
  }

  /// Seeds realistic showcase demo projects into local Drift SQLite and,
  /// when configured, posts each submission to the Apps Script webhook.
  Future<({int seededCount, int postedCount})> seedDemoProjects({
    bool postToWebhook = true,
  }) async {
    final now = DateTime.now().toUtc();
    final samples = [
      {
        'id': 'proj-demo-101',
        'title': 'Smart Campus Transit Tracker',
        'track': 'MOBILE & IOT',
        'summary':
            'Real-time shuttle and campus route tracker with offline-first caching and live stop arrival estimates.',
        'team': 'Taungoo Systems Lab',
        'booth': 'B-01',
        'imageUrl':
            'https://images.unsplash.com/photo-1518770660439-4636190af475?auto=format&fit=crop&w=1200&q=80',
        'techStack': ['Flutter', 'Dart', 'SQLite', 'MQTT'],
        'accentHex': '#00F5D4',
        'sortOrder': 1,
        'approved': true,
      },
      {
        'id': 'proj-demo-102',
        'title': 'AegisGrid Microgrid Monitor',
        'track': 'EMBEDDED & AI',
        'summary':
            'Edge telemetry dashboard forecasting solar-battery load balance and fault alerts across campus blocks.',
        'team': 'VoltCraft Collective',
        'booth': 'B-02',
        'imageUrl':
            'https://images.unsplash.com/photo-1581091226825-a6a2a5aee158?auto=format&fit=crop&w=1200&q=80',
        'techStack': ['Python', 'TensorFlow Lite', 'ESP32', 'PostgreSQL'],
        'accentHex': '#FFBE0B',
        'sortOrder': 2,
        'approved': true,
      },
      {
        'id': 'proj-demo-103',
        'title': 'CivicLedger Permit Portal',
        'track': 'WEB & CLOUD',
        'summary':
            'Streamlined local registration and document verification workflow with audit trails and instant status tracking.',
        'team': 'CloudForge Team',
        'booth': 'B-03',
        'imageUrl':
            'https://images.unsplash.com/photo-1555066931-4365d14bab8c?auto=format&fit=crop&w=1200&q=80',
        'techStack': ['TypeScript', 'Node.js', 'Docker', 'MySQL'],
        'accentHex': '#FF006E',
        'sortOrder': 3,
        'approved': true,
      },
    ];

    final companions = <ShowcaseProjectsCompanion>[];
    var postedCount = 0;

    for (var i = 0; i < samples.length; i++) {
      final item = samples[i];
      final techList = (item['techStack'] as List<String>);
      final rawImage = (item['imageUrl'] as String?)?.trim() ?? '';
      final validImage = rawImage.startsWith('https://') ? rawImage : null;

      companions.add(
        ShowcaseProjectsCompanion.insert(
          projectId: item['id']! as String,
          title: item['title']! as String,
          track: item['track']! as String,
          summary: Value(item['summary']! as String),
          team: Value(item['team']! as String),
          booth: Value(item['booth']! as String),
          imageUrl: Value(validImage),
          techStackJson: Value(jsonEncode(techList)),
          accentHex: Value(item['accentHex']! as String),
          sortOrder: Value(item['sortOrder'] as int? ?? i),
          approved: const Value(true),
          updatedAt: now,
        ),
      );

      if (postToWebhook && isConfigured) {
        final ok = await _postPayload({
          'type': 'project_submission',
          'id': item['id'],
          'title': item['title'],
          'track': item['track'],
          'summary': item['summary'],
          'team': item['team'],
          'booth': item['booth'],
          'imageUrl': validImage ?? '',
          'techStack': techList,
          'accentHex': item['accentHex'],
          'approved': false,
        });
        if (ok) postedCount++;
      }
    }

    await _db.upsertProjects(companions, pruneMissing: false);
    return (seededCount: companions.length, postedCount: postedCount);
  }

}
