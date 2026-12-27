import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../entities/card_entity.dart';

class WalletTransferPreview {
  const WalletTransferPreview({
    required this.fromBefore,
    required this.fromAfter,
    required this.toBefore,
    required this.toAfter,
    required this.totalDebit,
    required this.isInsufficientBalance,
    required this.maxTransferableAmount,
  });

  final int fromBefore;
  final int fromAfter;
  final int toBefore;
  final int toAfter;
  final int totalDebit;
  final bool isInsufficientBalance;
  final int maxTransferableAmount;
}

class ExecuteWalletTransferUseCase {
  const ExecuteWalletTransferUseCase(this._repository);

  final TransactionRepository _repository;

  static WalletTransferPreview computePreview({
    required int fromBalance,
    required int toBalance,
    required int amount,
    required int adminFee,
  }) {
    final safeAmount = amount > 0 ? amount : 0;
    final safeFee = adminFee > 0 ? adminFee : 0;
    final totalDebit = safeAmount + safeFee;
    final fromAfter = fromBalance - totalDebit;
    final toAfter = toBalance + safeAmount;
    final maxTransferable = fromBalance - safeFee;
    return WalletTransferPreview(
      fromBefore: fromBalance,
      fromAfter: fromAfter,
      toBefore: toBalance,
      toAfter: toAfter,
      totalDebit: totalDebit,
      isInsufficientBalance: fromAfter < 0,
      maxTransferableAmount: maxTransferable > 0 ? maxTransferable : 0,
    );
  }

  static bool isCashWithdrawal({
    required CardType fromKind,
    required CardType toKind,
  }) {
    return fromKind == CardType.bank && toKind == CardType.cash;
  }

  Future<String> call({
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
    if (fromCardId == toCardId) {
      throw const TransactionFailure(
        'Dompet asal dan tujuan tidak boleh sama.',
      );
    }
    if (amount <= 0) {
      throw const TransactionFailure(
        'Masukkan nominal transfer lebih dari Rp0.',
      );
    }
    if (adminFee < 0) {
      throw const TransactionFailure(
        'Biaya admin tidak boleh negatif.',
      );
    }
    if (adminFee > 0 && adminFeeCategoryId == null) {
      throw const TransactionFailure(
        'Kategori biaya admin belum siap.',
      );
    }

    return _repository.saveWalletTransfer(
      fromCardId: fromCardId,
      toCardId: toCardId,
      amount: amount,
      expenseCategoryId: expenseCategoryId,
      incomeCategoryId: incomeCategoryId,
      occurredAt: occurredAt,
      outgoingTitle: outgoingTitle,
      incomingTitle: incomingTitle,
      outgoingNote: outgoingNote,
      incomingNote: incomingNote,
      adminFee: adminFee,
      adminFeeCategoryId: adminFeeCategoryId,
      adminFeeTitle: adminFeeTitle,
      adminFeeNote: adminFeeNote,
    );
  }

  Future<WalletTransferRecord?> loadByGroupId(String transferGroupId) {
    return _repository.getWalletTransferByGroupId(transferGroupId);
  }

  Future<void> update({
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
    if (fromCardId == toCardId) {
      throw const TransactionFailure(
        'Dompet asal dan tujuan tidak boleh sama.',
      );
    }
    if (amount <= 0) {
      throw const TransactionFailure(
        'Masukkan nominal transfer lebih dari Rp0.',
      );
    }
    if (adminFee < 0) {
      throw const TransactionFailure(
        'Biaya admin tidak boleh negatif.',
      );
    }
    if (adminFee > 0 && adminFeeCategoryId == null) {
      throw const TransactionFailure(
        'Kategori biaya admin belum siap.',
      );
    }

    return _repository.updateWalletTransfer(
      transferGroupId: transferGroupId,
      fromCardId: fromCardId,
      toCardId: toCardId,
      amount: amount,
      expenseCategoryId: expenseCategoryId,
      incomeCategoryId: incomeCategoryId,
      occurredAt: occurredAt,
      outgoingTitle: outgoingTitle,
      incomingTitle: incomingTitle,
      outgoingNote: outgoingNote,
      incomingNote: incomingNote,
      adminFee: adminFee,
      adminFeeCategoryId: adminFeeCategoryId,
      adminFeeTitle: adminFeeTitle,
      adminFeeNote: adminFeeNote,
    );
  }
}
