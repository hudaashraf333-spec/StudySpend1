import 'spend_category.dart';
import 'transaction_type.dart';

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

String isoDate(DateTime value) {
  final date = dateOnly(value);
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

class TransactionRecord {
  TransactionRecord({
    this.id,
    required this.amountCents,
    required this.type,
    required this.category,
    required this.date,
    required this.description,
    required this.createdAt,
  }) : assert(amountCents > 0, 'A transaction amount must be positive.');

  final int? id;
  final int amountCents;
  final TransactionType type;
  final SpendCategory category;
  final DateTime date;
  final String description;
  final DateTime createdAt;

  double get amount => amountCents / 100;

  TransactionRecord copyWith({
    int? id,
    int? amountCents,
    TransactionType? type,
    SpendCategory? category,
    DateTime? date,
    String? description,
    DateTime? createdAt,
  }) {
    return TransactionRecord(
      id: id ?? this.id,
      amountCents: amountCents ?? this.amountCents,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap({bool includeId = true}) {
    return <String, Object?>{
      if (includeId && id != null) 'id': id,
      'amount_cents': amountCents,
      'type': type.id,
      'category': category.id,
      'date': isoDate(date),
      'description': description,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory TransactionRecord.fromMap(Map<String, Object?> map) {
    final rawDate = map['date'] as String? ?? '';
    final rawCreatedAt = map['created_at'];
    final createdAt = rawCreatedAt is int
        ? DateTime.fromMillisecondsSinceEpoch(rawCreatedAt)
        : DateTime.now();

    return TransactionRecord(
      id: map['id'] as int?,
      amountCents: (map['amount_cents'] as num?)?.toInt() ?? 0,
      type: TransactionType.tryParse(map['type']) ?? TransactionType.expense,
      category: SpendCategory.tryParse(map['category']) ?? SpendCategory.other,
      date: dateOnly(DateTime.tryParse(rawDate) ?? DateTime.now()),
      description: map['description'] as String? ?? '',
      createdAt: createdAt,
    );
  }
}
