import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../transactions/domain/entities/transaction_nature.dart';

class DebtWithPaymentsRow {
  const DebtWithPaymentsRow({
    required this.debt,
    required this.payments,
  });

  final Debt debt;
  final List<DebtPayment> payments;
}

class DebtLocalDataSource {
  const DebtLocalDataSource(this._db);

  final AppDatabase _db;

  Future<List<DebtWithPaymentsRow>> _fetchAllDebtsWithPayments() async {
    final debtRows = await (_db.select(_db.debts)
          ..orderBy([
            (t) => OrderingTerm(expression: t.isSettled),
            (t) => OrderingTerm(expression: t.dueDate),
            (t) => OrderingTerm(
                  expression: t.createdAt,
                  mode: OrderingMode.desc,
                ),
          ]))
        .get();
    if (debtRows.isEmpty) return const [];

    final paymentRows = await (_db.select(_db.debtPayments)
          ..orderBy([
            (p) => OrderingTerm(expression: p.paidAt, mode: OrderingMode.desc),
            (p) => OrderingTerm(expression: p.id, mode: OrderingMode.desc),
          ]))
        .get();

    final grouped = <int, List<DebtPayment>>{};
    for (final payment in paymentRows) {
      grouped.putIfAbsent(payment.debtId, () => []).add(payment);
    }

    return debtRows
        .map(
          (d) => DebtWithPaymentsRow(
            debt: d,
            payments: grouped[d.id] ?? const [],
          ),
        )
        .toList();
  }

  Stream<List<DebtWithPaymentsRow>> watchAllDebts() async* {
    yield await _fetchAllDebtsWithPayments();
    await for (final _ in _db.tableUpdates(
      TableUpdateQuery.onAllTables([_db.debts, _db.debtPayments]),
    )) {
      yield await _fetchAllDebtsWithPayments();
    }
  }

  Future<int> insertDebt(
    DebtsCompanion companion, {
    int? affectCardId,
    int balanceDelta = 0,
    int initialPaidAmount = 0,
    DateTime? paidAt,
  }) {
    return _db.transaction(() async {
      int? linkedTransactionId;
      if (affectCardId != null && balanceDelta != 0) {
        final debtType = companion.type.value;
        final title = debtType == 'debt'
            ? 'Pencairan ${companion.name.value}'
            : 'Pinjaman ke ${companion.counterparty.value}';
        final occurredAt = (companion.startDate.present &&
                companion.startDate.value != null)
            ? companion.startDate.value!.toUtc()
            : DateTime.now().toUtc();
        linkedTransactionId = await _insertLinkedDebtTransaction(
          cardId: affectCardId,
          amount: balanceDelta.abs(),
          type: balanceDelta > 0
              ? TransactionType.income
              : TransactionType.expense,
          title: title,
          occurredAt: occurredAt,
          note: companion.note.present ? companion.note.value : null,
        );
      }

      final effectiveCompanion = linkedTransactionId != null
          ? companion.copyWith(transactionId: Value(linkedTransactionId))
          : companion;
      final debtId = await _db.into(_db.debts).insert(effectiveCompanion);

      if (initialPaidAmount > 0) {
        await _db.into(_db.debtPayments).insert(
          DebtPaymentsCompanion.insert(
            debtId: debtId,
            amount: initialPaidAmount,
            paidAt: paidAt ?? DateTime.now(),
            note: const Value('Sudah dibayar sebelumnya'),
          ),
        );
        await _recomputeSettledStatus(debtId);
      }

      return debtId;
    });
  }

