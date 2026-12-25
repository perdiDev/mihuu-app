import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../domain/usecases/budget_math.dart';
import '../../domain/usecases/compute_budget_summary_usecase.dart';

class BudgetAlertService {
  const BudgetAlertService({
    required BudgetRepository budgetRepository,
    required TransactionRepository transactionRepository,
    required NotificationService notificationService,
    required SharedPreferences prefs,
    ComputeBudgetSummaryUseCase computeSummary =
        const ComputeBudgetSummaryUseCase(),
  })  : _budgetRepository = budgetRepository,
        _transactionRepository = transactionRepository,
        _notificationService = notificationService,
        _prefs = prefs,
        _computeSummary = computeSummary;

  final BudgetRepository _budgetRepository;
  final TransactionRepository _transactionRepository;
  final NotificationService _notificationService;
  final SharedPreferences _prefs;
  final ComputeBudgetSummaryUseCase _computeSummary;

  Future<void> evaluateAndNotifyForExpense({
    required DateTime occurredAt,
    required Set<int> affectedCategoryIds,
    bool isEn = false,
    DateTime? nowOverride,
  }) async {
    if (affectedCategoryIds.isEmpty) return;
    final now = nowOverride ?? DateTime.now();

    final allBudgets = await _budgetRepository.getAllBudgetsOnce();
    final candidates = <({BudgetEntity budget, BudgetWindow window})>[];
    for (final budget in allBudgets) {
      if (!budget.alertEnabled) continue;
      if (evaluateBudgetStatus(budget, now) != BudgetLifecycleStatus.active) {
        continue;
      }
      if (!budget.categoryIds.any(affectedCategoryIds.contains)) continue;
      final window = resolveBudgetWindow(budget, referenceDate: now);
      if (window.isEmpty) continue;
      if (occurredAt.isBefore(window.effectiveStart) ||
          !occurredAt.isBefore(window.effectiveEnd)) {
        continue;
      }
      candidates.add((budget: budget, window: window));
    }

    if (candidates.isEmpty) return;

    var unionStart = candidates.first.window.effectiveStart;
    var unionEnd = candidates.first.window.effectiveEnd;
    for (final c in candidates.skip(1)) {
      if (c.window.effectiveStart.isBefore(unionStart)) {
        unionStart = c.window.effectiveStart;
      }
      if (c.window.effectiveEnd.isAfter(unionEnd)) {
        unionEnd = c.window.effectiveEnd;
      }
    }

    final transactions = await _transactionRepository
        .watchTransactionsInRange(start: unionStart, end: unionEnd)
        .first;

    for (final candidate in candidates) {
      final budget = candidate.budget;
      final window = candidate.window;
      final item = _computeSummary.evaluateSingleBudget(
        budget: budget,
        transactions: transactions,
        referenceDate: now,
        now: now,
      );

      final spentStr = CurrencyFormatter.format(item.spentAmount);
      final limitStr = CurrencyFormatter.format(budget.limitAmount);

      if (item.isOverBudget) {
        final dedupKey =
            'mihuu_budget_alert_v1_${budget.id}_${window.periodKey}_over';
        if (_prefs.getBool(dedupKey) == true) continue;
        await _prefs.setBool(dedupKey, true);
        await _notificationService.showBudgetAlertNotification(
          notificationId: 70000 + budget.id * 2 + 1,
          title: isEn
              ? 'Budget "${budget.title}" exceeded'
              : 'Budget "${budget.title}" melewati batas',
          body: isEn
              ? 'Spent $spentStr of $limitStr (${item.usagePercent}%).'
              : 'Terpakai $spentStr dari $limitStr (${item.usagePercent}%).',
          isEn: isEn,
        );
      } else if (item.usagePercent >= budget.alertThresholdPercent) {
        final dedupKey =
            'mihuu_budget_alert_v1_${budget.id}_${window.periodKey}_warn_${budget.alertThresholdPercent}';
        if (_prefs.getBool(dedupKey) == true) continue;
        await _prefs.setBool(dedupKey, true);
        await _notificationService.showBudgetAlertNotification(
          notificationId: 70000 + budget.id * 2,
          title: isEn
              ? 'Budget "${budget.title}" is near its limit'
              : 'Budget "${budget.title}" mendekati batas',
          body: isEn
              ? 'Spent $spentStr of $limitStr (${item.usagePercent}%).'
              : 'Terpakai $spentStr dari $limitStr (${item.usagePercent}%).',
          isEn: isEn,
        );
      }
    }
  }
}
