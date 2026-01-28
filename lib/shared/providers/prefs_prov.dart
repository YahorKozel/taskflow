import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPrefsProv = FutureProvider<SharedPreferences>((ref) async {
  return SharedPreferences.getInstance();
});

final prefsProv = Provider<PrefsService>((ref) {
  throw UnimplementedError();
});

class PrefsService {
  final SharedPreferences _prefs;

  static const _keyTheme = 'theme_mode';
  static const _keyLocale = 'locale';

  PrefsService(this._prefs);

  ThemeMode get themeMode {
    final v = _prefs.getString(_keyTheme);
    switch (v) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    String v;
    switch (mode) {
      case ThemeMode.dark:
        v = 'dark';
        break;
      case ThemeMode.light:
        v = 'light';
        break;
      default:
        v = 'system';
    }
    await _prefs.setString(_keyTheme, v);
  }

  Locale get locale {
    final v = _prefs.getString(_keyLocale);
    if (v != null && v.isNotEmpty) {
      return Locale(v);
    }
    return const Locale('en');
  }

  Future<void> setLocale(Locale locale) async {
    await _prefs.setString(_keyLocale, locale.languageCode);
  }
}
