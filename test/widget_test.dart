import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartspend/core/app_settings.dart';
import 'package:smartspend/core/app_strings.dart';

void main() {
  test('AppSettings toggles locale and theme mode', () {
    final settings = AppSettings();

    expect(settings.isArabic, isTrue);
    expect(settings.isDark, isFalse);

    settings.toggleLocale();
    expect(settings.isArabic, isFalse);
    expect(settings.locale, const Locale('en'));

    settings.toggleThemeMode();
    expect(settings.isDark, isTrue);
    expect(settings.themeMode, ThemeMode.dark);
  });

  test('AppStrings keeps SmartSpend brand name fixed in Arabic and English',
      () {
    const ar = AppStrings(Locale('ar'));
    const en = AppStrings(Locale('en'));

    expect(ar.appName, 'SmartSpend');
    expect(en.appName, 'SmartSpend');
    expect(ar.money(15050), '150.50 ج.م');
    expect(en.money(15050), '150.50 EGP');
  });
}
