import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'prefs_prov.dart';

final localeProv = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  final prefs = ref.watch(prefsProv);
  return LocaleNotifier(prefs);
});

class LocaleNotifier extends StateNotifier<Locale> {
  final PrefsService _prefs;

  LocaleNotifier(this._prefs) : super(_prefs.locale);

  void set(Locale locale) {
    state = locale;
    _prefs.setLocale(locale);
  }

  void toggle() {
    final next = state.languageCode == 'en' 
        ? const Locale('pl') 
        : const Locale('en');
    set(next);
  }
}

const supportedLocales = [
  Locale('en'),
  Locale('pl'),
];
