import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  ThemeService(this._prefs);

  static const String _themeModeKey = 'theme_mode';

  final SharedPreferences _prefs;

  /// Get saved theme mode, defaults to system if not set
  ThemeMode getThemeMode() {
    final String? themeModeString = _prefs.getString(_themeModeKey);

    if (themeModeString == null) {
      return ThemeMode.system;
    }

    switch (themeModeString) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  /// Save theme mode to persistent storage
  Future<bool> setThemeMode(ThemeMode themeMode) async {
    String themeModeString;

    switch (themeMode) {
      case ThemeMode.light:
        themeModeString = 'light';
        break;
      case ThemeMode.dark:
        themeModeString = 'dark';
        break;
      case ThemeMode.system:
        themeModeString = 'system';
        break;
    }

    return _prefs.setString(_themeModeKey, themeModeString);
  }

  /// Check if dark mode is explicitly set
  bool isDarkMode() {
    return getThemeMode() == ThemeMode.dark;
  }

  /// Check if light mode is explicitly set
  bool isLightMode() {
    return getThemeMode() == ThemeMode.light;
  }

  /// Check if system mode is set (default)
  bool isSystemMode() {
    return getThemeMode() == ThemeMode.system;
  }

  /// Clear theme preference (resets to system default)
  Future<bool> clearThemeMode() async {
    return _prefs.remove(_themeModeKey);
  }
}
