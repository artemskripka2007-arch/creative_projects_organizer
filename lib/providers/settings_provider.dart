import 'package:flutter/foundation.dart';

import '../core/services/settings_storage.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsStorage _storage;

  SettingsProvider(this._storage);

  bool get showCompletedProjects => _storage.showCompletedProjects;

  bool get showCompletedStages => _storage.showCompletedStages;

  bool get compactMode => _storage.compactMode;

  Future<void> setShowCompletedProjects(bool value) async {
    await _storage.setShowCompletedProjects(value);
    notifyListeners();
  }

  Future<void> setShowCompletedStages(bool value) async {
    await _storage.setShowCompletedStages(value);
    notifyListeners();
  }

  Future<void> setCompactMode(bool value) async {
    await _storage.setCompactMode(value);
    notifyListeners();
  }

  Future<void> resetSettings() async {
    await _storage.reset();
    notifyListeners();
  }
}
