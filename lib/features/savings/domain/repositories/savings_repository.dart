import '../entities/savings_goal_entity.dart';

class SavingsFailure implements Exception {
  const SavingsFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract interface class SavingsRepository {
  Stream<List<SavingsGoalEntity>> watchGoals();

  Future<int> saveGoal({
    int? id,
    required String name,
    required int targetAmount,
    required int currentAmount,
    required String iconKey,
    required int colorHex,
    DateTime? targetDate,
  });

  Future<SavingsGoalEntity?> adjustAmount({
    required int id,
    required int deltaAmount,
    int? cardId,
  });

  Future<void> deleteGoal(int id);
}
