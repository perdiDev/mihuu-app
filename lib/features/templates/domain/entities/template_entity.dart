import '../../../transactions/domain/entities/category_entity.dart';

class TransactionTemplateEntity {
  const TransactionTemplateEntity({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.cardId,
    required this.iconKey,
    this.note,
    required this.createdAt,
  });

  final int id;
  final String title;
  final int amount;
  final TransactionKind type;
  final int categoryId;
  final int cardId;
  final String iconKey;
  final String? note;
  final DateTime createdAt;
}
