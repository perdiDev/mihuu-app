import 'package:freezed_annotation/freezed_annotation.dart';

import 'category_entity.dart';
import 'transaction_split_entity.dart';

part 'transaction_entity.freezed.dart';

@freezed
abstract class TransactionEntity with _$TransactionEntity {
  const factory TransactionEntity({
    required int id,
    required String title,
    required int amount,
    required TransactionKind type,
    required int categoryId,
    required int cardId,
    required DateTime occurredAt,
    String? note,
    String? tag,
    String? transferGroupId,
    String? imagePath,
    String? mood,
    @Default(false) bool isWorthIt,
    @Default(false) bool isPinned,
    String? postPurchaseRating,
    DateTime? deletedAt,
    required DateTime createdAt,
    String? categoryName,
    String? categoryIconKey,
    int? categoryColorHex,
    String? cardName,
    String? cardIconKey,
    int? cardColorHex,
    @Default(<TransactionSplitEntity>[]) List<TransactionSplitEntity> splits,
  }) = _TransactionEntity;
}

extension TransactionEntityX on TransactionEntity {
  bool get isTransfer {
    final groupId = transferGroupId;
    if (groupId != null && groupId.isNotEmpty) return true;
    final rawTag = tag;
    if (rawTag == null || rawTag.isEmpty) return false;
    return rawTag.toLowerCase().split(RegExp(r'\s+')).contains('#transfer');
  }

  bool get isPaylaterPayment {
    final rawTag = tag;
    if (rawTag == null || rawTag.isEmpty) return false;
    return rawTag
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .contains('#paylater_payment');
  }

  bool get isPaylaterLateFee {
    final rawTag = tag;
    if (rawTag == null || rawTag.isEmpty) return false;
    return rawTag
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .contains('#denda_paylater');
  }
}
