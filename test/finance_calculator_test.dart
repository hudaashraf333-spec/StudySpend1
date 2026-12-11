import 'package:flutter_test/flutter_test.dart';
import 'package:smartspend/models/finance_summary.dart';
import 'package:smartspend/models/spend_category.dart';
import 'package:smartspend/models/transaction_record.dart';
import 'package:smartspend/models/transaction_type.dart';
import 'package:smartspend/utils/finance_calculator.dart';

TransactionRecord tx({
  required int amountCents,
  required TransactionType type,
  required SpendCategory category,
  required DateTime date,
  String description = 'test',
  int? id,
}) {
  return TransactionRecord(
    id: id,
    amountCents: amountCents,
    type: type,
    category: category,
    date: dateOnly(date),
    description: description,
    createdAt: date.add(const Duration(hours: 1)),
  );
}

void main() {
  final now = DateTime(2026, 10, 19);

  group('dashboard totals', () {
    test('calculates balance, monthly totals, and six month chart', () {
      final items = [
        tx(
          amountCents: 1000000,
          type: TransactionType.income,
          category: SpendCategory.salary,
          date: DateTime(2026, 10, 1),
        ),
        tx(
          amountCents: 250000,
          type: TransactionType.expense,
          category: SpendCategory.rent,
          date: DateTime(2026, 10, 5),
        ),
        tx(
          amountCents: 50000,
          type: TransactionType.expense,
          category: SpendCategory.food,
          date: DateTime(2026, 9, 20),
        ),
        tx(
          amountCents: 200000,
          type: TransactionType.income,
          category: SpendCategory.freelance,
          date: DateTime(2026, 9, 25),
        ),
      ];

      final summary = FinanceCalculator.dashboard(items, now);

      expect(summary.balanceCents, 1000000 + 200000 - 250000 - 50000);
      expect(summary.monthIncomeCents, 1000000);
      expect(summary.monthExpenseCents, 250000);
      expect(summary.totalTransactions, 4);
      expect(summary.lastSixMonths.length, 6);
      expect(summary.lastSixMonths.last.month.month, 10);
      expect(summary.lastSixMonths.last.amountCents, 250000);
      expect(
        summary.lastSixMonths[summary.lastSixMonths.length - 2].amountCents,
        50000,
      );
      expect(summary.recentTransactions.first.date.month, 10);
    });

    test('returns zeros for an empty list', () {
      final summary = FinanceCalculator.dashboard(const [], now);

      expect(summary.balanceCents, 0);
      expect(summary.monthIncomeCents, 0);
      expect(summary.monthExpenseCents, 0);
      expect(summary.hasData, isFalse);
      expect(summary.recentTransactions, isEmpty);
    });
  });

  group('insights', () {
    test('finds the top category and compares with the previous month', () {
      final items = [
        tx(
          amountCents: 100000,
          type: TransactionType.expense,
          category: SpendCategory.food,
          date: DateTime(2026, 10, 3),
        ),
        tx(
          amountCents: 20000,
          type: TransactionType.expense,
          category: SpendCategory.food,
          date: DateTime(2026, 10, 10),
        ),
        tx(
          amountCents: 40000,
          type: TransactionType.expense,
          category: SpendCategory.transport,
          date: DateTime(2026, 10, 12),
        ),
        tx(
          amountCents: 80000,
          type: TransactionType.expense,
          category: SpendCategory.bills,
          date: DateTime(2026, 9, 15),
        ),
      ];

      final summary = FinanceCalculator.insights(items, now);

      expect(summary.currentMonthExpenseCents, 160000);
      expect(summary.previousMonthExpenseCents, 80000);
      expect(summary.changePercent, closeTo(100, 0.001));
      expect(summary.topCategory, SpendCategory.food);
      expect(summary.topCategoryCents, 120000);
      expect(summary.topCategoryShare, closeTo(0.75, 0.0001));
      expect(summary.categoryTotals.first.category, SpendCategory.food);
    });

    test('leaves the change percentage null when previous month is empty', () {
      final items = [
        tx(
          amountCents: 50000,
          type: TransactionType.expense,
          category: SpendCategory.food,
          date: DateTime(2026, 10, 3),
        ),
      ];

      final summary = FinanceCalculator.insights(items, now);

      expect(summary.changePercent, isNull);
      expect(summary.topCategory, SpendCategory.food);
    });

    test('ignores income when calculating spending insights', () {
      final items = [
        tx(
          amountCents: 900000,
          type: TransactionType.income,
          category: SpendCategory.salary,
          date: DateTime(2026, 10, 1),
        ),
      ];

      final summary = FinanceCalculator.insights(items, now);

      expect(summary.currentMonthExpenseCents, 0);
      expect(summary.topCategory, isNull);
      expect(summary.hasData, isTrue);
    });
  });

  group('budget status', () {
    test('detects normal, warning (>=80%), and exceeded (>=100%) levels', () {
      final items = [
        tx(
          amountCents: 85000,
          type: TransactionType.expense,
          category: SpendCategory.food,
          date: DateTime(2026, 10, 10),
        ),
        tx(
          amountCents: 500000,
          type: TransactionType.income,
          category: SpendCategory.salary,
          date: DateTime(2026, 10, 1),
        ),
      ];

      final warning = FinanceCalculator.budgetStatus(
        items,
        now,
        monthlyLimitCents: 100000,
      );
      expect(warning.isConfigured, isTrue);
      expect(warning.spentCents, 85000);
      expect(warning.remainingCents, 15000);
      expect(warning.alertLevel, BudgetAlertLevel.warning);

      final exceeded = FinanceCalculator.budgetStatus(
        items,
        now,
        monthlyLimitCents: 80000,
      );
      expect(exceeded.alertLevel, BudgetAlertLevel.exceeded);
      expect(exceeded.clampedProgress, 1.0);

      final unconfigured = FinanceCalculator.budgetStatus(
        items,
        now,
        monthlyLimitCents: null,
      );
      expect(unconfigured.isConfigured, isFalse);
      expect(unconfigured.alertLevel, BudgetAlertLevel.none);
    });
  });

  group('filters and search', () {
    test('filters by category, type, inclusive date range, and search query',
        () {
      final items = [
        tx(
          amountCents: 10000,
          type: TransactionType.expense,
          category: SpendCategory.food,
          date: DateTime(2026, 10, 1),
          description: 'غداء كشري',
        ),
        tx(
          amountCents: 20000,
          type: TransactionType.expense,
          category: SpendCategory.transport,
          date: DateTime(2026, 10, 5),
          description: 'بنزين العربية',
        ),
        tx(
          amountCents: 30000,
          type: TransactionType.income,
          category: SpendCategory.salary,
          date: DateTime(2026, 10, 5),
          description: 'راتب أكتوبر',
        ),
      ];

      final food = FinanceCalculator.filter(
        items,
        category: SpendCategory.food,
      );
      expect(food.length, 1);
      expect(food.first.amountCents, 10000);

      final expensesOnFifth = FinanceCalculator.filter(
        items,
        type: TransactionType.expense,
        from: DateTime(2026, 10, 5),
        to: DateTime(2026, 10, 5),
      );
      expect(expensesOnFifth.length, 1);
      expect(expensesOnFifth.first.category, SpendCategory.transport);

      final searched = FinanceCalculator.filter(items, query: 'بنزين');
      expect(searched.length, 1);
      expect(searched.first.category, SpendCategory.transport);

      final total = FinanceCalculator.totalForType(
        items,
        TransactionType.expense,
        from: DateTime(2026, 10, 1),
        to: DateTime(2026, 10, 31),
      );
      expect(total, 30000);
    });

    test('sorts newest first', () {
      final items = [
        tx(
          amountCents: 10000,
          type: TransactionType.expense,
          category: SpendCategory.food,
          date: DateTime(2026, 10, 1),
        ),
        tx(
          amountCents: 20000,
          type: TransactionType.expense,
          category: SpendCategory.food,
          date: DateTime(2026, 10, 9),
        ),
      ];

      final sorted = FinanceCalculator.sortNewestFirst(items);
      expect(sorted.first.date.day, 9);
    });
  });
}
