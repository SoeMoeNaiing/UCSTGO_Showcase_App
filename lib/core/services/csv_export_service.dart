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
      'Teacher,Project ID,Project Title,'
      '1. Problem Identification & Relevance (10),'
      '2. Innovation & Creativity (10),'
      '3. Technical Implementation (25),'
      '4. Functionality & Performance (15),'
      '5. Design & User Experience (10),'
      '6. Practical Application & Impact (10),'
      '7. Presentation & Demonstration (10),'
      '8. Technical Knowledge & Q&A (10),'
      'Total (100),Submitted At';

  static String buildMyMarksCsv(List<ProjectMark> marks) {
    final buf = StringBuffer()..writeln(myMarksHeader);
    for (final m in marks) {
      buf.writeln([
        m.teacherName,
        m.projectId,
        m.projectTitle,
        m.c1,
        m.c2,
        m.c3,
        m.c4,
        m.c5,
        m.c6,
        m.c7,
        m.c8,
        m.total,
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
        r['projectTitle'],
        r['c1'],
        r['c2'],
        r['c3'],
        r['c4'],
        r['c5'],
        r['c6'],
        r['c7'],
        r['c8'],
        r['total'],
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
