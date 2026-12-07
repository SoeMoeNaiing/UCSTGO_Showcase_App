import 'dart:io';

import 'package:file_selector/file_selector.dart';

import '../database/app_database.dart';

class CsvExportService {
  static String _cell(Object? v) {
    final s = (v ?? '').toString();
    if (s.contains(',') ||
        s.contains('"') ||
        s.contains('\n') ||
        s.contains('\r')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }

  static Future<String?> saveCsv({
    required String filename,
    required String csv,
  }) async {
    final location = await getSaveLocation(
      suggestedName: filename,
      acceptedTypeGroups: [
        const XTypeGroup(
          label: 'CSV',
          extensions: <String>['csv'],
          mimeTypes: <String>['text/csv'],
        ),
      ],
    );
    if (location == null) return null;
    final file = File(location.path);
    await file.writeAsString(csv, flush: true);
    return location.path;
  }

  static const String myMarksHeader =
      'Teacher,Project ID,Category,Project Title,'
      'Interface Design (10),Reasonable Function (10),'
      'Properly Working (10),Usability (10),Creative Idea (10),'
      'Total (50),'
      'Remark: Interface Design,Remark: Reasonable Function,'
      'Remark: Properly Working,Remark: Usability,Remark: Creative Idea,'
      'Overall Remark,Submitted At';

  static String buildMyMarksCsv(List<ProjectMark> marks) {
    final buf = StringBuffer()..writeln(myMarksHeader);
    for (final m in marks) {
      buf.writeln([
        m.teacherName,
        m.projectId,
        m.category,
        m.projectTitle,
        m.c1,
        m.c2,
        m.c3,
        m.c4,
        m.c5,
        m.total,
        m.remarkC1,
        m.remarkC2,
        m.remarkC3,
        m.remarkC4,
        m.remarkC5,
        m.overallRemark,
        m.createdAt.toIso8601String(),
      ].map(_cell).join(','));
    }
    return buf.toString();
  }

  static String buildAllMarksCsv(List<Map<String, dynamic>> rows) {
    final buf = StringBuffer()..writeln(myMarksHeader);
    for (final r in rows) {
      buf.writeln([
        r['teacherName'],
        r['projectId'],
        r['category'],
        r['projectTitle'],
        r['c1'],
        r['c2'],
        r['c3'],
        r['c4'],
        r['c5'],
        r['total'],
        r['remarkC1'],
        r['remarkC2'],
        r['remarkC3'],
        r['remarkC4'],
        r['remarkC5'],
        r['overallRemark'],
        r['createdAt'],
      ].map(_cell).join(','));
    }
    return buf.toString();
  }

  static String safeFilenamePart(String s) {
    final cleaned = s.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
    return cleaned.isEmpty ? 'teacher' : cleaned;
  }
}
