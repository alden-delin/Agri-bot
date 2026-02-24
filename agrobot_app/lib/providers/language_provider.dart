import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

class LanguageProvider with ChangeNotifier {
  SupportedLanguage _currentLanguage = SupportedLanguage.english;
  
  SupportedLanguage get currentLanguage => _currentLanguage;

  // Initialize language from storage
  Future<void> loadLanguage() async {
    final languageCode = StorageService().getLanguage() ?? 'en';
    _currentLanguage = SupportedLanguage.values.firstWhere(
      (lang) => lang.code == languageCode,
      orElse: () => SupportedLanguage.english,
    );
    notifyListeners();
  }

  // Change language and persist
  Future<void> changeLanguage(SupportedLanguage newLanguage) async {
    if (_currentLanguage != newLanguage) {
      _currentLanguage = newLanguage;
      await StorageService().setLanguage(newLanguage.code);
      notifyListeners();
    }
  }

  // Get localized string based on current language
  String getLocalizedString(String key) {
    // This will be expanded based on your localization needs
    return key;
  }
}
