import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  final SharedPreferences _prefs;

  SettingsStorage(this._prefs);

  static Future<SettingsStorage> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsStorage(prefs);
  }

  bool get showCompletedProjects =>
      _prefs.getBool('show_completed_projects') ?? true;

  bool get showCompletedStages =>
      _prefs.getBool('show_completed_stages') ?? true;

  bool get compactMode => _prefs.getBool('compact_mode') ?? false;

  Future<void> setShowCompletedProjects(bool value) async {
    await _prefs.setBool('show_completed_projects', value);
  }

  Future<void> setShowCompletedStages(bool value) async {
    await _prefs.setBool('show_completed_stages', value);
  }

  Future<void> setCompactMode(bool value) async {
    await _prefs.setBool('compact_mode', value);
  }

  Future<void> reset() async {
    await _prefs.remove('show_completed_projects');
    await _prefs.remove('show_completed_stages');
    await _prefs.remove('compact_mode');
  }
}
