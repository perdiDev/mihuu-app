import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

class CardTotalsRow {
  const CardTotalsRow({
    required this.cardId,
    required this.totalIncome,
    required this.totalExpense,
  });

  final int cardId;
  final int totalIncome;
  final int totalExpense;
}

class CardLocalDataSource {
  const CardLocalDataSource(this._db);

  final AppDatabase _db;

  Stream<List<Card>> watchCards() {
    final query = _db.select(_db.cards)
      ..orderBy([
        (c) => OrderingTerm.desc(c.isDefault),
        (c) => OrderingTerm.asc(c.id),
      ]);
    return query.watch();
  }

  Stream<List<CardTotalsRow>> watchCardTransactionTotals() {
    return _db
        .customSelect(
          '''
          SELECT
            card_id,
            COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END), 0) AS total_income,
            COALESCE(SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END), 0) AS total_expense
          FROM transactions
          WHERE deleted_at IS NULL
          GROUP BY card_id
          ''',
          readsFrom: {_db.transactions},
        )
        .watch()
        .map(
          (rows) => rows
              .map(
                (row) => CardTotalsRow(
                  cardId: row.read<int>('card_id'),
                  totalIncome: row.read<int>('total_income'),
                  totalExpense: row.read<int>('total_expense'),
                ),
              )
              .toList(),
        );
  }

  Future<int> insertCard({
    required String name,
    required CardKind kind,
    required int initialBalance,
    int creditLimit = 0,
    int? billingDay,
    int? dueDay,
    required int colorHex,
    required String iconKey,
    bool isHidden = false,
  }) {
    final now = DateTime.now().toUtc();
    return _db.into(_db.cards).insert(
          CardsCompanion.insert(
            name: name,
            kind: kind,
            initialBalance: Value(initialBalance),
            creditLimit: Value(creditLimit),
            billingDay: Value(billingDay),
            dueDay: Value(dueDay),
            colorHex: colorHex,
            iconKey: iconKey,
            isHidden: Value(isHidden),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  Future<int> updateCard({
    required int id,
    required String name,
    required CardKind kind,
    required int initialBalance,
    int creditLimit = 0,
    int? billingDay,
    int? dueDay,
    required int colorHex,
    required String iconKey,
    bool isHidden = false,
  }) {
    final now = DateTime.now().toUtc();
    final query = _db.update(_db.cards)..where((c) => c.id.equals(id));
    return query.write(
      CardsCompanion(
        name: Value(name),
        kind: Value(kind),
        initialBalance: Value(initialBalance),
        creditLimit: Value(creditLimit),
        billingDay: Value(billingDay),
        dueDay: Value(dueDay),
        colorHex: Value(colorHex),
        iconKey: Value(iconKey),
        isHidden: Value(isHidden),
        updatedAt: Value(now),
      ),
    );
  }

  Future<int> countCards() async {
    final countExp = _db.cards.id.count();
    final query = _db.selectOnly(_db.cards)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<int> countTransactionsForCard(int cardId) async {
    final countExp = _db.transactions.id.count();
    final query = _db.selectOnly(_db.transactions)
      ..addColumns([countExp])
      ..where(_db.transactions.cardId.equals(cardId));
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<int> countActiveTransactionsForCard(int cardId) async {
    final countExp = _db.transactions.id.count();
    final query = _db.selectOnly(_db.transactions)
      ..addColumns([countExp])
      ..where(
        _db.transactions.cardId.equals(cardId) &
            _db.transactions.deletedAt.isNull(),
      );
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<int> countPaylaterEntriesForCard(int cardId) async {
    final countExp = _db.paylaterEntries.id.count();
    final query = _db.selectOnly(_db.paylaterEntries)
      ..addColumns([countExp])
      ..where(_db.paylaterEntries.cardId.equals(cardId));
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<bool> setDefaultCard(int id) async {
    return _db.transaction(() async {
      final existsQuery = _db.select(_db.cards)..where((c) => c.id.equals(id));
      final existing = await existsQuery.getSingleOrNull();
      if (existing == null) return false;

      final now = DateTime.now().toUtc();
      await _db.update(_db.cards).write(
            const CardsCompanion(
              isDefault: Value(false),
            ),
          );
      final targetQuery = _db.update(_db.cards)..where((c) => c.id.equals(id));
      await targetQuery.write(
        CardsCompanion(
          isDefault: const Value(true),
          updatedAt: Value(now),
        ),
      );
      return true;
    });
  }

  Future<int> setCardHidden({
    required int id,
    required bool isHidden,
  }) {
    final now = DateTime.now().toUtc();
    final query = _db.update(_db.cards)..where((c) => c.id.equals(id));
    return query.write(
      CardsCompanion(
        isHidden: Value(isHidden),
        updatedAt: Value(now),
      ),
    );
  }

  Future<int> deleteCard(int id) {
    return _db.transaction(() async {
      final target = await (_db.select(_db.cards)
            ..where((c) => c.id.equals(id)))
          .getSingleOrNull();
      if (target == null) return 0;

      final deleted =
          await (_db.delete(_db.cards)..where((c) => c.id.equals(id))).go();
      if (deleted > 0 && target.isDefault) {
        final remaining = await (_db.select(_db.cards)
              ..orderBy([(c) => OrderingTerm.asc(c.id)]))
            .get();
        final nextDefault = remaining
                .where((c) => c.kind != CardKind.paylater)
                .firstOrNull ??
            remaining.firstOrNull;
        if (nextDefault != null) {
          await (_db.update(_db.cards)
                ..where((c) => c.id.equals(nextDefault.id)))
              .write(
            CardsCompanion(
              isDefault: const Value(true),
              updatedAt: Value(DateTime.now().toUtc()),
            ),
          );
        }
      }
      return deleted;
    });
  }
}
