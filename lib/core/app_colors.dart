import 'package:flutter/material.dart';

/// Central Modern Indigo & Coral palette for SmartSpend.
class AppColors {
  const AppColors._();

  // Brand colors
  static const Color indigo = Color(0xFF4F46E5);
  static const Color violet = Color(0xFF7C3AED);
  static const Color softIndigo = Color(0xFFEEF2FF);

  // Semantic colors
  static const Color income = Color(0xFF10B981);
  static const Color incomeDark = Color(0xFF34D399);
  static const Color expense = Color(0xFFE11D48);
  static const Color expenseDark = Color(0xFFFB7185);
  static const Color warning = Color(0xFFF59E0B);

  // Neutrals & surfaces
  static const Color ink = Color(0xFF111827);
  static const Color lightBackground = Color(0xFFFAFAFC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE8E8F0);

  static const Color darkBackground = Color(0xFF0E0E1A);
  static const Color darkCard = Color(0xFF18182B);
  static const Color darkBorder = Color(0xFF282842);

  static const LinearGradient balanceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [indigo, violet],
  );

  static const LinearGradient aiGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4F46E5), Color(0xFF9333EA)],
  );

  static Color incomeColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? incomeDark : income;

  static Color expenseColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? expenseDark : expense;

  static Color cardColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkCard : lightCard;

  static Color softBorder(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkBorder
          : lightBorder;

  static Color softBorderFromScheme(ColorScheme scheme) =>
      scheme.brightness == Brightness.dark ? darkBorder : lightBorder;
}
