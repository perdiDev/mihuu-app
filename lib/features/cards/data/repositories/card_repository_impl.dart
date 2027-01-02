import '../../../../core/database/app_database.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/repositories/card_repository.dart';
import '../datasources/card_local_datasource.dart';

class CardRepositoryImpl implements CardRepository {
  const CardRepositoryImpl(this._dataSource);

  final CardLocalDataSource _dataSource;

  @override
  Stream<List<CardEntity>> watchCards() {
    return _dataSource.watchCards().map((rows) => rows.map(_mapCard).toList());
  }

  @override
  Stream<List<CardTransactionTotals>> watchCardTransactionTotals() {
    return _dataSource.watchCardTransactionTotals().map(
          (rows) => rows
              .map(
                (row) => CardTransactionTotals(
                  cardId: row.cardId,
                  totalIncome: row.totalIncome,
                  totalExpense: row.totalExpense,
                ),
              )
              .toList(),
        );
  }

  @override
  Future<int> saveCard({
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
    try {
      return await _dataSource.insertCard(
        name: name,
        kind: _toDbKind(kind),
        initialBalance: initialBalance,
        creditLimit: creditLimit,
        billingDay: billingDay,
        dueDay: dueDay,
        colorHex: colorHex,
        iconKey: iconKey,
        isHidden: isHidden,
      );
    } on Exception catch (_) {
      throw const CardFailure(
        'Gagal menyimpan kartu. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Future<void> updateCard({
    required int id,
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
    try {
      final updatedCount = await _dataSource.updateCard(
        id: id,
        name: name,
        kind: _toDbKind(kind),
        initialBalance: initialBalance,
        creditLimit: creditLimit,
        billingDay: billingDay,
        dueDay: dueDay,
        colorHex: colorHex,
        iconKey: iconKey,
        isHidden: isHidden,
      );
      if (updatedCount == 0) {
        throw const CardFailure('Kartu tidak ditemukan.');
      }
    } on CardFailure {
      rethrow;
    } on Exception catch (_) {
      throw const CardFailure(
        'Gagal memperbarui kartu. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Future<void> setDefaultCard(int id) async {
    try {
      final updated = await _dataSource.setDefaultCard(id);
      if (!updated) {
        throw const CardFailure('Kartu tidak ditemukan.');
      }
    } on CardFailure {
      rethrow;
    } on Exception catch (_) {
      throw const CardFailure(
        'Gagal menjadikan kartu sebagai utama. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Future<void> setCardHidden({
    required int id,
    required bool isHidden,
  }) async {
    try {
      final updatedCount = await _dataSource.setCardHidden(
        id: id,
        isHidden: isHidden,
      );
      if (updatedCount == 0) {
        throw const CardFailure('Kartu tidak ditemukan.');
      }
    } on CardFailure {
      rethrow;
    } on Exception catch (_) {
      throw const CardFailure(
        'Gagal memperbarui status dompet. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Future<void> deleteCard(int id) async {
    try {
      final totalCards = await _dataSource.countCards();
      if (totalCards <= 1) {
        throw const CardFailure(
          'Minimal harus ada 1 kartu aktif di Mihuu ya.',
        );
      }
      final txCount = await _dataSource.countTransactionsForCard(id);
      if (txCount > 0) {
        final activeTxCount =
            await _dataSource.countActiveTransactionsForCard(id);
        if (activeTxCount == 0) {
          throw const CardFailure(
            'Kartu masih punya transaksi di Sampah. Kosongkan Sampah terlebih dulu ya.',
          );
        }
        throw const CardFailure(
          'Kartu masih memiliki transaksi. Pindahkan atau hapus transaksinya dulu ya.',
        );
      }
      final paylaterCount = await _dataSource.countPaylaterEntriesForCard(id);
      if (paylaterCount > 0) {
        throw const CardFailure(
          'Kartu PayLater masih memiliki saldo tagihan awal/cicilan. Hapus tagihannya dulu ya.',
        );
      }
      final deletedCount = await _dataSource.deleteCard(id);
      if (deletedCount == 0) {
        throw const CardFailure('Kartu tidak ditemukan.');
      }
    } on CardFailure {
      rethrow;
    } on Exception catch (_) {
      throw const CardFailure(
        'Gagal menghapus kartu. Coba lagi sebentar ya.',
      );
    }
  }

  CardEntity _mapCard(Card c) {
    return CardEntity(
      id: c.id,
      name: c.name,
      kind: _toDomainKind(c.kind),
      initialBalance: c.initialBalance,
      creditLimit: c.creditLimit,
      billingDay: c.billingDay,
      dueDay: c.dueDay,
      colorHex: c.colorHex,
      iconKey: c.iconKey,
      isDefault: c.isDefault,
      isHidden: c.isHidden,
      createdAt: c.createdAt,
      updatedAt: c.updatedAt,
    );
  }

  CardKind _toDbKind(CardType kind) {
    return switch (kind) {
      CardType.cash => CardKind.cash,
      CardType.savings => CardKind.savings,
      CardType.bank => CardKind.bank,
      CardType.ewallet => CardKind.ewallet,
      CardType.paylater => CardKind.paylater,
      CardType.other => CardKind.other,
    };
  }

  CardType _toDomainKind(CardKind kind) {
    return switch (kind) {
      CardKind.cash => CardType.cash,
      CardKind.savings => CardType.savings,
      CardKind.bank => CardType.bank,
      CardKind.ewallet => CardType.ewallet,
      CardKind.paylater => CardType.paylater,
      CardKind.other => CardType.other,
    };
  }
}
