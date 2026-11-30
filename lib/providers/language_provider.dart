import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Services/language_service.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');
  String? _languageId;

  Locale get locale => _locale;
  String get languageCode => _locale.languageCode;
  String? get languageId => _languageId;

  Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _locale = Locale(
      prefs.getString(LanguageService.selectedLanguageCodeKey) ?? 'en',
    );
    _languageId = prefs.getString(LanguageService.selectedLanguageIdKey);
    notifyListeners();
  }

  Future<void> setLanguage(String code, {String? languageId}) async {
    if (_locale.languageCode == code && _languageId == languageId) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(LanguageService.selectedLanguageCodeKey, code);
    if (languageId == null || languageId.isEmpty) {
      await prefs.remove(LanguageService.selectedLanguageIdKey);
    } else {
      await prefs.setString(LanguageService.selectedLanguageIdKey, languageId);
    }

    _locale = Locale(code);
    _languageId = languageId;
    notifyListeners();
  }
}
