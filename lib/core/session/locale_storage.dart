import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction for persisting the customer's selected language code.
abstract interface class LocaleStorage {
  Future<String?> getLocaleCode();
  Future<void> saveLocaleCode(String languageCode);
}

/// SharedPreferences-backed locale storage namespaced by app ID.
class SharedPreferencesLocaleStorage implements LocaleStorage {
  SharedPreferencesLocaleStorage({
    required String namespace,
  }) : _localeKey = '${namespace}_locale';

  final String _localeKey;

  @override
  Future<String?> getLocaleCode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_localeKey);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> saveLocaleCode(String languageCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, languageCode);
    } on MissingPluginException {
      // Ignore in unmocked unit/widget test environments.
    } on PlatformException {
      // Ignore in unmocked unit/widget test environments.
    }
  }
}

/// In-memory locale storage for deterministic unit and widget tests.
class InMemoryLocaleStorage implements LocaleStorage {
  InMemoryLocaleStorage({String? initialLocaleCode})
      : _localeCode = initialLocaleCode;

  String? _localeCode;

  @override
  Future<String?> getLocaleCode() async => _localeCode;

  @override
  Future<void> saveLocaleCode(String languageCode) async {
    _localeCode = languageCode;
  }
}
