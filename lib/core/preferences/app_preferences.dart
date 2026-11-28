import 'package:shared_preferences/shared_preferences.dart';

/// Language and theme choices, kept across launches.
///
/// Uses the same legacy SharedPreferences store as the bill history, with
/// new keys only; nothing saved by v1.1.1 / v1.2.0 is touched.
class AppPreferences {
  AppPreferences._();

  static const String languageKey = 'app_language'; // 'bn' | 'en'
  static const String themeModeKey = 'app_theme_mode'; // 'system' | 'light' | 'dark'

  static Future<void> saveLanguage(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(languageKey, code);
  }

  static Future<void> saveThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(themeModeKey, mode);
  }
}
