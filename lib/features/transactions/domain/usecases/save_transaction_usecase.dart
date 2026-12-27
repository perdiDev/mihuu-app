import '../entities/category_entity.dart';
import '../entities/transaction_split_entity.dart';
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
    required int cardId,
    required DateTime occurredAt,
    String? note,
    String? tag,
    String? imagePath,
    String? mood,
    List<TransactionSplitEntity> splits = const [],
    List<PaylaterEntryDraft>? paylaterEntries,
    bool clearPaylaterEntries = false,
    bool isEn = false,
  }) async {
    final trimmedTitle = title.trim();
    if (amount <= 0) {
      throw TransactionFailure(
        isEn
            ? 'Amount must be greater than Rp0.'
            : 'Nominal harus lebih dari Rp0 ya.',
      );
    }
    if (categoryId <= 0) {
      throw TransactionFailure(
        isEn ? 'Please choose a category first.' : 'Pilih kategori dulu ya.',
      );
    }
    if (cardId <= 0) {
      throw TransactionFailure(
        isEn ? 'Please choose a card first.' : 'Pilih kartu dulu ya.',
      );
    }

    final normalizedNote = note?.trim();
    final noteValue = (normalizedNote == null || normalizedNote.isEmpty)
        ? null
        : normalizedNote;

    final normalizedTag = tag?.trim();
    final tagValue = (normalizedTag == null || normalizedTag.isEmpty)
        ? null
        : normalizedTag;

    final normalizedImagePath = imagePath?.trim();
    final imagePathValue =
        (normalizedImagePath == null || normalizedImagePath.isEmpty)
            ? null
            : normalizedImagePath;

    final normalizedMood = mood?.trim();
    final moodValue =
        (normalizedMood == null || normalizedMood.isEmpty)
            ? null
            : normalizedMood;

    if (splits.isNotEmpty) {
      var splitTotal = 0;
      for (final split in splits) {
        if (split.categoryId <= 0) {
          throw TransactionFailure(
            isEn
                ? 'Choose a category for each split item.'
                : 'Pilih kategori untuk setiap bagian split ya.',
          );
        }
        if (split.amount <= 0) {
          throw TransactionFailure(
            isEn
                ? 'Each split item amount must be greater than Rp0.'
                : 'Nominal tiap bagian split harus lebih dari Rp0 ya.',
          );
        }
        splitTotal += split.amount;
      }
      if (splitTotal != amount) {
        throw TransactionFailure(
          isEn
              ? 'Split total does not match the transaction amount.'
              : 'Total pecahan split belum cocok dengan nominal transaksi.',
        );
      }
    }

    if (id != null) {
      await _repository.updateTransaction(
        id: id,
        title: trimmedTitle,
        amount: amount,
        type: type,
        categoryId: categoryId,
        cardId: cardId,
        occurredAt: occurredAt,
        note: noteValue,
        tag: tagValue,
        imagePath: imagePathValue,
        mood: moodValue,
        splits: splits,
        paylaterEntries: paylaterEntries,
        clearPaylaterEntries: clearPaylaterEntries,
      );
      return id;
    }

    return _repository.saveTransaction(
      title: trimmedTitle,
      amount: amount,
      type: type,
      categoryId: categoryId,
      cardId: cardId,
      occurredAt: occurredAt,
      note: noteValue,
      tag: tagValue,
      imagePath: imagePathValue,
      mood: moodValue,
      splits: splits,
      paylaterEntries: paylaterEntries,
    );
  }
}
