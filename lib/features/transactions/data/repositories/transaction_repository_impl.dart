import '../../../../core/database/app_database.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/transaction_split_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_local_datasource.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  const TransactionRepositoryImpl(this._dataSource);

  final TransactionLocalDataSource _dataSource;

  @override
  Stream<List<TransactionEntity>> watchTransactionsByMonth({
    required int year,
    required int month,
  }) {
    return _dataSource
        .watchTransactionsByMonth(year: year, month: month)
        .map((rows) => rows.map(_mapTransactionRow).toList());
  }

  @override
  Stream<List<CategoryEntity>> watchCategoriesByType(TransactionKind type) {
    return _dataSource
        .watchCategoriesByType(_toDbType(type))
        .map((rows) => rows.map(_mapCategory).toList());
  }

  @override
  Future<int> saveTransaction({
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
    bool isWorthIt = false,
    List<TransactionSplitEntity> splits = const [],
    List<PaylaterEntryDraft>? paylaterEntries,
  }) async {
    try {
      return await _dataSource.insertTransaction(
        title: title,
        amount: amount,
        type: _toDbType(type),
        categoryId: categoryId,
        cardId: cardId,
        occurredAt: occurredAt,
        note: note,
        tag: tag,
        imagePath: imagePath,
        mood: mood,
        isWorthIt: isWorthIt,
        splits: splits
            .map((s) => (categoryId: s.categoryId, amount: s.amount, note: s.note))
            .toList(),
        paylaterEntries: paylaterEntries,
      );
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal menyimpan transaksi. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Future<void> updateTransaction({
    required int id,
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
    bool? isWorthIt,
    List<TransactionSplitEntity> splits = const [],
    List<PaylaterEntryDraft>? paylaterEntries,
    bool clearPaylaterEntries = false,
  }) async {
    try {
      final updatedCount = await _dataSource.updateTransaction(
        id: id,
        title: title,
        amount: amount,
        type: _toDbType(type),
        categoryId: categoryId,
        cardId: cardId,
        occurredAt: occurredAt,
        note: note,
        tag: tag,
        imagePath: imagePath,
        mood: mood,
        isWorthIt: isWorthIt,
        splits: splits
            .map((s) => (categoryId: s.categoryId, amount: s.amount, note: s.note))
            .toList(),
        paylaterEntries: paylaterEntries,
        clearPaylaterEntries: clearPaylaterEntries,
      );
      if (updatedCount == 0) {
        throw const TransactionFailure('Transaksi tidak ditemukan.');
      }
    } on TransactionFailure {
      rethrow;
    } on StateError catch (e) {
      if (e.message == 'paylater_payment_locked') {
        throw const TransactionFailure(
          'Pembayaran PayLater tidak bisa diedit dari form transaksi biasa. Kelola lewat detail PayLater ya.',
        );
      }
      throw const TransactionFailure(
        'Gagal memperbarui transaksi. Coba lagi sebentar ya.',
      );
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal memperbarui transaksi. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Future<void> setWorthIt(int id, {required bool isWorthIt}) async {
    try {
      final updatedCount =
          await _dataSource.setTransactionWorthIt(id, isWorthIt: isWorthIt);
      if (updatedCount == 0) {
        throw const TransactionFailure('Transaksi tidak ditemukan.');
      }
    } on TransactionFailure {
      rethrow;
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal memperbarui status Worth It.',
      );
    }
  }

  @override
  Future<void> setPinned(int id, {required bool isPinned}) async {
    try {
      if (isPinned) {
        final pinnedCount = await _dataSource.countPinnedTransactions();
        if (pinnedCount >= 3) {
          throw const TransactionFailure(
            'Maksimal 3 transaksi bisa disematkan sekaligus ya.',
          );
        }
      }
      final updatedCount =
          await _dataSource.setTransactionPinned(id, isPinned: isPinned);
      if (updatedCount == 0) {
        throw const TransactionFailure('Transaksi tidak ditemukan.');
      }
    } on TransactionFailure {
      rethrow;
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal menyematkan transaksi.',
      );
    }
  }

  @override
  Future<void> setPostPurchaseRating(int id, {required String rating}) async {
    try {
      final updatedCount =
          await _dataSource.setPostPurchaseRating(id, rating: rating);
      if (updatedCount == 0) {
        throw const TransactionFailure('Transaksi tidak ditemukan.');
      }
    } on TransactionFailure {
      rethrow;
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal menyimpan evaluasi pembelian.',
      );
    }
  }

  @override
  Future<String> saveWalletTransfer({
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
  }) async {
    try {
      return await _dataSource.insertWalletTransfer(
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
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal menyimpan transfer. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Future<WalletTransferRecord?> getWalletTransferByGroupId(
    String transferGroupId,
  ) async {
    try {
      final result =
          await _dataSource.getWalletTransferByGroupId(transferGroupId);
      if (result == null) return null;
      return WalletTransferRecord(
        transferGroupId: transferGroupId,
        outgoingTxId: result.outgoing.id,
        incomingTxId: result.incoming.id,
        adminFeeTxId: result.adminFee?.id,
        fromCardId: result.outgoing.cardId,
        toCardId: result.incoming.cardId,
        amount: result.outgoing.amount,
        adminFee: result.adminFee?.amount ?? 0,
        occurredAt: result.outgoing.occurredAt.toLocal(),
        note: result.outgoing.note,
      );
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal memuat data transfer. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Future<void> updateWalletTransfer({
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
  }) async {
    try {
      await _dataSource.updateWalletTransfer(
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
    } on StateError catch (e) {
      if (e.message == 'paylater_payment_locked') {
        throw const TransactionFailure(
          'Pembayaran PayLater tidak bisa diubah dari sini. Kelola lewat detail PayLater ya.',
        );
      }
      if (e.message == 'transfer_not_found') {
        throw const TransactionFailure('Data transfer tidak ditemukan.');
      }
      throw const TransactionFailure(
        'Gagal memperbarui transfer. Coba lagi sebentar ya.',
      );
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal memperbarui transfer. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Future<void> deleteTransaction(int id) async {
    try {
      final deletedCount = await _dataSource.deleteTransaction(id);
      if (deletedCount == 0) {
        throw const TransactionFailure('Transaksi tidak ditemukan.');
      }
    } on TransactionFailure {
      rethrow;
    } on StateError catch (e) {
      if (e.message == 'paylater_payment_locked') {
        throw const TransactionFailure(
          'Pembayaran PayLater tidak bisa dihapus dari riwayat biasa. Kelola lewat detail PayLater ya.',
        );
      }
      throw const TransactionFailure(
        'Gagal menghapus transaksi. Coba lagi sebentar ya.',
      );
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal menghapus transaksi. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Stream<List<TransactionEntity>> watchTransactionsInRange({
    required DateTime start,
    required DateTime end,
  }) {
    return _dataSource
        .watchTransactionsInRange(start: start, end: end)
        .map((rows) => rows.map(_mapTransactionRow).toList());
  }

  @override
  Stream<List<TransactionEntity>> watchTrashTransactions() {
    return _dataSource
        .watchTrashTransactions()
        .map((rows) => rows.map(_mapTransactionRow).toList());
  }

  @override
  Future<void> restoreTransaction(int id) async {
    try {
      final updatedCount = await _dataSource.restoreTransaction(id);
      if (updatedCount == 0) {
        throw const TransactionFailure('Transaksi tidak ditemukan di sampah.');
      }
    } on TransactionFailure {
      rethrow;
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal memulihkan transaksi. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Future<void> permanentlyDeleteTransaction(int id) async {
    try {
      final deletedCount = await _dataSource.permanentlyDeleteTransaction(id);
      if (deletedCount == 0) {
        throw const TransactionFailure('Transaksi tidak ditemukan di sampah.');
      }
    } on TransactionFailure {
      rethrow;
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal menghapus permanen transaksi.',
      );
    }
  }

  @override
  Future<int> purgeExpiredTrash({int retentionDays = 30}) async {
    try {
      return await _dataSource.purgeExpiredTrash(retentionDays: retentionDays);
    } on Exception catch (_) {
      return 0;
    }
  }

  @override
  Future<List<TransactionEntity>> findRecentDuplicates({
    required int amount,
    required int categoryId,
    required DateTime referenceTime,
    int withinMinutes = 15,
  }) async {
    try {
      final rows = await _dataSource.findRecentDuplicates(
        amount: amount,
        categoryId: categoryId,
        referenceTime: referenceTime,
        withinMinutes: withinMinutes,
      );
      return rows.map(_mapTransactionRow).toList();
    } on Exception catch (_) {
      return const [];
    }
  }

  @override
  Future<int> mergeCategories({
    required int sourceCategoryId,
    required int targetCategoryId,
  }) async {
    if (sourceCategoryId == targetCategoryId) {
      throw const TransactionFailure(
        'Pilih dua kategori yang berbeda ya.',
      );
    }
    try {
      return await _dataSource.mergeCategories(
        sourceCategoryId: sourceCategoryId,
        targetCategoryId: targetCategoryId,
      );
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal menggabungkan kategori. Riwayatmu tetap aman.',
      );
    }
  }

  TransactionEntity _mapTransactionRow(TransactionWithCategoryRow row) {
    final t = row.transaction;
    final c = row.category;
    final card = row.card;
    return TransactionEntity(
      id: t.id,
      title: t.title,
      amount: t.amount,
      type: _toDomainType(t.type),
      nature: t.nature,
      categoryId: t.categoryId,
      cardId: t.cardId,
      occurredAt: t.occurredAt,
      note: t.note,
      tag: t.tag,
      transferGroupId: t.transferGroupId,
      imagePath: t.imagePath,
      mood: t.mood,
      isWorthIt: t.isWorthIt,
      isPinned: t.isPinned,
      postPurchaseRating: t.postPurchaseRating,
      deletedAt: t.deletedAt,
      createdAt: t.createdAt,
      categoryName: c.name,
      categoryIconKey: c.iconKey,
      categoryColorHex: c.colorHex,
      cardName: card.name,
      cardIconKey: card.iconKey,
      cardColorHex: card.colorHex,
      splits: row.splits
          .map(
            (s) => TransactionSplitEntity(
              id: s.split.id,
              categoryId: s.split.categoryId,
              amount: s.split.amount,
              note: s.split.note,
              categoryName: s.category.name,
              categoryIconKey: s.category.iconKey,
              categoryColorHex: s.category.colorHex,
            ),
          )
          .toList(),
    );
  }

  CategoryEntity _mapCategory(Category c) {
    return CategoryEntity(
      id: c.id,
      name: c.name,
      description: c.description,
      type: _toDomainType(c.type),
      iconKey: c.iconKey,
      colorHex: c.colorHex,
      isDefault: c.isDefault,
    );
  }

  TransactionType _toDbType(TransactionKind type) {
    return switch (type) {
      TransactionKind.income => TransactionType.income,
      TransactionKind.expense => TransactionType.expense,
    };
  }

  TransactionKind _toDomainType(TransactionType type) {
    return switch (type) {
      TransactionType.income => TransactionKind.income,
      TransactionType.expense => TransactionKind.expense,
    };
  }
}
