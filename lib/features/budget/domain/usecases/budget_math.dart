import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../entities/budget_entity.dart';

DateTime localMidnight(DateTime date) =>
    DateTime(date.year, date.month, date.day);

int daysInCalendarMonth(int year, int month) =>
    DateTime(year, month + 1, 0).day;

int _daysBetween(DateTime from, DateTime to) {
  final fromUtc = DateTime.utc(from.year, from.month, from.day);
  final toUtc = DateTime.utc(to.year, to.month, to.day);
  return toUtc.difference(fromUtc).inDays;
}

String _isoDate(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

String _isoMonth(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  return '$y-$m';
}

BudgetLifecycleStatus evaluateBudgetStatus(BudgetEntity budget, DateTime now) {
  if (!budget.isActive) return BudgetLifecycleStatus.paused;
  final today = localMidnight(now);
  if (budget.startDate != null) {
    final startMidnight = localMidnight(budget.startDate!);
    if (today.isBefore(startMidnight)) {
      return BudgetLifecycleStatus.upcoming;
    }
  }
  if (budget.endDate != null) {
    final endExclusive = localMidnight(budget.endDate!);
    if (!today.isBefore(endExclusive)) {
      return BudgetLifecycleStatus.ended;
    }
  }
  return BudgetLifecycleStatus.active;
}

DateTime resolveReferenceDateForBudget(BudgetEntity budget, DateTime now) {
  final status = evaluateBudgetStatus(budget, now);
  if (status == BudgetLifecycleStatus.ended &&
      budget.inclusiveEndDate != null) {
    return localMidnight(budget.inclusiveEndDate!);
  }
  if (status == BudgetLifecycleStatus.upcoming && budget.startDate != null) {
    return localMidnight(budget.startDate!);
  }
  return localMidnight(now);
}

/// Resolves the period window `[start, end)` for a budget at [referenceDate]
/// shifted by [periodOffset] cycles, clamped against optional validity bounds.
BudgetWindow resolveBudgetWindow(
  BudgetEntity budget, {
  required DateTime referenceDate,
  int periodOffset = 0,
}) {
  final refDay = localMidnight(referenceDate);
  final DateTime start;
  final DateTime end;
  final String periodKey;

  switch (budget.periodKind) {
    case BudgetPeriodKind.daily:
      start = DateTime(refDay.year, refDay.month, refDay.day + periodOffset);
      end = DateTime(start.year, start.month, start.day + 1);
      periodKey = 'daily_${_isoDate(start)}';
    case BudgetPeriodKind.weekly:
      final mondayOffset = refDay.weekday - DateTime.monday;
      start = DateTime(
        refDay.year,
        refDay.month,
        refDay.day - mondayOffset + (periodOffset * 7),
      );
      end = DateTime(start.year, start.month, start.day + 7);
      periodKey = 'weekly_${_isoDate(start)}';
    case BudgetPeriodKind.monthly:
      start = DateTime(refDay.year, refDay.month + periodOffset, 1);
      end = DateTime(start.year, start.month + 1, 1);
      periodKey = 'monthly_${_isoMonth(start)}';
    case BudgetPeriodKind.yearly:
      start = DateTime(refDay.year + periodOffset, 1, 1);
      end = DateTime(start.year + 1, 1, 1);
      periodKey = 'yearly_${start.year}';
    case BudgetPeriodKind.customDays:
      final anchor = localMidnight(budget.startDate ?? budget.createdAt);
      final days = (budget.customDays ?? 7).clamp(1, 3650);
      final diff = _daysBetween(anchor, refDay);
      final baseCycle =
          diff >= 0 ? (diff ~/ days) : -((-diff + days - 1) ~/ days);
      final cycleIndex = baseCycle + periodOffset;
      start = DateTime(anchor.year, anchor.month, anchor.day + cycleIndex * days);
      end = DateTime(start.year, start.month, start.day + days);
      periodKey = 'custom_${days}_${_isoDate(start)}';
    case BudgetPeriodKind.range:
      final rawStart = localMidnight(budget.startDate ?? refDay);
      final rawEnd = localMidnight(
        budget.endDate ?? DateTime(rawStart.year, rawStart.month, rawStart.day + 1),
      );
      start = rawStart;
      end = rawEnd.isAfter(rawStart)
          ? rawEnd
          : DateTime(rawStart.year, rawStart.month, rawStart.day + 1);
      periodKey = 'range_${_isoDate(start)}_${_isoDate(end)}';
  }

  var effectiveStart = start;
  var effectiveEnd = end;

  if (!budget.isRange) {
    if (budget.startDate != null) {
      final vStart = localMidnight(budget.startDate!);
      if (vStart.isAfter(effectiveStart)) effectiveStart = vStart;
    }
    if (budget.endDate != null) {
      final vEnd = localMidnight(budget.endDate!);
      if (vEnd.isBefore(effectiveEnd)) effectiveEnd = vEnd;
    }
    if (effectiveEnd.isBefore(effectiveStart)) {
      effectiveEnd = effectiveStart;
    }
  }

  return BudgetWindow(
    start: start,
    end: end,
    effectiveStart: effectiveStart,
    effectiveEnd: effectiveEnd,
    periodKey: periodKey,
  );
}

int computeTransactionExpensePortion(
  TransactionEntity tx,
  Set<int> categoryIds,
) {
  if (!tx.nature.affectsBudget || tx.type != TransactionKind.expense) return 0;
  if (tx.splits.isNotEmpty) {
    var sum = 0;
    for (final split in tx.splits) {
      if (categoryIds.contains(split.categoryId)) {
        sum += split.amount;
      }
    }
    return sum;
  }
  return categoryIds.contains(tx.categoryId) ? tx.amount : 0;
}

bool isTransactionInWindow(
  TransactionEntity tx,
  DateTime start,
  DateTime end,
) {
  return !tx.occurredAt.isBefore(start) && tx.occurredAt.isBefore(end);
}
