import '../models/finance_summary.dart';
import '../models/spend_category.dart';
import '../models/transaction_record.dart';
import '../models/transaction_type.dart';

/// Pure, deterministic calculations over the transactions loaded from SQLite.
///
/// The LLM is never allowed to compute these numbers. It only receives the
/// already-calculated facts when the user asks for a written explanation.
class FinanceCalculator {
  const FinanceCalculator._();

  static DashboardSummary dashboard(
    List<TransactionRecord> all,
    DateTime now,
  ) {
    final monthStart = DateTime(now.year, now.month);
    final nextMonthStart = DateTime(now.year, now.month + 1);

    var balanceIncome = 0;
    var balanceExpense = 0;
    var monthIncome = 0;
    var monthExpense = 0;

    for (final tx in all) {
      if (tx.type == TransactionType.income) {
        balanceIncome += tx.amountCents;
      } else {
        balanceExpense += tx.amountCents;
      }

      if (!tx.date.isBefore(monthStart) && tx.date.isBefore(nextMonthStart)) {
        if (tx.type == TransactionType.income) {
          monthIncome += tx.amountCents;
        } else {
          monthExpense += tx.amountCents;
        }
      }
    }

    final lastSixMonths = List.generate(6, (index) {
      final offset = 5 - index;
      final start = DateTime(now.year, now.month - offset);
      final end = DateTime(now.year, now.month - offset + 1);
      var total = 0;
      for (final tx in all) {
        if (tx.type != TransactionType.expense) continue;
        if (!tx.date.isBefore(start) && tx.date.isBefore(end)) {
          total += tx.amountCents;
        }
      }
      return MonthlySpend(month: start, amountCents: total);
    });

    final sorted = sortNewestFirst(all);

    return DashboardSummary(
      balanceCents: balanceIncome - balanceExpense,
      monthIncomeCents: monthIncome,
      monthExpenseCents: monthExpense,
      lastSixMonths: lastSixMonths,
      recentTransactions: sorted.take(5).toList(growable: false),
      totalTransactions: all.length,
    );
  }

  static InsightsSummary insights(
    List<TransactionRecord> all,
    DateTime now,
  ) {
    final monthStart = DateTime(now.year, now.month);
    final nextMonthStart = DateTime(now.year, now.month + 1);
    final previousMonthStart = DateTime(now.year, now.month - 1);

    var currentExpense = 0;
    var previousExpense = 0;
    var transactionCountThisMonth = 0;
    final totals = <SpendCategory, int>{};

    for (final tx in all) {
      if (tx.type != TransactionType.expense) continue;

      final inCurrentMonth =
          !tx.date.isBefore(monthStart) && tx.date.isBefore(nextMonthStart);
      final inPreviousMonth = !tx.date.isBefore(previousMonthStart) &&
          tx.date.isBefore(monthStart);

      if (inCurrentMonth) {
        currentExpense += tx.amountCents;
        transactionCountThisMonth += 1;
        totals.update(
          tx.category,
          (value) => value + tx.amountCents,
          ifAbsent: () => tx.amountCents,
        );
      } else if (inPreviousMonth) {
        previousExpense += tx.amountCents;
      }
    }

    final categoryTotals = totals.entries
        .map(
          (entry) => CategoryTotal(
            category: entry.key,
            amountCents: entry.value,
            share: currentExpense == 0 ? 0.0 : entry.value / currentExpense,
          ),
        )
        .toList()
      ..sort((a, b) {
        final byAmount = b.amountCents.compareTo(a.amountCents);
        if (byAmount != 0) return byAmount;
        return a.category.index.compareTo(b.category.index);
      });

    final top = categoryTotals.isEmpty ? null : categoryTotals.first;

    return InsightsSummary(
      month: monthStart,
      previousMonth: previousMonthStart,
      currentMonthExpenseCents: currentExpense,
      previousMonthExpenseCents: previousExpense,
      changePercent: previousExpense > 0
          ? ((currentExpense - previousExpense) / previousExpense) * 100
          : null,
      topCategory: top?.category,
      topCategoryCents: top?.amountCents ?? 0,
      topCategoryShare: top?.share ?? 0.0,
      categoryTotals: categoryTotals,
      transactionCountThisMonth: transactionCountThisMonth,
      hasData: all.isNotEmpty,
    );
  }

  static BudgetStatus budgetStatus(
    List<TransactionRecord> all,
    DateTime now, {
    required int? monthlyLimitCents,
  }) {
    final monthStart = DateTime(now.year, now.month);
    final nextMonthStart = DateTime(now.year, now.month + 1);
    var spent = 0;

    for (final tx in all) {
      if (tx.type != TransactionType.expense) continue;
      if (!tx.date.isBefore(monthStart) && tx.date.isBefore(nextMonthStart)) {
        spent += tx.amountCents;
      }
    }

    return BudgetStatus(
      limitCents: (monthlyLimitCents != null && monthlyLimitCents > 0)
          ? monthlyLimitCents
          : 0,
      spentCents: spent,
    );
  }

  static List<TransactionRecord> filter(
    List<TransactionRecord> all, {
    SpendCategory? category,
    TransactionType? type,
    DateTime? from,
    DateTime? to,
    String? query,
  }) {
    final fromDate = from == null ? null : dateOnly(from);
    final toDate = to == null ? null : dateOnly(to);
    final normalizedQuery = query?.trim().toLowerCase();

    final result = all.where((tx) {
      if (category != null && tx.category != category) return false;
      if (type != null && tx.type != type) return false;
      if (fromDate != null && tx.date.isBefore(fromDate)) return false;
      if (toDate != null && tx.date.isAfter(toDate)) return false;
      if (normalizedQuery != null && normalizedQuery.isNotEmpty) {
        final inDescription =
            tx.description.toLowerCase().contains(normalizedQuery);
        final inCategory = tx.category.id.contains(normalizedQuery);
        if (!inDescription && !inCategory) return false;
      }
      return true;
    }).toList();

    result.sort(compareNewestFirst);
    return result;
  }

  static int totalForType(
    List<TransactionRecord> all,
    TransactionType type, {
    SpendCategory? category,
    DateTime? from,
    DateTime? to,
    String? query,
  }) {
    final filtered = filter(
      all,
      category: category,
      type: type,
      from: from,
      to: to,
      query: query,
    );
    return filtered.fold<int>(0, (total, tx) => total + tx.amountCents);
  }

  static List<TransactionRecord> sortNewestFirst(
    List<TransactionRecord> all,
  ) {
    final copy = List<TransactionRecord>.of(all);
    copy.sort(compareNewestFirst);
    return copy;
  }

  static int compareNewestFirst(TransactionRecord a, TransactionRecord b) {
    final byDate = b.date.compareTo(a.date);
    if (byDate != 0) return byDate;
    final byCreatedAt = b.createdAt.compareTo(a.createdAt);
    if (byCreatedAt != 0) return byCreatedAt;
    return (b.id ?? 0).compareTo(a.id ?? 0);
  }
}
