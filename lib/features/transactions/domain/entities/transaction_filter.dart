import 'category_entity.dart';
import 'transaction_entity.dart';

/// Pure Dart filter criteria for searching transaction history.
class TransactionFilter {
  const TransactionFilter({
    this.query = '',
    this.type,
    this.categoryId,
    this.cardId,
    this.startDate,
    this.endDate,
    this.minAmount,
    this.maxAmount,
  });

  final String query;
  final TransactionKind? type;
  final int? categoryId;
  final int? cardId;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? minAmount;
  final int? maxAmount;

  static const empty = TransactionFilter();

  bool get hasDateRange => startDate != null || endDate != null;

  bool get isEmpty =>
      query.trim().isEmpty &&
      type == null &&
      categoryId == null &&
      cardId == null &&
      startDate == null &&
      endDate == null &&
      minAmount == null &&
      maxAmount == null;

  int get activeFilterCount {
    var count = 0;
    if (type != null) count++;
    if (categoryId != null) count++;
    if (cardId != null) count++;
    if (hasDateRange) count++;
    if (minAmount != null || maxAmount != null) count++;
    return count;
  }

  TransactionFilter copyWith({
    String? query,
    TransactionKind? type,
    bool clearType = false,
    int? categoryId,
    bool clearCategoryId = false,
    int? cardId,
    bool clearCardId = false,
    DateTime? startDate,
    bool clearStartDate = false,
    DateTime? endDate,
    bool clearEndDate = false,
    int? minAmount,
    bool clearMinAmount = false,
    int? maxAmount,
    bool clearMaxAmount = false,
  }) {
    return TransactionFilter(
      query: query ?? this.query,
      type: clearType ? null : (type ?? this.type),
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
      cardId: clearCardId ? null : (cardId ?? this.cardId),
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      minAmount: clearMinAmount ? null : (minAmount ?? this.minAmount),
      maxAmount: clearMaxAmount ? null : (maxAmount ?? this.maxAmount),
    );
  }

  bool matches(TransactionEntity tx) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isNotEmpty) {
      final haystacks = <String?>[
        tx.title,
        tx.note,
        tx.tag,
        tx.categoryName,
        tx.cardName,
      ];
      final found = haystacks.any(
        (value) => value != null && value.toLowerCase().contains(normalizedQuery),
      );
      if (!found) return false;
    }

    if (type != null && tx.type != type) return false;
    if (categoryId != null && tx.categoryId != categoryId) return false;
    if (cardId != null && tx.cardId != cardId) return false;

    final txLocalDay = DateTime(
      tx.occurredAt.year,
      tx.occurredAt.month,
      tx.occurredAt.day,
    );
    if (startDate != null) {
      final startDay = DateTime(
        startDate!.year,
        startDate!.month,
        startDate!.day,
      );
      if (txLocalDay.isBefore(startDay)) return false;
    }
    if (endDate != null) {
      final endDay = DateTime(endDate!.year, endDate!.month, endDate!.day);
      if (txLocalDay.isAfter(endDay)) return false;
    }

    if (minAmount != null && tx.amount < minAmount!) return false;
    if (maxAmount != null && tx.amount > maxAmount!) return false;

    return true;
  }

  List<TransactionEntity> apply(List<TransactionEntity> transactions) {
    if (isEmpty) return transactions;
    return transactions.where(matches).toList();
  }
}
