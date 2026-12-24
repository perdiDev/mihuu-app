import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../domain/entities/template_entity.dart';

class TemplatesRepository {
  const TemplatesRepository(this._db);
  final AppDatabase _db;

  Stream<List<TransactionTemplateEntity>> watchAll() {
    final q = _db.select(_db.transactionTemplates)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return q.watch().map((rows) => rows.map(_map).toList());
  }

  Future<int> save({
    required String title,
    required int amount,
    required TransactionKind type,
    required int categoryId,
    required int cardId,
    required String iconKey,
    String? note,
  }) {
    final dbType = type == TransactionKind.income
        ? TransactionType.income
        : TransactionType.expense;
    final normalizedNote = note?.trim();
    return _db.into(_db.transactionTemplates).insert(
          TransactionTemplatesCompanion.insert(
            title: title.trim(),
            amount: amount,
            type: dbType,
            categoryId: categoryId,
            cardId: cardId,
            iconKey: iconKey,
            note: Value(
              normalizedNote == null || normalizedNote.isEmpty
                  ? null
                  : normalizedNote,
            ),
          ),
        );
  }

  Future<void> delete(int id) async {
    await (_db.delete(_db.transactionTemplates)..where((t) => t.id.equals(id)))
        .go();
  }

  /// Inserts a real transaction immediately from a 1-tap template.
  Future<int> applyTemplate(TransactionTemplateEntity template) {
    final dbType = template.type == TransactionKind.income
        ? TransactionType.income
        : TransactionType.expense;
    return _db.into(_db.transactions).insert(
          TransactionsCompanion.insert(
            title: template.title,
            amount: template.amount,
            type: dbType,
            categoryId: template.categoryId,
            cardId: template.cardId,
            occurredAt: DateTime.now(),
            note: Value(template.note),
          ),
        );
  }

  TransactionTemplateEntity _map(TransactionTemplate t) {
    return TransactionTemplateEntity(
      id: t.id,
      title: t.title,
      amount: t.amount,
      type: t.type == TransactionType.income
          ? TransactionKind.income
          : TransactionKind.expense,
      categoryId: t.categoryId,
      cardId: t.cardId,
      iconKey: t.iconKey,
      note: t.note,
      createdAt: t.createdAt,
    );
  }
}
