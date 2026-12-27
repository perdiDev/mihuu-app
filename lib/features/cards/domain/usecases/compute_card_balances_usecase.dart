import '../entities/card_entity.dart';

class ComputeCardBalancesUseCase {
  const ComputeCardBalancesUseCase();

  List<CardBalanceSummary> call({
    required List<CardEntity> cards,
    required List<CardTransactionTotals> totals,
  }) {
    final totalsByCard = <int, CardTransactionTotals>{
      for (final total in totals) total.cardId: total,
    };

    return cards.map((card) {
      final total = totalsByCard[card.id];
      return CardBalanceSummary(
        card: card,
        totalIncome: total?.totalIncome ?? 0,
        totalExpense: total?.totalExpense ?? 0,
      );
    }).toList();
  }

  int totalBalanceOf(
    List<CardBalanceSummary> summaries, {
    bool includeHidden = false,
  }) {
    var sum = 0;
    for (final summary in summaries) {
      if (summary.card.isPaylater) continue;
      if (!includeHidden && summary.card.isHidden) continue;
      sum += summary.currentBalance;
    }
    return sum;
  }

  int hiddenCountOf(List<CardBalanceSummary> summaries) {
    return summaries.where((s) => !s.card.isPaylater && s.card.isHidden).length;
  }

  int hiddenBalanceOf(List<CardBalanceSummary> summaries) {
    var sum = 0;
    for (final summary in summaries) {
      if (!summary.card.isPaylater && summary.card.isHidden) {
        sum += summary.currentBalance;
      }
    }
    return sum;
  }

  double? positiveShareOf(
    CardBalanceSummary target,
    List<CardBalanceSummary> summaries,
  ) {
    if (target.card.isPaylater ||
        target.card.isHidden ||
        target.currentBalance <= 0) {
      return null;
    }
    var totalPositive = 0;
    for (final summary in summaries) {
      if (!summary.card.isPaylater &&
          !summary.card.isHidden &&
          summary.currentBalance > 0) {
        totalPositive += summary.currentBalance;
      }
    }
    if (totalPositive <= 0) return null;
    return target.currentBalance / totalPositive;
  }
}
