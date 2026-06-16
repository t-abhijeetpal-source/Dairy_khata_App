import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kLocaleKey = 'app_locale';

/// Persisted UI language: system default, English, or Hindi.
class LocaleNotifier extends ChangeNotifier {
  LocaleNotifier() {
    _load();
  }

  /// `null` means follow system locale.
  Locale? _locale;
  Locale? get locale => _locale;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString(_kLocaleKey);
    if (v == 'en') {
      _locale = const Locale('en');
    } else if (v == 'hi') {
      _locale = const Locale('hi');
    } else {
      _locale = null;
    }
    notifyListeners();
  }

  Future<void> setSystemLocale() async {
    _locale = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kLocaleKey);
  }

  Future<void> setEnglish() async {
    _locale = const Locale('en');
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocaleKey, 'en');
  }

  Future<void> setHindi() async {
    _locale = const Locale('hi');
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocaleKey, 'hi');
  }
}
