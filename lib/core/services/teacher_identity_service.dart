import 'package:shared_preferences/shared_preferences.dart';

class TeacherIdentityService {
  TeacherIdentityService(this._prefs);
  static const String _storageKey = 'teacher_name_v1';
  final SharedPreferences _prefs;

  String? get currentName {
    final v = _prefs.getString(_storageKey);
    return (v == null || v.isEmpty) ? null : v;
  }

  Future<void> setName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await _prefs.setString(_storageKey, trimmed);
  }

  Future<void> clear() async {
    await _prefs.remove(_storageKey);
  }
}
