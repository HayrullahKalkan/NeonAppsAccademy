import 'package:shared_preferences/shared_preferences.dart';

abstract interface class StorageService {
  Future<void> saveProgress(double progress);
  Future<double> loadProgress();
  Future<void> clearProgress();
}

class SharedPreferencesStorageService implements StorageService {
  late final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  static const String _progressKey = 'restoration_progress';

  @override
  Future<void> saveProgress(double progress) =>
      _prefs.setDouble(_progressKey, progress);

  @override
  Future<double> loadProgress() async =>
      await _prefs.getDouble(_progressKey) ?? 0.0;

  @override
  Future<void> clearProgress() => _prefs.remove(_progressKey);
}
