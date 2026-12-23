import 'package:freezed_annotation/freezed_annotation.dart';

import 'category_entity.dart';

part 'transaction_entity.freezed.dart';

@freezed
abstract class TransactionEntity with _$TransactionEntity {
  const factory TransactionEntity({
    required int id,
    required String title,
    required int amount,
    required TransactionKind type,
    required int categoryId,
    required DateTime occurredAt,
    String? note,
    required DateTime createdAt,
    String? categoryName,
    String? categoryIconKey,
    int? categoryColorHex,
  }) = _TransactionEntity;
}
