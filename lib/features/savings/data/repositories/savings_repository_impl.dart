import '../../../../core/database/app_database.dart';
import '../../domain/entities/savings_entry_entity.dart';
import '../../domain/entities/savings_goal_entity.dart';
import '../../domain/repositories/savings_repository.dart';
import '../datasources/savings_local_datasource.dart';

class SavingsRepositoryImpl implements SavingsRepository {
  const SavingsRepositoryImpl(this._dataSource);
  final SavingsLocalDataSource _dataSource;

  @override
  Stream<List<SavingsGoalEntity>> watchGoals() {
    return _dataSource.watchGoals().map((rows) => rows.map(_mapGoal).toList());
  }

  @override
  Stream<List<SavingsEntryEntity>> watchEntries(int goalId) {
    return _dataSource
        .watchEntries(goalId)
        .map((rows) => rows.map(_mapEntry).toList());
  }

  @override
  Future<int> saveGoal({
    int? id,
    required String name,
    required int targetAmount,
    required int currentAmount,
    required String iconKey,
    required int colorHex,
    int? defaultCardId,
    DateTime? targetDate,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const SavingsFailure('Nama celengan wajib diisi ya.');
    }
    if (targetAmount <= 0) {
      throw const SavingsFailure('Target nominal harus lebih dari Rp0 ya.');
    }
    if (currentAmount < 0) {
      throw const SavingsFailure('Saldo awal tidak boleh minus ya.');
    }
    try {
      if (id != null) {
        await _dataSource.updateGoal(
          id: id,
          name: trimmed,
          targetAmount: targetAmount,
          currentAmount: currentAmount,
          iconKey: iconKey,
          colorHex: colorHex,
          defaultCardId: defaultCardId,
          targetDate: targetDate,
        );
        return id;
      }
      return await _dataSource.insertGoal(
        name: trimmed,
        targetAmount: targetAmount,
        currentAmount: currentAmount,
        iconKey: iconKey,
        colorHex: colorHex,
        defaultCardId: defaultCardId,
        targetDate: targetDate,
      );
    } on SavingsFailure {
      rethrow;
    } on Exception catch (_) {
      throw const SavingsFailure('Gagal menyimpan celengan. Coba lagi ya.');
    }
  }

  @override
  Future<SavingsGoalEntity?> adjustAmount({
    required int id,
    required int deltaAmount,
    int? cardId,
    String? note,
  }) async {
    if (deltaAmount == 0) return null;
    try {
      final updated = await _dataSource.adjustAmount(
        id: id,
        deltaAmount: deltaAmount,
        cardId: cardId,
        note: note,
      );
      return _mapGoal(updated);
    } on StateError catch (e) {
      switch (e.message) {
        case 'insufficient_savings_balance':
          throw const SavingsFailure(
            'Saldo celengan tidak cukup untuk ditarik.',
          );
        case 'insufficient_wallet_balance':
          throw const SavingsFailure(
            'Saldo dompet tidak cukup untuk nominal ini.',
          );
        case 'paylater_wallet_not_allowed':
          throw const SavingsFailure(
            'Dompet PayLater tidak bisa dipakai untuk tabungan.',
          );
        case 'goal_not_found':
          throw const SavingsFailure('Celengan tidak ditemukan.');
        case 'card_not_found':
          throw const SavingsFailure('Dompet yang dipilih tidak ditemukan.');
        default:
          throw const SavingsFailure('Gagal memperbarui saldo celengan.');
      }
    } on Exception catch (_) {
      throw const SavingsFailure('Gagal memperbarui saldo celengan.');
    }
  }

  @override
  Future<void> deleteGoal(int id) async {
    try {
      await _dataSource.deleteGoal(id);
    } on Exception catch (_) {
      throw const SavingsFailure('Gagal menghapus celengan.');
    }
  }

  SavingsGoalEntity _mapGoal(SavingsGoal g) {
    return SavingsGoalEntity(
      id: g.id,
      name: g.name,
      targetAmount: g.targetAmount,
      currentAmount: g.currentAmount,
      iconKey: g.iconKey,
      colorHex: g.colorHex,
      defaultCardId: g.defaultCardId,
      targetDate: g.targetDate,
      isCompleted: g.isCompleted,
      createdAt: g.createdAt,
      updatedAt: g.updatedAt,
    );
  }

  SavingsEntryEntity _mapEntry(SavingsEntry e) {
    return SavingsEntryEntity(
      id: e.id,
      goalId: e.goalId,
      amount: e.amount,
      type: e.type,
      cardId: e.cardId,
      transactionId: e.transactionId,
      occurredAt: e.occurredAt,
      note: e.note,
      createdAt: e.createdAt,
    );
  }
}
