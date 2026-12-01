import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/providers/showcase_providers.dart';

class ProjectScoreStat {
  const ProjectScoreStat({required this.avg, required this.count});

  final double avg;
  final int count;
}

class RatingController extends ChangeNotifier {
  RatingController(this.ref);

  final WidgetRef ref;
  String _selectedTrack = 'ALL';

  String get selectedTrack => _selectedTrack;

  void selectTrack(String track) {
    if (_selectedTrack == track) {
      return;
    }
    _selectedTrack = track;
    notifyListeners();
  }

  List<String> buildTracks(List<ShowcaseProject> projects) {
    return <String>[
      'ALL',
      ...<String>{for (final p in projects) p.track},
    ];
  }

  List<ShowcaseProject> filterProjects(List<ShowcaseProject> projects) {
    if (_selectedTrack == 'ALL') {
      return projects;
    }
    return projects.where((p) => p.track == _selectedTrack).toList();
  }

  void triggerInitialSync() {
    final syncService = ref.read(sheetsSyncServiceProvider);
    unawaited(syncService.pullCatalog());
    unawaited(syncService.syncPending());
  }

  Future<Map<String, ProjectScoreStat>> loadProjectScores(
    AppDatabase db,
  ) async {
    // Use ALL ratings, not just unsynced. Otherwise the teacher's
    // own score vanishes the moment it syncs to the sheet.
    final summary = await db.getRatingsSummary();
    return summary.map(
      (k, v) => MapEntry(k, ProjectScoreStat(avg: v.avg, count: v.count)),
    );
  }
}
