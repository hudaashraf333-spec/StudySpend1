import 'transaction_type.dart';

enum SpendCategory {
  food('food', expense: true, income: false),
  transport('transport', expense: true, income: false),
  shopping('shopping', expense: true, income: false),
  bills('bills', expense: true, income: false),
  health('health', expense: true, income: false),
  education('education', expense: true, income: false),
  entertainment('entertainment', expense: true, income: false),
  rent('rent', expense: true, income: false),
  salary('salary', expense: false, income: true),
  freelance('freelance', expense: false, income: true),
  gift('gift', expense: false, income: true),
  other('other', expense: true, income: true);

  const SpendCategory(
    this.id, {
    required this.expense,
    required this.income,
  });

  final String id;
  final bool expense;
  final bool income;

  bool supports(TransactionType type) {
    switch (type) {
      case TransactionType.expense:
        return expense;
      case TransactionType.income:
        return income;
    }
  }

  static List<SpendCategory> forType(TransactionType type) {
    return values.where((category) => category.supports(type)).toList();
  }

  /// Returns null for an unknown category instead of silently inventing one.
  static SpendCategory? tryParse(Object? value) {
    if (value is SpendCategory) return value;
    if (value is! String) return null;
    final normalized = value.trim().toLowerCase();

    for (final category in values) {
      if (category.id == normalized || category.name == normalized) {
        return category;
      }
    }

    switch (normalized) {
      case 'طعام':
      case 'أكل':
      case 'اكل':
      case 'مطاعم':
      case 'سوبر ماركت':
      case 'groceries':
      case 'restaurant':
        return SpendCategory.food;
      case 'مواصلات':
      case 'بنزين':
      case 'وقود':
      case 'fuel':
      case 'car':
        return SpendCategory.transport;
      case 'تسوق':
        return SpendCategory.shopping;
      case 'فواتير':
      case 'كهرباء':
      case 'إنترنت':
      case 'انترنت':
      case 'internet':
        return SpendCategory.bills;
      case 'صحة':
      case 'دواء':
      case 'pharmacy':
        return SpendCategory.health;
      case 'تعليم':
      case 'دراسة':
      case 'كتب':
        return SpendCategory.education;
      case 'ترفيه':
      case 'سينما':
        return SpendCategory.entertainment;
      case 'إيجار':
      case 'ايجار':
        return SpendCategory.rent;
      case 'راتب':
      case 'مرتب':
        return SpendCategory.salary;
      case 'عمل حر':
      case 'فريلانس':
        return SpendCategory.freelance;
      case 'هدية':
      case 'هدايا':
        return SpendCategory.gift;
      case 'أخرى':
      case 'اخرى':
      case 'متنوع':
        return SpendCategory.other;
      default:
        return null;
    }
  }
}
