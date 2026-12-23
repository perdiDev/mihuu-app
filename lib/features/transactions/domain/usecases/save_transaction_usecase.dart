import '../entities/category_entity.dart';
import '../repositories/transaction_repository.dart';

class SaveTransactionUseCase {
  const SaveTransactionUseCase(this._repository);

  final TransactionRepository _repository;

  Future<int> call({
    int? id,
    required String title,
    required int amount,
    required TransactionKind type,
    required int categoryId,
    required DateTime occurredAt,
    String? note,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw const TransactionFailure('Judul transaksi wajib diisi ya.');
    }
    if (amount <= 0) {
      throw const TransactionFailure('Nominal harus lebih dari Rp0 ya.');
    }
    if (categoryId <= 0) {
      throw const TransactionFailure('Pilih kategori dulu ya.');
    }

    final normalizedNote = note?.trim();
    final noteValue = (normalizedNote == null || normalizedNote.isEmpty)
        ? null
        : normalizedNote;

    if (id != null) {
      await _repository.updateTransaction(
        id: id,
        title: trimmedTitle,
        amount: amount,
        type: type,
        categoryId: categoryId,
        occurredAt: occurredAt,
        note: noteValue,
      );
      return id;
    }

    return _repository.saveTransaction(
      title: trimmedTitle,
      amount: amount,
      type: type,
      categoryId: categoryId,
      occurredAt: occurredAt,
      note: noteValue,
    );
  }
}
