import '../../../transactions/domain/entities/category_entity.dart';

enum RecurringPeriod {
  daily('Harian'),
  weekly('Mingguan'),
  monthly('Bulanan'),
  yearly('Tahunan');

  const RecurringPeriod(this.label);
  final String label;
}

class RecurringTransactionEntity {
  const RecurringTransactionEntity({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.cardId,
    required this.frequency,
    required this.nextDueDate,
    this.lastRunDate,
    required this.isActive,
    this.note,
    required this.createdAt,
  });

  final int id;
  final String title;
  final int amount;
  final TransactionKind type;
  final int categoryId;
  final int cardId;
  final RecurringPeriod frequency;
  final DateTime nextDueDate;
  final DateTime? lastRunDate;
  final bool isActive;
  final String? note;
  final DateTime createdAt;

  /// Pure deterministic next due date calculation.
  ///
  /// Pass [anchorDay] (e.g. the original day-of-month `31`) so monthly/yearly
  /// schedules snap back after shorter months instead of drifting permanently.
  static DateTime advanceDate(
    DateTime date,
    RecurringPeriod period, {
    int? anchorDay,
  }) {
    final targetDay = anchorDay ?? date.day;
    return switch (period) {
      RecurringPeriod.daily => DateTime(date.year, date.month, date.day + 1),
      RecurringPeriod.weekly => DateTime(date.year, date.month, date.day + 7),
      RecurringPeriod.monthly => _addOneMonthClamped(date, targetDay),
      RecurringPeriod.yearly => _addOneYearClamped(date, targetDay),
    };
  }

  static DateTime _addOneMonthClamped(DateTime date, int targetDay) {
    final nextYear = date.month == 12 ? date.year + 1 : date.year;
    final nextMonth = date.month == 12 ? 1 : date.month + 1;
    final lastDay = DateTime(nextYear, nextMonth + 1, 0).day;
    final day = targetDay > lastDay ? lastDay : targetDay;
    return DateTime(nextYear, nextMonth, day);
  }

  static DateTime _addOneYearClamped(DateTime date, int targetDay) {
    final nextYear = date.year + 1;
    final lastDay = DateTime(nextYear, date.month + 1, 0).day;
    final day = targetDay > lastDay ? lastDay : targetDay;
    return DateTime(nextYear, date.month, day);
  }
}
