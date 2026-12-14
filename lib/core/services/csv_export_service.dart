import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

import '../database/app_database.dart';

class CsvExportService {
  /// Target folder name — same on every platform.
  static const String kFolderName = 'Projects Marking';

  static String _cell(Object? v) {
    // Numbers: strip trailing .0 so 45.0 → "45", but keep 45.5 as "45.5"
    if (v is num) {
      if (v == v.roundToDouble()) return v.toInt().toString();
      return v.toString();
    }
    final s = (v ?? '').toString();
    if (s.contains(',') ||
        s.contains('"') ||
        s.contains('\n') ||
        s.contains('\r')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }

  /// Returns the folder path being used, or null if permission failed.
  /// Useful for showing "Saved to /storage/.../Projects Marking" in a toast.
  static Future<String?> resolveTargetFolder() async {
    if (Platform.isAndroid) {
      // Request MANAGE_EXTERNAL_STORAGE (Android 11+)
      // or WRITE_EXTERNAL_STORAGE (Android 10-)
      if (!await Permission.manageExternalStorage.isGranted) {
        final status = await Permission.manageExternalStorage.request();
        if (!status.isGranted) {
          return null;
        }
      }
      return '/storage/emulated/0/$kFolderName';
    }

    if (Platform.isIOS) {
      final home = Platform.environment['HOME'] ?? '';
      return '$home/Documents/$kFolderName';
    }

    if (Platform.isWindows) {
      final home = Platform.environment['USERPROFILE'] ?? '';
      return '$home\\$kFolderName';
    }

    // Linux, macOS
    final home = Platform.environment['HOME'] ?? '';
    return '$home/$kFolderName';
  }

  /// Save CSV to the "Projects Marking" folder.
  /// Returns the full file path, or null on failure (permission denied,
  /// I/O error, etc).
  static Future<String?> saveCsv({
    required String filename,
    required String csv,
  }) async {
    final folderPath = await resolveTargetFolder();
    if (folderPath == null) return null;

    try {
      final dir = Directory(folderPath);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final file = File('$folderPath/$filename');
      await file.writeAsString(csv, flush: true);
      return file.path;
    } catch (_) {
      return null;
    }
  }

  static const String myMarksHeader =
      'Teacher,Teacher Type,Project ID,Category,Project Title,'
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
        m.teacherType,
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
        r['teacherType'],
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
