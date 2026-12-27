import '../../../../core/database/app_database.dart';
import '../../domain/entities/paylater_entities.dart';
import '../../domain/repositories/card_repository.dart';
import '../../domain/repositories/paylater_repository.dart';
import '../datasources/paylater_local_datasource.dart';

class PaylaterRepositoryImpl implements PaylaterRepository {
  const PaylaterRepositoryImpl(this._dataSource);

  final PaylaterLocalDataSource _dataSource;

  @override
  Stream<List<PaylaterEntryEntity>> watchAllActiveEntries() {
    return _dataSource
        .watchAllActiveEntries()
        .map((rows) => rows.map(_mapEntry).toList());
  }

  @override
  Stream<List<PaylaterPaymentEntity>> watchAllActivePayments() {
    return _dataSource
        .watchAllActivePayments()
        .map((rows) => rows.map(_mapPayment).toList());
  }

  @override
  Future<List<PaylaterEntryEntity>> getOpeningBalancesForCard(
    int cardId,
  ) async {
    final rows = await _dataSource.getOpeningBalancesForCard(cardId);
    return rows.map(_mapEntry).toList();
  }

  @override
  Future<List<PaylaterEntryEntity>> getEntriesForTransaction(
    int transactionId,
  ) async {
    final rows = await _dataSource.getEntriesForTransaction(transactionId);
    return rows.map(_mapEntry).toList();
  }

  @override
  Future<void> replaceOpeningBalances({
    required int cardId,
    required List<PaylaterOpeningBalanceInput> items,
  }) async {
    try {
      await _dataSource.replaceOpeningBalances(
        cardId: cardId,
        items: items
            .map(
              (i) => (
                billingYear: i.billingYear,
                billingMonth: i.billingMonth,
                amount: i.amount,
                principalAmount: i.principalAmount,
                interestFeeAmount: i.interestFeeAmount,
                note: i.note,
              ),
            )
            .toList(),
      );
    } on Exception catch (_) {
      throw const CardFailure(
        'Gagal menyimpan saldo awal tagihan PayLater.',
      );
    }
  }

  @override
  Future<void> upsertOpeningBalanceForCycle({
    required int cardId,
    required int billingYear,
    required int billingMonth,
    required int amount,
    int? principalAmount,
    int interestFeeAmount = 0,
    String? note,
  }) async {
    try {
      await _dataSource.upsertOpeningBalanceForCycle(
        cardId: cardId,
        billingYear: billingYear,
        billingMonth: billingMonth,
        amount: amount,
        principalAmount: principalAmount,
        interestFeeAmount: interestFeeAmount,
        note: note,
      );
    } on Exception catch (_) {
      throw const CardFailure(
        'Gagal memperbarui saldo awal tagihan.',
      );
    }
  }

