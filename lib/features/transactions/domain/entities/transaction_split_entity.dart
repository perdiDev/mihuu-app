class TransactionSplitEntity {
  const TransactionSplitEntity({
    this.id,
    required this.categoryId,
    required this.amount,
    this.note,
    this.categoryName,
    this.categoryIconKey,
    this.categoryColorHex,
  });

  final int? id;
  final int categoryId;
  final int amount;
  final String? note;
  final String? categoryName;
  final String? categoryIconKey;
  final int? categoryColorHex;

  TransactionSplitEntity copyWith({
    int? id,
    int? categoryId,
    int? amount,
    String? note,
    String? categoryName,
    String? categoryIconKey,
    int? categoryColorHex,
  }) {
    return TransactionSplitEntity(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      categoryName: categoryName ?? this.categoryName,
      categoryIconKey: categoryIconKey ?? this.categoryIconKey,
      categoryColorHex: categoryColorHex ?? this.categoryColorHex,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TransactionSplitEntity &&
        other.id == id &&
        other.categoryId == categoryId &&
        other.amount == amount &&
        other.note == note &&
        other.categoryName == categoryName &&
        other.categoryIconKey == categoryIconKey &&
        other.categoryColorHex == categoryColorHex;
  }

  @override
  int get hashCode => Object.hash(
        id,
        categoryId,
        amount,
        note,
        categoryName,
        categoryIconKey,
        categoryColorHex,
      );
}
