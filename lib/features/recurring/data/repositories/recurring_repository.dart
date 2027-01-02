import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/usecases/save_transaction_usecase.dart';
import '../../domain/entities/recurring_entity.dart';

class RecurringRepository {
  const RecurringRepository(this._db, {this._saveTransaction});

  final AppDatabase _db;
  final SaveTransactionUseCase? _saveTransaction;

  Stream<List<RecurringTransactionEntity>> watchAll() {
    final q = _db.select(_db.recurringTransactions)
      ..orderBy([
        (r) => OrderingTerm.desc(r.isActive),
        (r) => OrderingTerm.asc(r.nextDueDate),
      ]);
    return q.watch().map((rows) => rows.map(_map).toList());
  }

  Future<int> save({
    int? id,
    required String title,
    required int amount,
    required TransactionKind type,
    required int categoryId,
    required int cardId,
    required RecurringPeriod frequency,
    required DateTime nextDueDate,
    String? note,
  }) async {
    final dbType = type == TransactionKind.income
        ? TransactionType.income
        : TransactionType.expense;
    final dbFreq = switch (frequency) {
      RecurringPeriod.daily => RecurringFrequency.daily,
      RecurringPeriod.weekly => RecurringFrequency.weekly,
      RecurringPeriod.monthly => RecurringFrequency.monthly,
      RecurringPeriod.yearly => RecurringFrequency.yearly,
    };
    final normalizedNote = note?.trim();
    final noteVal = (normalizedNote == null || normalizedNote.isEmpty)
        ? null
        : normalizedNote;

    if (id != null) {
      await (_db.update(_db.recurringTransactions)
            ..where((r) => r.id.equals(id)))
          .write(
        RecurringTransactionsCompanion(
          title: Value(title.trim()),
          amount: Value(amount),
          type: Value(dbType),
          categoryId: Value(categoryId),
          cardId: Value(cardId),
          frequency: Value(dbFreq),
          nextDueDate: Value(nextDueDate),
          note: Value(noteVal),
        ),
      );
      return id;
    }

    return _db.into(_db.recurringTransactions).insert(
          RecurringTransactionsCompanion.insert(
            title: title.trim(),
            amount: amount,
            type: dbType,
            categoryId: categoryId,
            cardId: cardId,
            frequency: dbFreq,
            nextDueDate: nextDueDate,
            note: Value(noteVal),
          ),
        );
  }

  Future<void> toggleActive(int id, bool isActive) async {
    await _db.transaction(() async {
      if (isActive) {
        final existing = await (_db.select(_db.recurringTransactions)
              ..where((r) => r.id.equals(id)))
            .getSingleOrNull();
        if (existing != null) {
          final now = DateTime.now();
          final todayStart = DateTime(now.year, now.month, now.day);
          var nextDue = existing.nextDueDate;
          if (nextDue.isBefore(todayStart)) {
            final period = _fromDbFreq(existing.frequency);
            final anchorDay = nextDue.day;
            var guard = 0;
            while (nextDue.isBefore(todayStart) && guard < 400) {
              nextDue = RecurringTransactionEntity.advanceDate(
                nextDue,
                period,
                anchorDay: anchorDay,
              );
              guard++;
            }
          }
          await (_db.update(_db.recurringTransactions)
                ..where((r) => r.id.equals(id)))
              .write(
            RecurringTransactionsCompanion(
              isActive: const Value(true),
              nextDueDate: Value(nextDue),
            ),
          );
          return;
        }
      }
      await (_db.update(_db.recurringTransactions)
            ..where((r) => r.id.equals(id)))
          .write(RecurringTransactionsCompanion(isActive: Value(isActive)));
    });
  }

  Future<void> delete(int id) async {
    await (_db.delete(_db.recurringTransactions)..where((r) => r.id.equals(id)))
        .go();
  }

  /// Creates actual transactions for all active due recurring items (up to [now]).
  /// Returns the number of generated transactions.
  Future<int> processDueItems({DateTime? now}) async {
    final current = now ?? DateTime.now();
    final endOfToday = DateTime(current.year, current.month, current.day, 23, 59, 59);
    var createdCount = 0;

    await _db.transaction(() async {
      final dueItems = await (_db.select(_db.recurringTransactions)
            ..where(
              (r) =>
                  r.isActive.equals(true) &
                  r.nextDueDate.isSmallerOrEqualValue(endOfToday),
            ))
          .get();

      for (final item in dueItems) {
        final period = _fromDbFreq(item.frequency);
        final kind = item.type == TransactionType.income
            ? TransactionKind.income
            : TransactionKind.expense;
        final anchorDay = item.nextDueDate.day;
        var due = item.nextDueDate;
        var guard = 0;
        while (!due.isAfter(endOfToday) && guard < 12) {
          final note = item.note ?? 'Otomatis dari transaksi berulang';
          if (_saveTransaction != null) {
            await _saveTransaction.call(
              title: item.title,
              amount: item.amount,
              type: kind,
              categoryId: item.categoryId,
              cardId: item.cardId,
              occurredAt: due,
              note: note,
            );
          } else {
            await _db.into(_db.transactions).insert(
                  TransactionsCompanion.insert(
                    title: item.title,
                    amount: item.amount,
                    type: item.type,
                    categoryId: item.categoryId,
                    cardId: item.cardId,
                    occurredAt: due,
                    note: Value(note),
                  ),
                );
          }
          createdCount++;
          due = RecurringTransactionEntity.advanceDate(
            due,
            period,
            anchorDay: anchorDay,
          );
          guard++;
        }
        await (_db.update(_db.recurringTransactions)
              ..where((r) => r.id.equals(item.id)))
            .write(
          RecurringTransactionsCompanion(
            nextDueDate: Value(due),
            lastRunDate: Value(current.toUtc()),
          ),
        );
      }
    });
    return createdCount;
  }

  RecurringTransactionEntity _map(RecurringTransaction r) {
    return RecurringTransactionEntity(
      id: r.id,
      title: r.title,
      amount: r.amount,
      type: r.type == TransactionType.income
          ? TransactionKind.income
          : TransactionKind.expense,
      categoryId: r.categoryId,
      cardId: r.cardId,
      frequency: _fromDbFreq(r.frequency),
      nextDueDate: r.nextDueDate,
      lastRunDate: r.lastRunDate,
      isActive: r.isActive,
      note: r.note,
      createdAt: r.createdAt,
    );
  }

  RecurringPeriod _fromDbFreq(RecurringFrequency f) {
    return switch (f) {
      RecurringFrequency.daily => RecurringPeriod.daily,
      RecurringFrequency.weekly => RecurringPeriod.weekly,
      RecurringFrequency.monthly => RecurringPeriod.monthly,
      RecurringFrequency.yearly => RecurringPeriod.yearly,
    };
  }
}
