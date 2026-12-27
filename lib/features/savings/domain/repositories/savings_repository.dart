import '../entities/savings_entry_entity.dart';
import '../entities/savings_goal_entity.dart';

class SavingsFailure implements Exception {
  const SavingsFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract interface class SavingsRepository {
  Stream<List<SavingsGoalEntity>> watchGoals();

  Stream<List<SavingsEntryEntity>> watchEntries(int goalId);

  Future<int> saveGoal({
    int? id,
    required String name,
    required int targetAmount,
    required int currentAmount,
    required String iconKey,
    required int colorHex,
    int? defaultCardId,
    DateTime? targetDate,
  });

  Future<SavingsGoalEntity?> adjustAmount({
    required int id,
    required int deltaAmount,
    int? cardId,
    String? note,
  });

  Future<void> deleteGoal(int id);
}
