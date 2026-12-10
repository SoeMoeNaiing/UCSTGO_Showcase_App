// Default entry point. Flutter's Android build always looks for
// lib/main.dart during `assembleDebug`/`assembleRelease` packaging,
// even when `flutter run -t <other.dart>` is used. This file exists
// purely to satisfy that requirement and re-exports the teacher app.
//
// Use explicit entry points at runtime:
//   flutter run -t lib/main_teacher.dart       (teacher/tablet)
//   flutter run -t lib/main_exhibition.dart    (kiosk/TV)
import 'main_teacher.dart' as teacher;

Future<void> main() => teacher.main();
