import 'spend_category.dart';
import 'transaction_record.dart';

class MonthlySpend {
  const MonthlySpend({required this.month, required this.amountCents});

  final DateTime month;
  final int amountCents;
}

class DashboardSummary {
  const DashboardSummary({
    required this.balanceCents,
    required this.monthIncomeCents,
    required this.monthExpenseCents,
    required this.lastSixMonths,
    required this.recentTransactions,
    required this.totalTransactions,
  });

  final int balanceCents;
  final int monthIncomeCents;
  final int monthExpenseCents;
  final List<MonthlySpend> lastSixMonths;
  final List<TransactionRecord> recentTransactions;
  final int totalTransactions;

  bool get hasData => totalTransactions > 0;
}

class CategoryTotal {
  const CategoryTotal({
    required this.category,
    required this.amountCents,
    required this.share,
  });

  final SpendCategory category;
  final int amountCents;

  /// Fraction from 0.0 to 1.0 of the current month's expenses.
  final double share;
}

class InsightsSummary {
  const InsightsSummary({
    required this.month,
    required this.previousMonth,
    required this.currentMonthExpenseCents,
    required this.previousMonthExpenseCents,
    required this.changePercent,
    required this.topCategory,
    required this.topCategoryCents,
    required this.topCategoryShare,
    required this.categoryTotals,
    required this.transactionCountThisMonth,
    required this.hasData,
  });

  final DateTime month;
  final DateTime previousMonth;
  final int currentMonthExpenseCents;
  final int previousMonthExpenseCents;

  /// Null when the previous month had no expenses, so a percentage would be
  /// misleading.
  final double? changePercent;
  final SpendCategory? topCategory;
  final int topCategoryCents;
  final double topCategoryShare;
  final List<CategoryTotal> categoryTotals;
  final int transactionCountThisMonth;
  final bool hasData;

  bool get hasCurrentMonthExpenses => currentMonthExpenseCents > 0;
}

enum BudgetAlertLevel { none, warning, exceeded }

class BudgetStatus {
  const BudgetStatus({
    required this.limitCents,
    required this.spentCents,
  });

  final int limitCents;
  final int spentCents;

  bool get isConfigured => limitCents > 0;

  int get remainingCents => limitCents - spentCents;

  /// Unclamped usage fraction (e.g. 0.85 means 85%, 1.2 means 120%).
  double get usageRatio => limitCents <= 0 ? 0.0 : spentCents / limitCents;

  /// Clamped to [0.0, 1.0] for progress bars.
  double get clampedProgress => usageRatio.clamp(0.0, 1.0);

  BudgetAlertLevel get alertLevel {
    if (!isConfigured) return BudgetAlertLevel.none;
    if (usageRatio >= 1.0) return BudgetAlertLevel.exceeded;
    if (usageRatio >= 0.8) return BudgetAlertLevel.warning;
    return BudgetAlertLevel.none;
  }
}
