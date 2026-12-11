import 'package:flutter/material.dart';

/// App-wide settings for language (Arabic RTL / English LTR) and theme mode.
class AppSettings extends ChangeNotifier {
  static const List<Locale> supportedLocales = [
    Locale('ar'),
    Locale('en'),
  ];

  Locale _locale = const Locale('ar');
  ThemeMode _themeMode = ThemeMode.light;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;

  bool get isArabic => _locale.languageCode == 'ar';
  bool get isDark => _themeMode == ThemeMode.dark;

  void toggleLocale() {
    _locale = isArabic ? const Locale('en') : const Locale('ar');
    notifyListeners();
  }

  void toggleThemeMode() {
    _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}
