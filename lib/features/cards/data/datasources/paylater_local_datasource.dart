import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../transactions/domain/entities/transaction_nature.dart';

class PaylaterLocalDataSource {
  const PaylaterLocalDataSource(this._db);

  final AppDatabase _db;

  /// Watches all active PayLater entries, excluding entries linked to
  /// soft-deleted transactions (`transactions.deleted_at IS NOT NULL`).
  Stream<List<PaylaterEntry>> watchAllActiveEntries() {
    final query = _db.select(_db.paylaterEntries).join([
      leftOuterJoin(
        _db.transactions,
        _db.transactions.id.equalsExp(_db.paylaterEntries.transactionId),
      ),
    ])
      ..where(
        _db.paylaterEntries.transactionId.isNull() |
            _db.transactions.deletedAt.isNull(),
      )
      ..orderBy([
        OrderingTerm.asc(_db.paylaterEntries.billingYear),
        OrderingTerm.asc(_db.paylaterEntries.billingMonth),
        OrderingTerm.asc(_db.paylaterEntries.id),
      ]);

    return query.watch().map(
          (rows) => rows.map((r) => r.readTable(_db.paylaterEntries)).toList(),
        );
  }

  /// Watches all active PayLater payments, automatically hiding payments whose
  /// linked transfer transaction was deleted (soft-deleted into Trash or purged).
  Stream<List<PaylaterPayment>> watchAllActivePayments() {
    return _db
        .customSelect(
          '''
          SELECT p.*
          FROM paylater_payments p
          WHERE (
                p.transfer_group_id IS NOT NULL
                AND EXISTS (
                  SELECT 1 FROM transactions t
                  WHERE t.transfer_group_id = p.transfer_group_id
                    AND t.deleted_at IS NULL
                )
              )
             OR (
                p.transfer_group_id IS NULL
                AND (
                  (p.interest_transaction_id IS NULL AND p.late_fee_transaction_id IS NULL)
                  OR EXISTS (
                    SELECT 1 FROM transactions t
                    WHERE (t.id = p.interest_transaction_id OR t.id = p.late_fee_transaction_id)
                      AND t.deleted_at IS NULL
                  )
                )
              )
          ORDER BY p.billing_year ASC, p.billing_month ASC, p.paid_at DESC, p.id DESC
          ''',
          readsFrom: {_db.paylaterPayments, _db.transactions},
        )
        .watch()
        .map(
          (rows) => rows
              .map(
                (r) => PaylaterPayment(
                  id: r.read<int>('id'),
                  cardId: r.read<int>('card_id'),
                  sourceCardId: r.readNullable<int>('source_card_id'),
                  billingYear: r.read<int>('billing_year'),
                  billingMonth: r.read<int>('billing_month'),
                  amount: r.read<int>('amount'),
                  principalPaid: r.read<int>('principal_paid'),
                  interestPaid: r.read<int>('interest_paid'),
                  lateFee: r.read<int>('late_fee'),
                  paidAt: r.read<DateTime>('paid_at'),
                  transferGroupId: r.readNullable<String>('transfer_group_id'),
                  interestTransactionId:
                      r.readNullable<int>('interest_transaction_id'),
                  lateFeeTransactionId:
                      r.readNullable<int>('late_fee_transaction_id'),
                  note: r.readNullable<String>('note'),
                  createdAt: r.read<DateTime>('created_at'),
                ),
              )
              .toList(),
        );
  }

  Future<List<PaylaterEntry>> getOpeningBalancesForCard(int cardId) {
    final query = _db.select(_db.paylaterEntries)
      ..where(
        (e) =>
            e.cardId.equals(cardId) &
            e.entryType.equals('opening_balance'),
      )
      ..orderBy([
        (e) => OrderingTerm.asc(e.billingYear),
        (e) => OrderingTerm.asc(e.billingMonth),
      ]);
    return query.get();
  }

  Future<List<PaylaterEntry>> getEntriesForTransaction(int transactionId) {
    final query = _db.select(_db.paylaterEntries)
      ..where((e) => e.transactionId.equals(transactionId))
      ..orderBy([
        (e) => OrderingTerm.asc(e.billingYear),
        (e) => OrderingTerm.asc(e.billingMonth),
      ]);
    return query.get();
  }

  Future<void> replaceOpeningBalances({
    required int cardId,
    required List<({
      int billingYear,
      int billingMonth,
      int amount,
      int principalAmount,
      int interestFeeAmount,
      String? note,
    })> items,
  }) {
    final now = DateTime.now().toUtc();
    return _db.transaction(() async {
      await (_db.delete(_db.paylaterEntries)
            ..where(
              (e) =>
                  e.cardId.equals(cardId) &
                  e.entryType.equals('opening_balance'),
            ))
          .go();

      if (items.isEmpty) return;

      await _db.batch((b) {
        b.insertAll(
          _db.paylaterEntries,
          items
              .where((i) => i.amount > 0)
              .map(
                (i) => PaylaterEntriesCompanion.insert(
                  cardId: cardId,
                  entryType: 'opening_balance',
                  amount: i.amount,
                  principalAmount: Value(i.principalAmount),
                  interestFeeAmount: Value(i.interestFeeAmount),
                  billingYear: i.billingYear,
                  billingMonth: i.billingMonth,
                  title: 'Saldo Awal Tagihan',
                  note: Value(i.note),
                  createdAt: Value(now),
                  updatedAt: Value(now),
                ),
              )
              .toList(),
        );
      });
    });
  }

