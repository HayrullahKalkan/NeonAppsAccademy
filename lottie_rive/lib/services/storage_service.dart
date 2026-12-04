import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static const String _progressKey = 'restoration_progress';

  Future<void> saveProgress(double progress) async {
    await _prefs.setDouble(_progressKey, progress);
  }

  Future<double> loadProgress() async {
    return await _prefs.getDouble(_progressKey) ?? 0.0;
  }

  Future<void> clearProgress() async {
    await _prefs.remove(_progressKey);
  }
}
