import 'category_entity.dart';
import 'transaction_entity.dart';

/// Sort order for transaction history lists.
enum TransactionSort {
  newest,
  oldest,
  highestAmount,
  lowestAmount,
}

/// Pure Dart filter criteria for searching transaction history.
class TransactionFilter {
  const TransactionFilter({
    this.query = '',
    this.type,
    this.categoryIds = const {},
    this.cardId,
    this.startDate,
    this.endDate,
    this.minAmount,
    this.maxAmount,
    this.sort = TransactionSort.newest,
  });

  final String query;
  final TransactionKind? type;
  final Set<int> categoryIds;
  final int? cardId;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? minAmount;
  final int? maxAmount;
  final TransactionSort sort;

  static const empty = TransactionFilter();

  bool get hasDateRange => startDate != null || endDate != null;

  bool get isEmpty =>
      query.trim().isEmpty &&
      type == null &&
      categoryIds.isEmpty &&
      cardId == null &&
      startDate == null &&
      endDate == null &&
      minAmount == null &&
      maxAmount == null &&
      sort == TransactionSort.newest;

  int get activeFilterCount {
    var count = 0;
    if (type != null) count++;
    if (categoryIds.isNotEmpty) count++;
    if (cardId != null) count++;
    if (hasDateRange) count++;
    if (minAmount != null || maxAmount != null) count++;
    if (sort != TransactionSort.newest) count++;
    return count;
  }

  TransactionFilter copyWith({
    String? query,
    TransactionKind? type,
    bool clearType = false,
    Set<int>? categoryIds,
    bool clearCategoryIds = false,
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
    TransactionSort? sort,
    bool clearSort = false,
  }) {
    return TransactionFilter(
      query: query ?? this.query,
      type: clearType ? null : (type ?? this.type),
      categoryIds:
          clearCategoryIds ? const {} : (categoryIds ?? this.categoryIds),
      cardId: clearCardId ? null : (cardId ?? this.cardId),
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      minAmount: clearMinAmount ? null : (minAmount ?? this.minAmount),
      maxAmount: clearMaxAmount ? null : (maxAmount ?? this.maxAmount),
      sort: clearSort ? TransactionSort.newest : (sort ?? this.sort),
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
    if (categoryIds.isNotEmpty && !categoryIds.contains(tx.categoryId)) {
      return false;
    }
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
    final result = transactions.where(matches).toList();
    switch (sort) {
      case TransactionSort.newest:
        result.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
      case TransactionSort.oldest:
        result.sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
      case TransactionSort.highestAmount:
        result.sort((a, b) {
          final byAmount = b.amount.compareTo(a.amount);
          return byAmount != 0 ? byAmount : b.occurredAt.compareTo(a.occurredAt);
        });
      case TransactionSort.lowestAmount:
        result.sort((a, b) {
          final byAmount = a.amount.compareTo(b.amount);
          return byAmount != 0 ? byAmount : b.occurredAt.compareTo(a.occurredAt);
        });
    }
    return result;
  }
}
