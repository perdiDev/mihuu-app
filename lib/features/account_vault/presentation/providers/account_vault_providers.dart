import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/repositories/account_vault_repository.dart';
import '../../domain/entities/favorite_account_entity.dart';

final accountVaultRepositoryProvider = Provider<AccountVaultRepository>((ref) {
  return AccountVaultRepository(ref.watch(appDatabaseProvider));
});

final favoriteAccountsProvider =
    StreamProvider<List<FavoriteAccountEntity>>((ref) {
  return ref.watch(accountVaultRepositoryProvider).watchAccounts();
});
