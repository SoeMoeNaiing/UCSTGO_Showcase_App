import 'package:shared_preferences/shared_preferences.dart';

/// Stores the authenticated teacher's identity across app restarts.
class TeacherIdentityService {
  TeacherIdentityService(this._prefs);

  static const String _nameKey = 'teacher_name_v1';
  static const String _idKey = 'teacher_id_v1';
  static const String _typeKey = 'teacher_type_v1';

  final SharedPreferences _prefs;

  String? get currentName {
    final v = _prefs.getString(_nameKey);
    return (v == null || v.isEmpty) ? null : v;
  }

  String? get currentTeacherId {
    final v = _prefs.getString(_idKey);
    return (v == null || v.isEmpty) ? null : v;
  }

  String? get currentTeacherType {
    final v = _prefs.getString(_typeKey);
    return (v == null || v.isEmpty) ? null : v;
  }

  Future<void> setIdentity({
    required String name,
    required String teacherId,
    String type = '',
  }) async {
    final n = name.trim();
    final t = teacherId.trim();
    if (n.isEmpty || t.isEmpty) return;
    await _prefs.setString(_nameKey, n);
    await _prefs.setString(_idKey, t);
    await _prefs.setString(_typeKey, type.trim());
  }

  Future<void> clear() async {
    await _prefs.remove(_nameKey);
    await _prefs.remove(_idKey);
    await _prefs.remove(_typeKey);
  }
}
