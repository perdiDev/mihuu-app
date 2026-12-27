import 'package:freezed_annotation/freezed_annotation.dart';

import 'category_entity.dart';
import 'transaction_nature.dart';
import 'transaction_split_entity.dart';

export 'transaction_nature.dart';

part 'transaction_entity.freezed.dart';

@freezed
abstract class TransactionEntity with _$TransactionEntity {
  const factory TransactionEntity({
    required int id,
    required String title,
    required int amount,
    required TransactionKind type,
    @Default(TransactionNature.regular) TransactionNature nature,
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
  bool get isTransfer => nature.isTransferMovement;

  bool get isTransferFee => nature == TransactionNature.transferFee;

  bool get isPaylaterPayment => nature == TransactionNature.paylaterPayment;

  bool get isPaylaterInterest => nature == TransactionNature.paylaterInterest;

  bool get isPaylaterLateFee => nature == TransactionNature.paylaterLateFee;

  bool get isSystemLocked => nature.isSystemLocked;
}
