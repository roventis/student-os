import 'package:shared_preferences/shared_preferences.dart';

/// Thin synchronous wrapper over SharedPreferences.
///
/// `init()` is awaited in main() before runApp so all reads below are
/// synchronous. In widget tests the service is never initialised and every
/// call safely no-ops, keeping providers testable without async setup.
abstract final class PrefsService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    // Phase 1.8 removed the glass-mode setting: drop its orphaned key
    // once, so no device keeps a stale `student_os.glass_mode` value
    // after the upgrade. Harmless if the key was never written.
    await _prefs?.remove('student_os.glass_mode');
  }

  static String? getString(String key) => _prefs?.getString(key);

  static List<String>? getStringList(String key) =>
      _prefs?.getStringList(key);

  static Future<void> setStringList(String key, List<String> value) async {
    await _prefs?.setStringList(key, value);
  }

  static bool? getBool(String key) => _prefs?.getBool(key);

  static Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  static Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  static Future<void> remove(String key) async {
    await _prefs?.remove(key);
  }
}
