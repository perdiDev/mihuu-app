import '../entities/card_entity.dart';
import '../repositories/card_repository.dart';

class SaveCardUseCase {
  const SaveCardUseCase(this._repository);

  final CardRepository _repository;

  Future<int> call({
    int? id,
    required String name,
    required CardType kind,
    required int initialBalance,
    int creditLimit = 0,
    int? billingDay,
    int? dueDay,
    required int colorHex,
    required String iconKey,
    bool isHidden = false,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const CardFailure('Nama kartu wajib diisi ya.');
    }
    if (trimmedName.length > 60) {
      throw const CardFailure('Nama kartu maksimal 60 karakter ya.');
    }
    if (initialBalance < 0) {
      throw const CardFailure('Saldo awal tidak boleh negatif ya.');
    }

    final isPaylater = kind == CardType.paylater;
    final effectiveCreditLimit = isPaylater ? creditLimit : 0;
    final effectiveBillingDay = isPaylater ? billingDay : null;
    final effectiveDueDay = isPaylater ? dueDay : null;
    final effectiveInitialBalance = isPaylater ? 0 : initialBalance;

    if (isPaylater) {
      if (effectiveCreditLimit <= 0) {
        throw const CardFailure('Limit kredit PayLater harus lebih dari Rp0 ya.');
      }
      if (effectiveBillingDay == null ||
          effectiveBillingDay < 1 ||
          effectiveBillingDay > 31) {
        throw const CardFailure('Tanggal cetak/cutoff harus antara 1 sampai 31.');
      }
      if (effectiveDueDay == null ||
          effectiveDueDay < 1 ||
          effectiveDueDay > 31) {
        throw const CardFailure('Tanggal jatuh tempo harus antara 1 sampai 31.');
      }
    }

    if (id != null) {
      await _repository.updateCard(
        id: id,
        name: trimmedName,
        kind: kind,
        initialBalance: effectiveInitialBalance,
        creditLimit: effectiveCreditLimit,
        billingDay: effectiveBillingDay,
        dueDay: effectiveDueDay,
        colorHex: colorHex,
        iconKey: iconKey,
        isHidden: isHidden,
      );
      return id;
    }

    return _repository.saveCard(
      name: trimmedName,
      kind: kind,
      initialBalance: effectiveInitialBalance,
      creditLimit: effectiveCreditLimit,
      billingDay: effectiveBillingDay,
      dueDay: effectiveDueDay,
      colorHex: colorHex,
      iconKey: iconKey,
      isHidden: isHidden,
    );
  }
}