  Future<void> upsertOpeningBalanceForCycle({
    required int cardId,
    required int billingYear,
    required int billingMonth,
    required int amount,
    int? principalAmount,
    int interestFeeAmount = 0,
    String? note,
  }) {
    final resolvedPrincipal = principalAmount ?? amount;
    final now = DateTime.now().toUtc();
    return _db.transaction(() async {
      final existing = await (_db.select(_db.paylaterEntries)
            ..where(
              (e) =>
                  e.cardId.equals(cardId) &
                  e.entryType.equals('opening_balance') &
                  e.billingYear.equals(billingYear) &
                  e.billingMonth.equals(billingMonth),
            ))
          .get();

      if (amount <= 0) {
        for (final row in existing) {
          await (_db.delete(_db.paylaterEntries)
                ..where((e) => e.id.equals(row.id)))
              .go();
        }
        return;
      }

      if (existing.isEmpty) {
        await _db.into(_db.paylaterEntries).insert(
              PaylaterEntriesCompanion.insert(
                cardId: cardId,
                entryType: 'opening_balance',
                amount: amount,
                principalAmount: Value(resolvedPrincipal),
                interestFeeAmount: Value(interestFeeAmount),
                billingYear: billingYear,
                billingMonth: billingMonth,
                title: 'Saldo Awal Tagihan',
                note: Value(note),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      } else {
        final primary = existing.first;
        await (_db.update(_db.paylaterEntries)
              ..where((e) => e.id.equals(primary.id)))
            .write(
          PaylaterEntriesCompanion(
            amount: Value(amount),
            principalAmount: Value(resolvedPrincipal),
            interestFeeAmount: Value(interestFeeAmount),
            note: Value(note),
            updatedAt: Value(now),
          ),
        );
        for (final extra in existing.skip(1)) {
          await (_db.delete(_db.paylaterEntries)
                ..where((e) => e.id.equals(extra.id)))
              .go();
        }
      }
    });
  }

  Future<void> replaceEntriesForTransaction({
    required int cardId,
    required int transactionId,
    required String title,
    required List<({
      int billingYear,
      int billingMonth,
      int amount,
      int principalAmount,
      int interestFeeAmount,
      String entryType,
      int? installmentIndex,
      int? installmentTotal,
    })> entries,
    String? note,
  }) {
    final now = DateTime.now().toUtc();
    return _db.transaction(() async {
      await (_db.delete(_db.paylaterEntries)
            ..where((e) => e.transactionId.equals(transactionId)))
          .go();

      if (entries.isEmpty) return;

      await _db.batch((b) {
        b.insertAll(
          _db.paylaterEntries,
          entries
              .where((e) => e.amount > 0)
              .map(
                (e) => PaylaterEntriesCompanion.insert(
                  cardId: cardId,
                  transactionId: Value(transactionId),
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
    });
  }

  Future<void> deleteEntriesForTransaction(int transactionId) {
    return (_db.delete(_db.paylaterEntries)
          ..where((e) => e.transactionId.equals(transactionId)))
        .go();
  }

  Future<int> insertAdjustmentEntry({
    required int cardId,
    required int billingYear,
    required int billingMonth,
    required String entryType,
    required int amount,
    int? principalAmount,
    int interestFeeAmount = 0,
    required String title,
    String? note,
  }) {
    final now = DateTime.now().toUtc();
    final resolvedPrincipal = principalAmount ??
        (entryType == 'fee' ? 0 : amount);
    final resolvedInterest = entryType == 'fee' && principalAmount == null
        ? amount
        : interestFeeAmount;
    return _db.into(_db.paylaterEntries).insert(
          PaylaterEntriesCompanion.insert(
            cardId: cardId,
            entryType: entryType,
            amount: amount,
            principalAmount: Value(resolvedPrincipal),
            interestFeeAmount: Value(resolvedInterest),
            billingYear: billingYear,
            billingMonth: billingMonth,
            title: title,
            note: Value(note),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  Future<int> deleteEntry(int entryId) {
    return (_db.delete(_db.paylaterEntries)
          ..where((e) => e.id.equals(entryId)))
        .go();
  }

  Future<int> recordBillPayment({
    required int paylaterCardId,
    required String paylaterCardName,
    required int sourceCardId,
    required String sourceCardName,
    required int billingYear,
    required int billingMonth,
    required int amount,
    int? principalPaid,
    int interestPaid = 0,
    int lateFee = 0,
    required DateTime paidAt,
    required int expenseCategoryId,
    required int incomeCategoryId,
    int? interestCategoryId,
    int? lateFeeCategoryId,
    String? note,
  }) {
    final resolvedPrincipalPaid =
        (principalPaid ?? (amount - interestPaid)).clamp(0, amount);
    final paidAtUtc = paidAt.toUtc();
    final transferGroupId = resolvedPrincipalPaid > 0
        ? 'pl_${DateTime.now().toUtc().microsecondsSinceEpoch}_${sourceCardId}_$paylaterCardId'
        : null;
    final cycleLabel = '$billingMonth/$billingYear';

    return _db.transaction(() async {
      if (resolvedPrincipalPaid > 0 && transferGroupId != null) {
        await _db.into(_db.transactions).insert(
              TransactionsCompanion.insert(
                title: 'Bayar $paylaterCardName $cycleLabel',
                amount: resolvedPrincipalPaid,
                type: TransactionType.expense,
                categoryId: expenseCategoryId,
                cardId: sourceCardId,
                occurredAt: paidAtUtc,
                note: Value(note),
                nature: const Value(TransactionNature.paylaterPayment),
                transferGroupId: Value(transferGroupId),
              ),
            );

        await _db.into(_db.transactions).insert(
              TransactionsCompanion.insert(
                title: 'Pelunasan dari $sourceCardName $cycleLabel',
                amount: resolvedPrincipalPaid,
                type: TransactionType.income,
                categoryId: incomeCategoryId,
                cardId: paylaterCardId,
                occurredAt: paidAtUtc,
                note: Value(note),
                nature: const Value(TransactionNature.paylaterPayment),
                transferGroupId: Value(transferGroupId),
              ),
            );
      }

      int? interestTxId;
      if (interestPaid > 0) {
        final resolvedInterestCategoryId =
            interestCategoryId ?? expenseCategoryId;
        interestTxId = await _db.into(_db.transactions).insert(
              TransactionsCompanion.insert(
                title: 'Bunga $paylaterCardName $cycleLabel',
                amount: interestPaid,
                type: TransactionType.expense,
                categoryId: resolvedInterestCategoryId,
                cardId: sourceCardId,
                occurredAt: paidAtUtc,
                note: Value(note),
                nature: const Value(TransactionNature.paylaterInterest),
              ),
            );
      }

      int? lateFeeTxId;
      if (lateFee > 0) {
        final feeCategoryId = lateFeeCategoryId ?? expenseCategoryId;
        lateFeeTxId = await _db.into(_db.transactions).insert(
              TransactionsCompanion.insert(
                title: 'Denda $paylaterCardName $cycleLabel',
                amount: lateFee,
                type: TransactionType.expense,
                categoryId: feeCategoryId,
                cardId: sourceCardId,
                occurredAt: paidAtUtc,
                note: Value(note),
                nature: const Value(TransactionNature.paylaterLateFee),
              ),
            );
      }

      return _db.into(_db.paylaterPayments).insert(
            PaylaterPaymentsCompanion.insert(
              cardId: paylaterCardId,
              sourceCardId: Value(sourceCardId),
              billingYear: billingYear,
              billingMonth: billingMonth,
              amount: amount,
              principalPaid: Value(resolvedPrincipalPaid),
              interestPaid: Value(interestPaid),
              lateFee: Value(lateFee),
              paidAt: paidAtUtc,
              transferGroupId: Value(transferGroupId),
              interestTransactionId: Value(interestTxId),
              lateFeeTransactionId: Value(lateFeeTxId),
              note: Value(note),
              createdAt: Value(DateTime.now().toUtc()),
            ),
          );
    });
  }

  Future<void> deleteBillPayment(int paymentId) {
    return _db.transaction(() async {
      final payment = await (_db.select(_db.paylaterPayments)
            ..where((p) => p.id.equals(paymentId)))
          .getSingleOrNull();
      if (payment == null) return;

      final groupId = payment.transferGroupId;
      if (groupId != null && groupId.isNotEmpty) {
        await (_db.delete(_db.transactions)
              ..where((t) => t.transferGroupId.equals(groupId)))
            .go();
      }

      final interestTxId = payment.interestTransactionId;
      if (interestTxId != null) {
        await (_db.delete(_db.transactions)
              ..where((t) => t.id.equals(interestTxId)))
            .go();
      }

      final lateFeeTxId = payment.lateFeeTransactionId;
      if (lateFeeTxId != null) {
        await (_db.delete(_db.transactions)
              ..where((t) => t.id.equals(lateFeeTxId)))
            .go();
      }

      await (_db.delete(_db.paylaterPayments)
            ..where((p) => p.id.equals(paymentId)))
          .go();
    });
  }
}
