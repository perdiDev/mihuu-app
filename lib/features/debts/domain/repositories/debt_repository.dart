import '../entities/debt_entity.dart';

abstract class DebtRepository {
  Stream<List<DebtEntity>> watchAllDebts();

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
  });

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
  });

  Future<void> deleteDebt(int id);

  Future<void> addPayment({
    required int debtId,
    required int amount,
    int lateFee = 0,
    int? installmentIndex,
    required DateTime paidAt,
    int? cardId,
    bool affectWalletBalance = false,
    String? note,
  });

  Future<void> updatePayment({
    required int paymentId,
    required int amount,
    int lateFee = 0,
    int? installmentIndex,
    required DateTime paidAt,
    int? cardId,
    bool affectWalletBalance = false,
    String? note,
  });

  Future<void> deletePayment(int paymentId);
}
