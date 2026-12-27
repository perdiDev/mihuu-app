import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/debt_entity.dart';
import '../../domain/repositories/debt_repository.dart';
import '../datasources/debt_local_datasource.dart';

class DebtRepositoryImpl implements DebtRepository {
  const DebtRepositoryImpl(this._dataSource);

  final DebtLocalDataSource _dataSource;

  @override
  Stream<List<DebtEntity>> watchAllDebts() {
    return _dataSource.watchAllDebts().map(
      (rows) => rows.map(_mapDebt).toList(),
    );
  }

  @override
  Future<int> addDebt({
    required String name,
    required String counterparty,
    required DebtType type,
    required int principalAmount,
    int minimumPayment = 0,
    int interestRateBps = 0,
    int? tenureMonths,
    int upfrontFee = 0,
    DebtUpfrontFeeMode upfrontFeeMode = DebtUpfrontFeeMode.deduct,
    int installmentFee = 0,
    int lateFee = 0,
    String? referenceId,
    DateTime? startDate,
    DebtInterestMode interestMode = DebtInterestMode.none,
    DebtPaymentFrequency paymentFrequency = DebtPaymentFrequency.once,
    bool reminderEnabled = false,
    int? reminderDaysBefore,
    int? cardId,
    bool affectWalletBalance = false,
    int initialPaidAmount = 0,
    DateTime? dueDate,
    String? note,
  }) {
    final netDisbursement = upfrontFeeMode == DebtUpfrontFeeMode.deduct
        ? (principalAmount - upfrontFee).clamp(0, principalAmount)
        : principalAmount;
    final balanceDelta = affectWalletBalance && cardId != null
        ? (type == DebtType.debt ? netDisbursement : -principalAmount)
        : 0;
    return _dataSource.insertDebt(
      DebtsCompanion.insert(
        name: name.trim(),
        counterparty: counterparty.trim(),
        type: type.storageKey,
        principalAmount: principalAmount,
        minimumPayment: _valueOrDefault(minimumPayment),
        interestRateBps: _valueOrDefault(interestRateBps),
        tenureMonths: _nullableValue(tenureMonths),
        upfrontFee: _valueOrDefault(upfrontFee),
        upfrontFeeMode: Value(upfrontFeeMode.storageKey),
        installmentFee: _valueOrDefault(installmentFee),
        lateFee: _valueOrDefault(lateFee),
        referenceId: _nullableValue(
          referenceId?.trim().isEmpty == true ? null : referenceId?.trim(),
        ),
        startDate: _nullableValue(startDate),
        interestMode: Value(interestMode.storageKey),
        paymentFrequency: Value(paymentFrequency.storageKey),
        reminderEnabled: Value(reminderEnabled),
        reminderDaysBefore: _nullableValue(reminderDaysBefore),
        cardId: _nullableValue(affectWalletBalance ? cardId : null),
        dueDate: _nullableValue(dueDate),
        note: _nullableValue(note?.trim().isEmpty == true ? null : note?.trim()),
      ),
      affectCardId: affectWalletBalance ? cardId : null,
      balanceDelta: balanceDelta,
      initialPaidAmount: initialPaidAmount,
      paidAt: startDate,
    );
  }

  @override
  Future<void> updateDebt({
    required int id,
    required String name,
    required String counterparty,
    required DebtType type,
    required int principalAmount,
    required int minimumPayment,
    required int interestRateBps,
    int? tenureMonths,
    int upfrontFee = 0,
    DebtUpfrontFeeMode upfrontFeeMode = DebtUpfrontFeeMode.deduct,
    int installmentFee = 0,
    int lateFee = 0,
    String? referenceId,
    DateTime? startDate,
    DebtInterestMode interestMode = DebtInterestMode.none,
    DebtPaymentFrequency paymentFrequency = DebtPaymentFrequency.once,
    bool reminderEnabled = false,
    int? reminderDaysBefore,
    int? cardId,
    DateTime? dueDate,
    String? note,
  }) {
    return _dataSource.updateDebt(
      id: id,
      name: name.trim(),
      counterparty: counterparty.trim(),
      type: type.storageKey,
      principalAmount: principalAmount,
      minimumPayment: minimumPayment,
      interestRateBps: interestRateBps,
      tenureMonths: tenureMonths,
      upfrontFee: upfrontFee,
      upfrontFeeMode: upfrontFeeMode.storageKey,
      installmentFee: installmentFee,
      lateFee: lateFee,
      referenceId:
          referenceId?.trim().isEmpty == true ? null : referenceId?.trim(),
      startDate: startDate,
      interestMode: interestMode.storageKey,
      paymentFrequency: paymentFrequency.storageKey,
      reminderEnabled: reminderEnabled,
      reminderDaysBefore: reminderDaysBefore,
      cardId: cardId,
      dueDate: dueDate,
      note: note?.trim().isEmpty == true ? null : note?.trim(),
    );
  }

  @override
  Future<void> deleteDebt(int id) => _dataSource.deleteDebt(id);

  @override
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
    return _dataSource.addPayment(
      debtId: debtId,
      amount: amount,
      lateFee: lateFee,
      installmentIndex: installmentIndex,
      paidAt: paidAt,
      cardId: cardId,
      affectWalletBalance: affectWalletBalance,
      note: note?.trim().isEmpty == true ? null : note?.trim(),
    );
  }

  @override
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
    return _dataSource.updatePayment(
      paymentId: paymentId,
      amount: amount,
      lateFee: lateFee,
      installmentIndex: installmentIndex,
      paidAt: paidAt,
      cardId: cardId,
      affectWalletBalance: affectWalletBalance,
      note: note?.trim().isEmpty == true ? null : note?.trim(),
    );
  }

  @override
  Future<void> deletePayment(int paymentId) =>
      _dataSource.deletePayment(paymentId);

  DebtEntity _mapDebt(DebtWithPaymentsRow row) {
    final d = row.debt;
    return DebtEntity(
      id: d.id,
      name: d.name,
      counterparty: d.counterparty,
      type: DebtType.fromStorageKey(d.type),
      principalAmount: d.principalAmount,
      minimumPayment: d.minimumPayment,
      interestRateBps: d.interestRateBps,
      tenureMonths: d.tenureMonths,
      upfrontFee: d.upfrontFee,
      upfrontFeeMode: DebtUpfrontFeeMode.fromStorageKey(d.upfrontFeeMode),
      installmentFee: d.installmentFee,
      lateFee: d.lateFee,
      referenceId: d.referenceId,
      startDate: d.startDate,
      interestMode: DebtInterestMode.fromStorageKey(d.interestMode),
      paymentFrequency: DebtPaymentFrequency.fromStorageKey(d.paymentFrequency),
      reminderEnabled: d.reminderEnabled,
      reminderDaysBefore: d.reminderDaysBefore,
      cardId: d.cardId,
      dueDate: d.dueDate,
      note: d.note,
      isSettled: d.isSettled,
      createdAt: d.createdAt,
      updatedAt: d.updatedAt,
      payments: row.payments.map(_mapPayment).toList(),
    );
  }

  DebtPaymentEntity _mapPayment(DebtPayment p) {
    return DebtPaymentEntity(
      id: p.id,
      debtId: p.debtId,
      amount: p.amount,
      lateFee: p.lateFee,
      installmentIndex: p.installmentIndex,
      paidAt: p.paidAt,
      cardId: p.cardId,
      note: p.note,
      createdAt: p.createdAt,
    );
  }

  Value<int> _valueOrDefault(int v) =>
      v == 0 ? const Value.absent() : Value(v);

  Value<T?> _nullableValue<T>(T? v) => Value(v);
}
