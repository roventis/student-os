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
  }

  static String? getString(String key) => _prefs?.getString(key);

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
