import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction for persisting the customer's selected [ThemeMode].
abstract interface class ThemeModeStorage {
  Future<ThemeMode?> getThemeMode();
  Future<void> saveThemeMode(ThemeMode mode);
}

/// SharedPreferences-backed theme mode storage namespaced by app ID.
class SharedPreferencesThemeModeStorage implements ThemeModeStorage {
  SharedPreferencesThemeModeStorage({
    required String namespace,
  }) : _themeModeKey = '${namespace}_theme_mode';

  final String _themeModeKey;

  @override
  Future<ThemeMode?> getThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_themeModeKey);
      return _decode(raw);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeModeKey, _encode(mode));
    } on MissingPluginException {
      // Ignore in unmocked unit/widget test environments.
    } on PlatformException {
      // Ignore in unmocked unit/widget test environments.
    }
  }

  static String _encode(ThemeMode mode) => switch (mode) {
        ThemeMode.system => 'system',
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
      };

  static ThemeMode? _decode(String? raw) => switch (raw) {
        'system' => ThemeMode.system,
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => null,
      };
}

/// In-memory theme mode storage for deterministic unit and widget tests.
class InMemoryThemeModeStorage implements ThemeModeStorage {
  InMemoryThemeModeStorage({ThemeMode? initialThemeMode})
      : _themeMode = initialThemeMode;

  ThemeMode? _themeMode;

  @override
  Future<ThemeMode?> getThemeMode() async => _themeMode;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    _themeMode = mode;
  }
}
