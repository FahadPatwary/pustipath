import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageService extends ChangeNotifier {
  static const String _languageKey = 'selected_language';
  Locale _currentLocale = const Locale('bn'); // Default to Bengali

  Locale get currentLocale => _currentLocale;
  bool get isBangla => _currentLocale.languageCode == 'bn';

  Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(_languageKey) ?? 'bn';
    _currentLocale = Locale(languageCode);
    notifyListeners();
  }

  Future<void> changeLanguage(String languageCode) async {
    if (_currentLocale.languageCode != languageCode) {
      _currentLocale = Locale(languageCode);
      notifyListeners(); // Update UI immediately before async persistence
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, languageCode);
    }
  }

  Future<void> setBangla() async {
    await changeLanguage('bn');
  }

  Future<void> setEnglish() async {
    await changeLanguage('en');
  }
}