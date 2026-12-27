import '../entities/paylater_entities.dart';

abstract interface class PaylaterRepository {
  Stream<List<PaylaterEntryEntity>> watchAllActiveEntries();

  Stream<List<PaylaterPaymentEntity>> watchAllActivePayments();

  Future<List<PaylaterEntryEntity>> getOpeningBalancesForCard(int cardId);

  Future<List<PaylaterEntryEntity>> getEntriesForTransaction(int transactionId);

  Future<void> replaceOpeningBalances({
    required int cardId,
    required List<PaylaterOpeningBalanceInput> items,
  });

  Future<void> upsertOpeningBalanceForCycle({
    required int cardId,
    required int billingYear,
    required int billingMonth,
    required int amount,
    int? principalAmount,
    int interestFeeAmount = 0,
    String? note,
  });

  Future<void> replaceEntriesForTransaction({
    required int cardId,
    required int transactionId,
    required String title,
    required List<({
      int billingYear,
      int billingMonth,
      int amount,
      int? principalAmount,
      int? interestFeeAmount,
      PaylaterEntryType entryType,
      int? installmentIndex,
      int? installmentTotal,
    })> entries,
    String? note,
  });

  Future<void> deleteEntriesForTransaction(int transactionId);

  Future<int> addAdjustmentEntry({
    required int cardId,
    required int billingYear,
    required int billingMonth,
    required PaylaterEntryType entryType,
    required int amount,
    required String title,
    String? note,
  });

  Future<void> deleteEntry(int entryId);

  /// Records a bill payment as a Transfer (`sourceCardId -> paylaterCardId`)
  /// so principal is NOT double-counted as an expense, plus an optional late
  /// fee expense on `sourceCardId`.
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
  });

  /// Deletes a PayLater bill payment and its linked Transfer / late fee
  /// transactions atomically, restoring source wallet balance, bill remaining,
  /// and PayLater available limit.
  Future<void> deleteBillPayment(int paymentId);
}
