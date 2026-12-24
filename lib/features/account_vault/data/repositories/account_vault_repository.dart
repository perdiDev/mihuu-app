import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/favorite_account_entity.dart';

class AccountVaultRepository {
  const AccountVaultRepository(this._db);

  final AppDatabase _db;

  Stream<List<FavoriteAccountEntity>> watchAccounts() {
    final query = _db.select(_db.favoriteAccounts)
      ..orderBy([
        (a) => OrderingTerm.asc(a.category),
        (a) => OrderingTerm.asc(a.label),
      ]);
    return query.watch().map((rows) => rows.map(_map).toList());
  }

  Future<int> addAccount({
    required String label,
    required FavoriteAccountCategory category,
    required String providerName,
    required String accountNumber,
    String? accountHolder,
    String? notes,
  }) {
    return _db.into(_db.favoriteAccounts).insert(
          FavoriteAccountsCompanion.insert(
            label: label.trim(),
            category: Value(category.key),
            providerName: providerName.trim(),
            accountNumber: accountNumber.trim(),
            accountHolder: Value(
              accountHolder?.trim().isEmpty ?? true
                  ? null
                  : accountHolder!.trim(),
            ),
            notes: Value(notes?.trim().isEmpty ?? true ? null : notes!.trim()),
          ),
        );
  }

  Future<void> deleteAccount(int id) async {
    await (_db.delete(_db.favoriteAccounts)..where((a) => a.id.equals(id)))
        .go();
  }

  FavoriteAccountEntity _map(FavoriteAccount row) {
    return FavoriteAccountEntity(
      id: row.id,
      label: row.label,
      category: FavoriteAccountCategory.fromKey(row.category),
      providerName: row.providerName,
      accountNumber: row.accountNumber,
      accountHolder: row.accountHolder,
      notes: row.notes,
      createdAt: row.createdAt,
    );
  }
}