  Future<void> updateDebt({
    required int id,
    required String name,
    required String counterparty,
    required String type,
    required int principalAmount,
    required int minimumPayment,
    required int interestRateBps,
    int? tenureMonths,
    int upfrontFee = 0,
    String upfrontFeeMode = 'deduct',
    int installmentFee = 0,
    int lateFee = 0,
    String? referenceId,
    DateTime? startDate,
    String interestMode = 'none',
    String paymentFrequency = 'once',
    bool reminderEnabled = false,
    int? reminderDaysBefore,
    int? cardId,
    DateTime? dueDate,
    String? note,
  }) {
    return _db.transaction(() async {
      await (_db.update(_db.debts)..where((t) => t.id.equals(id))).write(
        DebtsCompanion(
          name: Value(name),
          counterparty: Value(counterparty),
          type: Value(type),
          principalAmount: Value(principalAmount),
          minimumPayment: Value(minimumPayment),
          interestRateBps: Value(interestRateBps),
          tenureMonths: Value(tenureMonths),
          upfrontFee: Value(upfrontFee),
          upfrontFeeMode: Value(upfrontFeeMode),
          installmentFee: Value(installmentFee),
          lateFee: Value(lateFee),
          referenceId: Value(referenceId),
          startDate: Value(startDate),
          interestMode: Value(interestMode),
          paymentFrequency: Value(paymentFrequency),
          reminderEnabled: Value(reminderEnabled),
          reminderDaysBefore: Value(reminderDaysBefore),
          cardId: Value(cardId),
          dueDate: Value(dueDate),
          note: Value(note),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await _recomputeSettledStatus(id);
    });
  }

  Future<void> deleteDebt(int id) {
    return _db.transaction(() async {
      final debtRow = await (_db.select(_db.debts)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (debtRow != null) {
        final payments = await (_db.select(_db.debtPayments)
              ..where((p) => p.debtId.equals(id)))
            .get();
        for (final p in payments) {
          if (p.transactionId != null) {
            await (_db.delete(_db.transactions)
                  ..where((t) => t.id.equals(p.transactionId!)))
                .go();
          } else if (p.cardId != null) {
            final total = p.amount + p.lateFee;
            final reverseDelta = debtRow.type == 'debt' ? total : -total;
            await _adjustLegacyCardBalance(p.cardId!, reverseDelta);
          }
        }
        if (debtRow.transactionId != null) {
          await (_db.delete(_db.transactions)
                ..where((t) => t.id.equals(debtRow.transactionId!)))
              .go();
        } else if (debtRow.cardId != null) {
          final netDisbursement = debtRow.upfrontFeeMode == 'deduct'
              ? (debtRow.principalAmount - debtRow.upfrontFee)
                  .clamp(0, debtRow.principalAmount)
              : debtRow.principalAmount;
          final reverseDelta = debtRow.type == 'debt'
              ? -netDisbursement
              : debtRow.principalAmount;
          await _adjustLegacyCardBalance(debtRow.cardId!, reverseDelta);
        }
      }
      await (_db.delete(_db.debts)..where((t) => t.id.equals(id))).go();
    });
  }

  Future<void> addPayment({
    required int debtId,
    required int amount,
    int lateFee = 0,
    int? installmentIndex,
    required DateTime paidAt,
    int? cardId,
    bool affectWalletBalance = false,
    String? note,
  }) {
    return _db.transaction(() async {
      final debtRow = await (_db.select(_db.debts)
            ..where((t) => t.id.equals(debtId)))
          .getSingleOrNull();
      final effectiveCardId = affectWalletBalance ? cardId : null;
      int? linkedTransactionId;

      if (effectiveCardId != null && debtRow != null) {
        final total = amount + lateFee;
        final isDebt = debtRow.type == 'debt';
        linkedTransactionId = await _insertLinkedDebtTransaction(
          cardId: effectiveCardId,
          amount: total,
          type: isDebt ? TransactionType.expense : TransactionType.income,
          title: isDebt ? 'Bayar ${debtRow.name}' : 'Terima ${debtRow.name}',
          occurredAt: paidAt.toUtc(),
          note: note,
        );
      }

      await _db.into(_db.debtPayments).insert(
        DebtPaymentsCompanion.insert(
          debtId: debtId,
          amount: amount,
          lateFee: lateFee == 0 ? const Value.absent() : Value(lateFee),
          installmentIndex: Value(installmentIndex),
          paidAt: paidAt,
          cardId: Value(effectiveCardId),
          transactionId: Value(linkedTransactionId),
          note: Value(note),
        ),
      );
      await _recomputeSettledStatus(debtId);
    });
  }

  Future<void> updatePayment({
    required int paymentId,
    required int amount,
    int lateFee = 0,
    int? installmentIndex,
    required DateTime paidAt,
    int? cardId,
    bool affectWalletBalance = false,
    String? note,
  }) {
    return _db.transaction(() async {
      final oldRow = await (_db.select(_db.debtPayments)
            ..where((t) => t.id.equals(paymentId)))
          .getSingleOrNull();
      if (oldRow == null) return;

      final debtRow = await (_db.select(_db.debts)
            ..where((t) => t.id.equals(oldRow.debtId)))
          .getSingleOrNull();

      if (oldRow.transactionId != null) {
        await (_db.delete(_db.transactions)
              ..where((t) => t.id.equals(oldRow.transactionId!)))
            .go();
      } else if (oldRow.cardId != null && debtRow != null) {
        final oldTotal = oldRow.amount + oldRow.lateFee;
        final reverseDelta = debtRow.type == 'debt' ? oldTotal : -oldTotal;
        await _adjustLegacyCardBalance(oldRow.cardId!, reverseDelta);
      }

      final effectiveCardId = affectWalletBalance ? cardId : null;
      int? newTransactionId;
      if (effectiveCardId != null && debtRow != null) {
        final newTotal = amount + lateFee;
        final isDebt = debtRow.type == 'debt';
        newTransactionId = await _insertLinkedDebtTransaction(
          cardId: effectiveCardId,
          amount: newTotal,
          type: isDebt ? TransactionType.expense : TransactionType.income,
          title: isDebt ? 'Bayar ${debtRow.name}' : 'Terima ${debtRow.name}',
          occurredAt: paidAt.toUtc(),
          note: note,
        );
      }

      await (_db.update(_db.debtPayments)
            ..where((t) => t.id.equals(paymentId)))
          .write(
        DebtPaymentsCompanion(
          amount: Value(amount),
          lateFee: Value(lateFee),
          installmentIndex: Value(installmentIndex),
          paidAt: Value(paidAt),
          cardId: Value(effectiveCardId),
          transactionId: Value(newTransactionId),
          note: Value(note),
        ),
      );
      await _recomputeSettledStatus(oldRow.debtId);
    });
  }

  Future<void> deletePayment(int paymentId) {
    return _db.transaction(() async {
      final row = await (_db.select(_db.debtPayments)
            ..where((t) => t.id.equals(paymentId)))
          .getSingleOrNull();
      if (row == null) return;

      if (row.transactionId != null) {
        await (_db.delete(_db.transactions)
              ..where((t) => t.id.equals(row.transactionId!)))
            .go();
      } else if (row.cardId != null) {
        final debtRow = await (_db.select(_db.debts)
              ..where((t) => t.id.equals(row.debtId)))
            .getSingleOrNull();
        if (debtRow != null) {
          final total = row.amount + row.lateFee;
          final reverseDelta = debtRow.type == 'debt' ? total : -total;
          await _adjustLegacyCardBalance(row.cardId!, reverseDelta);
        }
      }

      await (_db.delete(_db.debtPayments)..where((t) => t.id.equals(paymentId)))
          .go();
      await _recomputeSettledStatus(row.debtId);
    });
  }

  Future<int> _insertLinkedDebtTransaction({
    required int cardId,
    required int amount,
    required TransactionType type,
    required String title,
    required DateTime occurredAt,
    String? note,
  }) async {
    final card = await (_db.select(_db.cards)
          ..where((c) => c.id.equals(cardId)))
        .getSingleOrNull();
    if (card == null) {
      throw StateError('card_not_found');
    }
    if (card.kind == CardKind.paylater) {
      throw StateError('paylater_wallet_not_allowed');
    }
    final categoryId = await _resolveDebtCategoryId(type);
    final safeTitle = title.trim().isEmpty
        ? 'Utang/Piutang'
        : (title.trim().length > 200
            ? title.trim().substring(0, 200)
            : title.trim());
    return _db.into(_db.transactions).insert(
          TransactionsCompanion.insert(
            title: safeTitle,
            amount: amount,
            type: type,
            nature: const Value(TransactionNature.debtTransfer),
            categoryId: categoryId,
            cardId: cardId,
            occurredAt: occurredAt,
            note: Value(note),
          ),
        );
  }

  Future<int> _resolveDebtCategoryId(TransactionType txType) async {
    final all = await (_db.select(_db.categories)
          ..where((c) => c.type.equalsValue(txType))
          ..orderBy([(c) => OrderingTerm.asc(c.id)]))
        .get();
    for (final c in all) {
      final lower = c.name.trim().toLowerCase();
      if (lower == 'tagihan' || lower == 'lainnya') {
        return c.id;
      }
    }
    if (all.isNotEmpty) return all.first.id;

    final any = await (_db.select(_db.categories)
          ..orderBy([(c) => OrderingTerm.asc(c.id)])
          ..limit(1))
        .getSingleOrNull();
    if (any != null) return any.id;

    return _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            name: 'Lainnya',
            type: txType,
            iconKey: 'more_horiz',
            colorHex: 0xFFC9B8B0,
            isDefault: const Value(true),
          ),
        );
  }

  Future<void> _adjustLegacyCardBalance(int cardId, int delta) async {
    if (delta == 0) return;
    final cardRow = await (_db.select(_db.cards)
          ..where((c) => c.id.equals(cardId)))
        .getSingleOrNull();
    if (cardRow == null) return;
    final nextBalance = cardRow.initialBalance + delta;
    await (_db.update(_db.cards)..where((c) => c.id.equals(cardId))).write(
      CardsCompanion(
        initialBalance: Value(nextBalance < 0 ? 0 : nextBalance),
      ),
    );
  }

  Future<void> _recomputeSettledStatus(int debtId) async {
    final debtRow = await (_db.select(_db.debts)
          ..where((t) => t.id.equals(debtId)))
        .getSingleOrNull();
    if (debtRow == null) return;

    final payments = await (_db.select(_db.debtPayments)
          ..where((t) => t.debtId.equals(debtId)))
        .get();
    final totalPaid =
        payments.fold<int>(0, (sum, p) => sum + p.amount + p.lateFee);
    final totalPaymentLateFee =
        payments.fold<int>(0, (sum, p) => sum + p.lateFee);
    final upfrontInTotal =
        debtRow.upfrontFeeMode == 'add_to_total' ? debtRow.upfrontFee : 0;
    final int effectiveInterestFee;
    if (debtRow.installmentFee > 0) {
      effectiveInterestFee = debtRow.installmentFee;
    } else if (debtRow.interestRateBps > 0 &&
        debtRow.tenureMonths != null &&
        debtRow.tenureMonths! > 0) {
      effectiveInterestFee = (debtRow.principalAmount *
                  debtRow.interestRateBps *
                  debtRow.tenureMonths! +
              60000) ~/
          120000;
    } else {
      effectiveInterestFee = 0;
    }
    final totalPayable = debtRow.principalAmount +
        upfrontInTotal +
        effectiveInterestFee +
        debtRow.lateFee +
        totalPaymentLateFee;
    final settled = totalPaid >= totalPayable;

    if (settled != debtRow.isSettled) {
      await (_db.update(_db.debts)..where((t) => t.id.equals(debtId))).write(
        DebtsCompanion(
          isSettled: Value(settled),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
  }
}
