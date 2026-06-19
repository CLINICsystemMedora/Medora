import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  /// Call once at startup to restore the saved locale.
  Future<void> loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code  = prefs.getString('locale') ?? 'en';
    _locale = Locale(code);
    notifyListeners();
  }

  /// Switch locale and persist the choice.
  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', locale.languageCode);
  }
}