import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/transaction_nature.dart';

class TransactionSplitWithCategoryRow {
  const TransactionSplitWithCategoryRow({
    required this.split,
    required this.category,
  });

  final TransactionSplit split;
  final Category category;
}

class TransactionWithCategoryRow {
  const TransactionWithCategoryRow({
    required this.transaction,
    required this.category,
    required this.card,
    this.splits = const [],
  });

  final Transaction transaction;
  final Category category;
  final Card card;
  final List<TransactionSplitWithCategoryRow> splits;
}

class TransactionLocalDataSource {
  const TransactionLocalDataSource(this._db);

  final AppDatabase _db;

  Stream<List<TransactionWithCategoryRow>> watchTransactionsByMonth({
    required int year,
    required int month,
  }) {
    final start = DateTime(year, month);
    final nextMonthStart = DateTime(year, month + 1);
    return watchTransactionsInRange(start: start, end: nextMonthStart);
  }

  Stream<List<TransactionWithCategoryRow>> watchTransactionsInRange({
    required DateTime start,
    required DateTime end,
  }) {
    final query = _db.select(_db.transactions).join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.transactions.categoryId),
      ),
      innerJoin(
        _db.cards,
        _db.cards.id.equalsExp(_db.transactions.cardId),
      ),
    ])
      ..where(
        _db.transactions.deletedAt.isNull() &
            _db.transactions.occurredAt.isBiggerOrEqualValue(start) &
            _db.transactions.occurredAt.isSmallerThanValue(end),
      )
      ..orderBy([
        OrderingTerm.desc(_db.transactions.occurredAt),
        OrderingTerm.desc(_db.transactions.id),
      ]);

    return _watchJoinedWithSplits(query);
  }

  Stream<List<TransactionWithCategoryRow>> watchTrashTransactions() {
    final query = _db.select(_db.transactions).join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.transactions.categoryId),
      ),
      innerJoin(
        _db.cards,
        _db.cards.id.equalsExp(_db.transactions.cardId),
      ),
    ])
      ..where(_db.transactions.deletedAt.isNotNull())
      ..orderBy([
        OrderingTerm.desc(_db.transactions.deletedAt),
        OrderingTerm.desc(_db.transactions.id),
      ]);

    return _watchJoinedWithSplits(query);
  }

  Stream<List<TransactionWithCategoryRow>> _watchJoinedWithSplits(
    JoinedSelectStatement<HasResultSet, dynamic> query,
  ) {
    return query.watch().asyncMap((rows) async {
      final txIds = rows.map((r) => r.readTable(_db.transactions).id).toList();
      final splitsByTx = <int, List<TransactionSplitWithCategoryRow>>{};

      if (txIds.isNotEmpty) {
        final splitQuery = _db.select(_db.transactionSplits).join([
          innerJoin(
            _db.categories,
            _db.categories.id.equalsExp(_db.transactionSplits.categoryId),
          ),
        ])
          ..where(_db.transactionSplits.transactionId.isIn(txIds))
          ..orderBy([OrderingTerm.asc(_db.transactionSplits.id)]);

        final splitRows = await splitQuery.get();
        for (final splitRow in splitRows) {
          final split = splitRow.readTable(_db.transactionSplits);
          final cat = splitRow.readTable(_db.categories);
          splitsByTx.putIfAbsent(split.transactionId, () => []).add(
                TransactionSplitWithCategoryRow(split: split, category: cat),
              );
        }
      }

      return rows
          .map(
            (row) {
              final tx = row.readTable(_db.transactions);
              return TransactionWithCategoryRow(
                transaction: tx,
                category: row.readTable(_db.categories),
                card: row.readTable(_db.cards),
                splits: splitsByTx[tx.id] ?? const [],
              );
            },
          )
          .toList();
    });
  }

  Stream<List<Category>> watchCategoriesByType(TransactionType type) {
    final query = _db.select(_db.categories)
      ..where((c) => c.type.equalsValue(type))
      ..orderBy([(c) => OrderingTerm.asc(c.id)]);
    return query.watch();
  }

  Future<int> insertTransaction({
    required String title,
    required int amount,
    required TransactionType type,
    required int categoryId,
    required int cardId,
    required DateTime occurredAt,
    String? note,
    String? tag,
    String? imagePath,
    String? mood,
    bool isWorthIt = false,
    List<({int categoryId, int amount, String? note})> splits = const [],
    List<({
      int billingYear,
      int billingMonth,
      int amount,
      int principalAmount,
      int interestFeeAmount,
      String entryType,
      int? installmentIndex,
      int? installmentTotal,
    })>? paylaterEntries,
  }) {
    return _db.transaction(() async {
      final now = DateTime.now().toUtc();
      final txId = await _db.into(_db.transactions).insert(
            TransactionsCompanion.insert(
              title: title,
              amount: amount,
              type: type,
              categoryId: categoryId,
              cardId: cardId,
              occurredAt: occurredAt,
              note: Value(note),
              tag: Value(tag),
              imagePath: Value(imagePath),
              mood: Value(mood),
              isWorthIt: Value(isWorthIt),
            ),
          );
      if (splits.isNotEmpty) {
        await _db.batch((b) {
          b.insertAll(
            _db.transactionSplits,
            splits
                .map(
                  (s) => TransactionSplitsCompanion.insert(
                    transactionId: txId,
                    categoryId: s.categoryId,
                    amount: s.amount,
                    note: Value(s.note),
                  ),
                )
                .toList(),
          );
        });
      }
      if (paylaterEntries != null && paylaterEntries.isNotEmpty) {
        await _db.batch((b) {
          b.insertAll(
            _db.paylaterEntries,
            paylaterEntries
                .where((e) => e.amount > 0)
                .map(
                  (e) => PaylaterEntriesCompanion.insert(
                    cardId: cardId,
                    transactionId: Value(txId),
                    entryType: e.entryType,
                    amount: e.amount,
                    principalAmount: Value(e.principalAmount),
                    interestFeeAmount: Value(e.interestFeeAmount),
                    billingYear: e.billingYear,
                    billingMonth: e.billingMonth,
                    installmentIndex: Value(e.installmentIndex),
                    installmentTotal: Value(e.installmentTotal),
                    title: title,
                    note: Value(note),
                    createdAt: Value(now),
                    updatedAt: Value(now),
                  ),
                )
                .toList(),
          );
        });
      }
      return txId;
    });
  }

  Future<int> updateTransaction({
    required int id,
    required String title,
    required int amount,
    required TransactionType type,
    required int categoryId,
    required int cardId,
    required DateTime occurredAt,
    String? note,
    String? tag,
    String? imagePath,
    String? mood,
    bool? isWorthIt,
    List<({int categoryId, int amount, String? note})> splits = const [],
    List<({
      int billingYear,
      int billingMonth,
      int amount,
      int principalAmount,
      int interestFeeAmount,
      String entryType,
      int? installmentIndex,
      int? installmentTotal,
    })>? paylaterEntries,
    bool clearPaylaterEntries = false,
  }) {
    return _db.transaction(() async {
      final existingBeforeUpdate = await (_db.select(_db.transactions)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (existingBeforeUpdate == null) return 0;

      if (existingBeforeUpdate.nature.isSystemLocked) {
        throw StateError('paylater_payment_locked');
      }

      final existingGroupId = existingBeforeUpdate.transferGroupId;
      final isTransferLeg =
          existingBeforeUpdate.nature == TransactionNature.walletTransfer;
      final query = _db.update(_db.transactions)..where((t) => t.id.equals(id));
      final updatedCount = await query.write(
        TransactionsCompanion(
          title: Value(title),
          amount: Value(amount),
          type: Value(isTransferLeg ? existingBeforeUpdate.type : type),
          categoryId: Value(categoryId),
          cardId: Value(isTransferLeg ? existingBeforeUpdate.cardId : cardId),
          occurredAt: Value(occurredAt),
          note: Value(note),
          tag: Value(tag),
          imagePath: Value(imagePath),
          mood: Value(mood),
          isWorthIt: isWorthIt == null ? const Value.absent() : Value(isWorthIt),
        ),
      );
      if (updatedCount > 0) {
        if (existingGroupId != null && existingGroupId.isNotEmpty) {
          await (_db.update(_db.transactions)
                ..where(
                  (t) =>
                      t.transferGroupId.equals(existingGroupId) &
                      t.id.equals(id).not(),
                ))
              .write(
            TransactionsCompanion(
              amount: Value(amount),
              occurredAt: Value(occurredAt),
            ),
          );
        }

        await (_db.delete(_db.transactionSplits)
              ..where((s) => s.transactionId.equals(id)))
            .go();
        if (splits.isNotEmpty) {
          await _db.batch((b) {
            b.insertAll(
              _db.transactionSplits,
              splits
                  .map(
                    (s) => TransactionSplitsCompanion.insert(
                      transactionId: id,
                      categoryId: s.categoryId,
                      amount: s.amount,
                      note: Value(s.note),
                    ),
                  )
                  .toList(),
            );
          });
        }
        if (paylaterEntries != null || clearPaylaterEntries) {
          await (_db.delete(_db.paylaterEntries)
                ..where((e) => e.transactionId.equals(id)))
              .go();
          if (paylaterEntries != null && paylaterEntries.isNotEmpty) {
            final now = DateTime.now().toUtc();
            await _db.batch((b) {
              b.insertAll(
                _db.paylaterEntries,
                paylaterEntries
                    .where((e) => e.amount > 0)
                    .map(
                      (e) => PaylaterEntriesCompanion.insert(
                        cardId: cardId,
                        transactionId: Value(id),
                        entryType: e.entryType,
                        amount: e.amount,
                        principalAmount: Value(e.principalAmount),
                        interestFeeAmount: Value(e.interestFeeAmount),
                        billingYear: e.billingYear,
                        billingMonth: e.billingMonth,
                        installmentIndex: Value(e.installmentIndex),
                        installmentTotal: Value(e.installmentTotal),
                        title: title,
                        note: Value(note),
                        createdAt: Value(now),
                        updatedAt: Value(now),
                      ),
                    )
                    .toList(),
              );
            });
          }
        }
      }
      return updatedCount;
    });
  }

  Future<int> setTransactionWorthIt(int id, {required bool isWorthIt}) {
    final query = _db.update(_db.transactions)..where((t) => t.id.equals(id));
    return query.write(
      TransactionsCompanion(isWorthIt: Value(isWorthIt)),
    );
  }

  Future<int> setTransactionPinned(int id, {required bool isPinned}) {
    final query = _db.update(_db.transactions)..where((t) => t.id.equals(id));
    return query.write(
      TransactionsCompanion(isPinned: Value(isPinned)),
    );
  }

  Future<int> countPinnedTransactions() async {
    final rows = await (_db.select(_db.transactions)
          ..where((t) => t.deletedAt.isNull() & t.isPinned.equals(true)))
        .get();
    return rows.length;
  }

  Future<int> setPostPurchaseRating(int id, {required String rating}) {
    final query = _db.update(_db.transactions)..where((t) => t.id.equals(id));
    return query.write(
      TransactionsCompanion(postPurchaseRating: Value(rating)),
    );
  }

  Future<String> insertWalletTransfer({
    required int fromCardId,
    required int toCardId,
    required int amount,
    required int expenseCategoryId,
    required int incomeCategoryId,
    required DateTime occurredAt,
    required String outgoingTitle,
    required String incomingTitle,
    String? outgoingNote,
    String? incomingNote,
    int adminFee = 0,
    int? adminFeeCategoryId,
    String? adminFeeTitle,
    String? adminFeeNote,
  }) {
    final occurredAtUtc = occurredAt.toUtc();
    final transferGroupId =
        'tr_${DateTime.now().toUtc().microsecondsSinceEpoch}_${fromCardId}_$toCardId';

    return _db.transaction(() async {
      await _db.into(_db.transactions).insert(
            TransactionsCompanion.insert(
              title: outgoingTitle,
              amount: amount,
              type: TransactionType.expense,
              categoryId: expenseCategoryId,
              cardId: fromCardId,
              occurredAt: occurredAtUtc,
              note: Value(outgoingNote),
              nature: const Value(TransactionNature.walletTransfer),
              transferGroupId: Value(transferGroupId),
            ),
          );

      await _db.into(_db.transactions).insert(
            TransactionsCompanion.insert(
              title: incomingTitle,
              amount: amount,
              type: TransactionType.income,
              categoryId: incomeCategoryId,
              cardId: toCardId,
              occurredAt: occurredAtUtc,
              note: Value(incomingNote),
              nature: const Value(TransactionNature.walletTransfer),
              transferGroupId: Value(transferGroupId),
            ),
          );

      if (adminFee > 0 && adminFeeCategoryId != null) {
        await _db.into(_db.transactions).insert(
              TransactionsCompanion.insert(
                title: adminFeeTitle ?? 'Biaya Admin Transfer',
                amount: adminFee,
                type: TransactionType.expense,
                categoryId: adminFeeCategoryId,
                cardId: fromCardId,
                occurredAt: occurredAtUtc,
                note: Value(adminFeeNote),
                nature: const Value(TransactionNature.transferFee),
                transferGroupId: const Value(null),
                parentTransferGroupId: Value(transferGroupId),
              ),
            );
      }

      return transferGroupId;
    });
  }

  Future<({
    Transaction outgoing,
    Transaction incoming,
    Transaction? adminFee,
  })?> getWalletTransferByGroupId(String transferGroupId) async {
    final legs = await (_db.select(_db.transactions)
          ..where(
            (t) =>
                t.transferGroupId.equals(transferGroupId) &
                t.deletedAt.isNull(),
          ))
        .get();
    final outgoing =
        legs.where((t) => t.type == TransactionType.expense).firstOrNull;
    final incoming =
        legs.where((t) => t.type == TransactionType.income).firstOrNull;
    if (outgoing == null || incoming == null) return null;

    final adminFee = await (_db.select(_db.transactions)
          ..where(
            (t) =>
                t.parentTransferGroupId.equals(transferGroupId) &
                t.nature.equalsValue(TransactionNature.transferFee) &
                t.deletedAt.isNull(),
          ))
        .getSingleOrNull();

    return (outgoing: outgoing, incoming: incoming, adminFee: adminFee);
  }

  Future<void> updateWalletTransfer({
    required String transferGroupId,
    required int fromCardId,
    required int toCardId,
    required int amount,
    required int expenseCategoryId,
    required int incomeCategoryId,
    required DateTime occurredAt,
    required String outgoingTitle,
    required String incomingTitle,
    String? outgoingNote,
    String? incomingNote,
    int adminFee = 0,
    int? adminFeeCategoryId,
    String? adminFeeTitle,
    String? adminFeeNote,
  }) {
    final occurredAtUtc = occurredAt.toUtc();
    return _db.transaction(() async {
      final legs = await (_db.select(_db.transactions)
            ..where(
              (t) =>
                  t.transferGroupId.equals(transferGroupId) &
                  t.deletedAt.isNull(),
            ))
          .get();
      if (legs.any((t) => t.nature.isSystemLocked)) {
        throw StateError('paylater_payment_locked');
      }
      final outgoing =
          legs.where((t) => t.type == TransactionType.expense).firstOrNull;
      final incoming =
          legs.where((t) => t.type == TransactionType.income).firstOrNull;
      if (outgoing == null || incoming == null) {
        throw StateError('transfer_not_found');
      }

      await (_db.update(_db.transactions)
            ..where((t) => t.id.equals(outgoing.id)))
          .write(
        TransactionsCompanion(
          title: Value(outgoingTitle),
          amount: Value(amount),
          categoryId: Value(expenseCategoryId),
          cardId: Value(fromCardId),
          occurredAt: Value(occurredAtUtc),
          note: Value(outgoingNote),
        ),
      );

      await (_db.update(_db.transactions)
            ..where((t) => t.id.equals(incoming.id)))
          .write(
        TransactionsCompanion(
          title: Value(incomingTitle),
          amount: Value(amount),
          categoryId: Value(incomeCategoryId),
          cardId: Value(toCardId),
          occurredAt: Value(occurredAtUtc),
          note: Value(incomingNote),
        ),
      );

      final existingFee = await (_db.select(_db.transactions)
            ..where(
              (t) =>
                  t.parentTransferGroupId.equals(transferGroupId) &
                  t.nature.equalsValue(TransactionNature.transferFee) &
                  t.deletedAt.isNull(),
            ))
          .getSingleOrNull();

      if (adminFee > 0 && adminFeeCategoryId != null) {
        if (existingFee != null) {
          await (_db.update(_db.transactions)
                ..where((t) => t.id.equals(existingFee.id)))
              .write(
            TransactionsCompanion(
              title: Value(adminFeeTitle ?? 'Biaya Admin Transfer'),
              amount: Value(adminFee),
              categoryId: Value(adminFeeCategoryId),
              cardId: Value(fromCardId),
              occurredAt: Value(occurredAtUtc),
              note: Value(adminFeeNote),
            ),
          );
        } else {
          await _db.into(_db.transactions).insert(
                TransactionsCompanion.insert(
                  title: adminFeeTitle ?? 'Biaya Admin Transfer',
                  amount: adminFee,
                  type: TransactionType.expense,
                  categoryId: adminFeeCategoryId,
                  cardId: fromCardId,
                  occurredAt: occurredAtUtc,
                  note: Value(adminFeeNote),
                  nature: const Value(TransactionNature.transferFee),
                  transferGroupId: const Value(null),
                  parentTransferGroupId: Value(transferGroupId),
                ),
              );
        }
      } else if (existingFee != null) {
        await (_db.delete(_db.transactions)
              ..where((t) => t.id.equals(existingFee.id)))
            .go();
      }
    });
  }

  Future<List<PaylaterPayment>> _findLinkedPaylaterPayments({
    required int transactionId,
    String? transferGroupId,
  }) {
    final predicates = <Expression<bool>>[
      _db.paylaterPayments.interestTransactionId.equals(transactionId),
      _db.paylaterPayments.lateFeeTransactionId.equals(transactionId),
    ];
    if (transferGroupId != null && transferGroupId.isNotEmpty) {
      predicates.add(_db.paylaterPayments.transferGroupId.equals(transferGroupId));
    }
    return (_db.select(_db.paylaterPayments)
          ..where((p) => predicates.reduce((a, b) => a | b)))
        .get();
  }

  Future<int> _deletePaylaterPaymentsAndLinkedTransactions(
    List<PaylaterPayment> payments,
  ) async {
    if (payments.isEmpty) return 0;
    final paymentIds = <int>{};
    final groupIds = <String>{};
    final txIds = <int>{};

    for (final payment in payments) {
      paymentIds.add(payment.id);
      final groupId = payment.transferGroupId;
      if (groupId != null && groupId.isNotEmpty) {
        groupIds.add(groupId);
      }
      if (payment.interestTransactionId != null) {
        txIds.add(payment.interestTransactionId!);
      }
      if (payment.lateFeeTransactionId != null) {
        txIds.add(payment.lateFeeTransactionId!);
      }
    }

    await (_db.delete(_db.paylaterPayments)
          ..where((p) => p.id.isIn(paymentIds)))
        .go();

    var deletedCount = 0;
    if (txIds.isNotEmpty) {
      deletedCount += await (_db.delete(_db.transactions)
            ..where((t) => t.id.isIn(txIds)))
          .go();
    }
    if (groupIds.isNotEmpty) {
      deletedCount += await (_db.delete(_db.transactions)
            ..where(
              (t) =>
                  t.transferGroupId.isIn(groupIds) |
                  t.parentTransferGroupId.isIn(groupIds),
            ))
          .go();
    }
    return deletedCount;
  }

  Future<int> deleteTransaction(int id) {
    return _db.transaction(() async {
      final existing = await (_db.select(_db.transactions)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (existing == null) return 0;
      final groupId = existing.transferGroupId;
      if (existing.nature.isSystemLocked) {
        final linkedPayments = await _findLinkedPaylaterPayments(
          transactionId: existing.id,
          transferGroupId: groupId,
        );
        if (linkedPayments.isNotEmpty) {
          return _deletePaylaterPaymentsAndLinkedTransactions(linkedPayments);
        }
        if (groupId == null || groupId.isEmpty) {
          throw StateError('paylater_payment_locked');
        }
        final query = _db.delete(_db.transactions)
          ..where(
            (t) =>
                t.transferGroupId.equals(groupId) |
                t.parentTransferGroupId.equals(groupId),
          );
        return query.go();
      }
      final now = DateTime.now().toUtc();
      final query = _db.update(_db.transactions)
        ..where(
          (t) => (groupId != null && groupId.isNotEmpty)
              ? (t.transferGroupId.equals(groupId) |
                  t.parentTransferGroupId.equals(groupId))
              : t.id.equals(id),
        );
      return query.write(TransactionsCompanion(deletedAt: Value(now)));
    });
  }

  Future<int> restoreTransaction(int id) {
    return _db.transaction(() async {
      final existing = await (_db.select(_db.transactions)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (existing == null) return 0;
      final groupId = existing.transferGroupId;
      final query = _db.update(_db.transactions)
        ..where(
          (t) => (groupId != null && groupId.isNotEmpty)
              ? (t.transferGroupId.equals(groupId) |
                  t.parentTransferGroupId.equals(groupId))
              : t.id.equals(id),
        );
      return query.write(const TransactionsCompanion(deletedAt: Value(null)));
    });
  }

  Future<int> permanentlyDeleteTransaction(int id) {
    return _db.transaction(() async {
      final existing = await (_db.select(_db.transactions)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (existing == null) return 0;
      final groupId = existing.transferGroupId;
      final linkedPayments = await _findLinkedPaylaterPayments(
        transactionId: existing.id,
        transferGroupId: groupId,
      );
      if (linkedPayments.isNotEmpty) {
        return _deletePaylaterPaymentsAndLinkedTransactions(linkedPayments);
      }
      final query = _db.delete(_db.transactions)
        ..where(
          (t) => (groupId != null && groupId.isNotEmpty)
              ? (t.transferGroupId.equals(groupId) |
                  t.parentTransferGroupId.equals(groupId))
              : t.id.equals(id),
        );
      return query.go();
    });
  }

  Future<int> purgeExpiredTrash({int retentionDays = 30}) {
    final cutoff =
        DateTime.now().toUtc().subtract(Duration(days: retentionDays));
    return _db.transaction(() async {
      final expired = await (_db.select(_db.transactions)
            ..where(
              (t) =>
                  t.deletedAt.isNotNull() &
                  t.deletedAt.isSmallerOrEqualValue(cutoff),
            ))
          .get();
      if (expired.isEmpty) return 0;

      final expiredIds = expired.map((t) => t.id).toSet();
      final groupIds = expired
          .map((t) => t.transferGroupId)
          .whereType<String>()
          .where((g) => g.isNotEmpty)
          .toSet();
      final paymentPredicates = <Expression<bool>>[
        _db.paylaterPayments.interestTransactionId.isIn(expiredIds),
        _db.paylaterPayments.lateFeeTransactionId.isIn(expiredIds),
      ];
      if (groupIds.isNotEmpty) {
        paymentPredicates.add(_db.paylaterPayments.transferGroupId.isIn(groupIds));
      }
      final linkedPayments = await (_db.select(_db.paylaterPayments)
            ..where((p) => paymentPredicates.reduce((a, b) => a | b)))
          .get();
      await _deletePaylaterPaymentsAndLinkedTransactions(linkedPayments);

      if (groupIds.isNotEmpty) {
        await (_db.delete(_db.transactions)
              ..where((t) => t.parentTransferGroupId.isIn(groupIds)))
            .go();
      }

      final query = _db.delete(_db.transactions)
        ..where(
          (t) =>
              t.deletedAt.isNotNull() &
              t.deletedAt.isSmallerOrEqualValue(cutoff),
        );
      return query.go();
    });
  }

  Future<List<TransactionWithCategoryRow>> findRecentDuplicates({
    required int amount,
    required int categoryId,
    required DateTime referenceTime,
    int withinMinutes = 15,
  }) async {
    final window = Duration(minutes: withinMinutes);
    final windowStart = referenceTime.subtract(window);
    final windowEnd = referenceTime.add(window);
    final query = _db.select(_db.transactions).join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.transactions.categoryId),
      ),
      innerJoin(
        _db.cards,
        _db.cards.id.equalsExp(_db.transactions.cardId),
      ),
    ])
      ..where(
        _db.transactions.deletedAt.isNull() &
            _db.transactions.amount.equals(amount) &
            _db.transactions.categoryId.equals(categoryId) &
            _db.transactions.occurredAt.isBiggerOrEqualValue(windowStart) &
            _db.transactions.occurredAt.isSmallerOrEqualValue(windowEnd),
      )
      ..orderBy([OrderingTerm.desc(_db.transactions.occurredAt)]);

    final rows = await query.get();
    return rows
        .map(
          (row) => TransactionWithCategoryRow(
            transaction: row.readTable(_db.transactions),
            category: row.readTable(_db.categories),
            card: row.readTable(_db.cards),
          ),
        )
        .toList();
  }

  /// Safely merges [sourceCategoryId] into [targetCategoryId] in one DB
  /// transaction, moving transactions, splits, budgets, recurring rules, and
  /// templates before deleting the source category.
  Future<int> mergeCategories({
    required int sourceCategoryId,
    required int targetCategoryId,
  }) {
    return _db.transaction(() async {
      final source = await (_db.select(_db.categories)
            ..where((c) => c.id.equals(sourceCategoryId)))
          .getSingleOrNull();
      final target = await (_db.select(_db.categories)
            ..where((c) => c.id.equals(targetCategoryId)))
          .getSingleOrNull();
      if (source == null || target == null) {
        throw StateError('category_not_found');
      }
      if (source.isDefault) {
        throw StateError('cannot_merge_default_category');
      }
      if (source.type != target.type) {
        throw StateError('category_type_mismatch');
      }

      final movedTx = await (_db.update(_db.transactions)
            ..where((t) => t.categoryId.equals(sourceCategoryId)))
          .write(TransactionsCompanion(categoryId: Value(targetCategoryId)));

      await (_db.update(_db.transactionSplits)
            ..where((s) => s.categoryId.equals(sourceCategoryId)))
          .write(
        TransactionSplitsCompanion(categoryId: Value(targetCategoryId)),
      );

      await (_db.update(_db.recurringTransactions)
            ..where((r) => r.categoryId.equals(sourceCategoryId)))
          .write(
        RecurringTransactionsCompanion(categoryId: Value(targetCategoryId)),
      );

      await (_db.update(_db.transactionTemplates)
            ..where((t) => t.categoryId.equals(sourceCategoryId)))
          .write(
        TransactionTemplatesCompanion(categoryId: Value(targetCategoryId)),
      );

      // In v14, budgets are independent and linked via budget_categories.
      // Replace sourceCategoryId with targetCategoryId per budget without
      // duplicating rows, deleting budgets, or summing limits.
      final sourceLinks = await (_db.select(_db.budgetCategories)
            ..where((bc) => bc.categoryId.equals(sourceCategoryId)))
          .get();
      for (final link in sourceLinks) {
        final existingTarget = await (_db.select(_db.budgetCategories)
              ..where(
                (bc) =>
                    bc.budgetId.equals(link.budgetId) &
                    bc.categoryId.equals(targetCategoryId),
              ))
            .getSingleOrNull();
        if (existingTarget == null) {
          await _db.into(_db.budgetCategories).insert(
                BudgetCategoriesCompanion.insert(
                  budgetId: link.budgetId,
                  categoryId: targetCategoryId,
                ),
              );
        }
        await (_db.delete(_db.budgetCategories)
              ..where(
                (bc) =>
                    bc.budgetId.equals(link.budgetId) &
                    bc.categoryId.equals(sourceCategoryId),
              ))
            .go();
      }

      await (_db.delete(_db.categories)
            ..where((c) => c.id.equals(sourceCategoryId)))
          .go();

      return movedTx;
    });
  }
}