  @override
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
  }) async {
    try {
      await _dataSource.replaceEntriesForTransaction(
        cardId: cardId,
        transactionId: transactionId,
        title: title,
        entries: entries
            .map(
              (e) => (
                billingYear: e.billingYear,
                billingMonth: e.billingMonth,
                amount: e.amount,
                principalAmount: e.principalAmount ?? e.amount,
                interestFeeAmount: e.interestFeeAmount ?? 0,
                entryType: e.entryType.storageKey,
                installmentIndex: e.installmentIndex,
                installmentTotal: e.installmentTotal,
              ),
            )
            .toList(),
        note: note,
      );
    } on Exception catch (_) {
      throw const CardFailure(
        'Gagal memperbarui jadwal tagihan PayLater.',
      );
    }
  }

  @override
  Future<void> deleteEntriesForTransaction(int transactionId) async {
    try {
      await _dataSource.deleteEntriesForTransaction(transactionId);
    } on Exception catch (_) {
      throw const CardFailure(
        'Gagal menghapus jadwal tagihan PayLater.',
      );
    }
  }

  @override
  Future<int> addAdjustmentEntry({
    required int cardId,
    required int billingYear,
    required int billingMonth,
    required PaylaterEntryType entryType,
    required int amount,
    required String title,
    String? note,
  }) async {
    if (amount <= 0) {
      throw const CardFailure('Nominal penyesuaian harus lebih dari Rp0 ya.');
    }
    try {
      return await _dataSource.insertAdjustmentEntry(
        cardId: cardId,
        billingYear: billingYear,
        billingMonth: billingMonth,
        entryType: entryType.storageKey,
        amount: amount,
        title: title.trim().isEmpty
            ? (entryType == PaylaterEntryType.refund
                ? 'Refund / Penyesuaian'
                : 'Biaya / Admin')
            : title.trim(),
        note: note,
      );
    } on Exception catch (_) {
      throw const CardFailure(
        'Gagal menambahkan penyesuaian tagihan.',
      );
    }
  }

  @override
  Future<void> deleteEntry(int entryId) async {
    try {
      await _dataSource.deleteEntry(entryId);
    } on Exception catch (_) {
      throw const CardFailure('Gagal menghapus rincian tagihan.');
    }
  }

  @override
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
  }) async {
    if (amount <= 0) {
      throw const CardFailure('Nominal pembayaran harus lebih dari Rp0 ya.');
    }
    if (sourceCardId == paylaterCardId) {
      throw const CardFailure(
        'Dompet sumber pembayaran tidak boleh sama dengan akun PayLater.',
      );
    }
    if (interestPaid < 0) {
      throw const CardFailure('Bunga/biaya tidak boleh negatif ya.');
    }
    if (lateFee < 0) {
      throw const CardFailure('Denda tidak boleh negatif ya.');
    }
    if (lateFee > 0 && lateFeeCategoryId == null) {
      throw const CardFailure('Kategori denda belum tersedia.');
    }
    try {
      return await _dataSource.recordBillPayment(
        paylaterCardId: paylaterCardId,
        paylaterCardName: paylaterCardName,
        sourceCardId: sourceCardId,
        sourceCardName: sourceCardName,
        billingYear: billingYear,
        billingMonth: billingMonth,
        amount: amount,
        principalPaid: principalPaid,
        interestPaid: interestPaid,
        lateFee: lateFee,
        paidAt: paidAt,
        expenseCategoryId: expenseCategoryId,
        incomeCategoryId: incomeCategoryId,
        interestCategoryId: interestCategoryId,
        lateFeeCategoryId: lateFeeCategoryId,
        note: note,
      );
    } on Exception catch (_) {
      throw const CardFailure(
        'Gagal menyimpan pembayaran tagihan. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Future<void> deleteBillPayment(int paymentId) async {
    try {
      await _dataSource.deleteBillPayment(paymentId);
    } on Exception catch (_) {
      throw const CardFailure(
        'Gagal menghapus pembayaran tagihan. Coba lagi sebentar ya.',
      );
    }
  }

  PaylaterEntryEntity _mapEntry(PaylaterEntry e) {
    final hasSplit = (e.principalAmount + e.interestFeeAmount) > 0;
    return PaylaterEntryEntity(
      id: e.id,
      cardId: e.cardId,
      transactionId: e.transactionId,
      entryType: PaylaterEntryType.fromStorageKey(e.entryType),
      amount: e.amount,
      principalAmount: hasSplit ? e.principalAmount : e.amount,
      interestFeeAmount: hasSplit ? e.interestFeeAmount : 0,
      billingYear: e.billingYear,
      billingMonth: e.billingMonth,
      installmentIndex: e.installmentIndex,
      installmentTotal: e.installmentTotal,
      title: e.title,
      note: e.note,
      createdAt: e.createdAt,
      updatedAt: e.updatedAt,
    );
  }

  PaylaterPaymentEntity _mapPayment(PaylaterPayment p) {
    final hasSplit = (p.principalPaid + p.interestPaid) > 0;
    return PaylaterPaymentEntity(
      id: p.id,
      cardId: p.cardId,
      sourceCardId: p.sourceCardId,
      billingYear: p.billingYear,
      billingMonth: p.billingMonth,
      amount: p.amount,
      principalPaid: hasSplit ? p.principalPaid : p.amount,
      interestPaid: hasSplit ? p.interestPaid : 0,
      lateFee: p.lateFee,
      paidAt: p.paidAt,
      transferGroupId: p.transferGroupId,
      interestTransactionId: p.interestTransactionId,
      lateFeeTransactionId: p.lateFeeTransactionId,
      note: p.note,
      createdAt: p.createdAt,
    );
  }
}
