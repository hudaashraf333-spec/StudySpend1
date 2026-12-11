enum TransactionType {
  expense('expense'),
  income('income');

  const TransactionType(this.id);

  final String id;

  static TransactionType? tryParse(Object? value) {
    if (value is TransactionType) return value;
    if (value is! String) return null;
    final normalized = value.trim().toLowerCase();
    switch (normalized) {
      case 'expense':
      case 'مصروف':
      case 'مصاريف':
      case 'صرفت':
        return TransactionType.expense;
      case 'income':
      case 'دخل':
      case 'إيراد':
      case 'ايراد':
        return TransactionType.income;
      default:
        return null;
    }
  }
}
