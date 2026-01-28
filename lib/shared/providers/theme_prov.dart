import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'prefs_prov.dart';

final themeProv = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  final prefs = ref.watch(prefsProv);
  return ThemeNotifier(prefs);
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  final PrefsService _prefs;

  ThemeNotifier(this._prefs) : super(_prefs.themeMode);

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _prefs.setThemeMode(state);
  }

  void set(ThemeMode mode) {
    state = mode;
    _prefs.setThemeMode(mode);
  }

  bool get isDark => state == ThemeMode.dark;
}
