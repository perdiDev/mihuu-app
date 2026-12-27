import 'savings_entry_type.dart';

class SavingsEntryEntity {
  const SavingsEntryEntity({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.type,
    this.cardId,
    this.transactionId,
    required this.occurredAt,
    this.note,
    required this.createdAt,
  });

  final int id;
  final int goalId;
  final int amount;
  final SavingsEntryType type;
  final int? cardId;
  final int? transactionId;
  final DateTime occurredAt;
  final String? note;
  final DateTime createdAt;

  bool get isDeposit => type == SavingsEntryType.deposit;
  bool get isWithdraw => type == SavingsEntryType.withdraw;
}
