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
      if (!includeHidden && summary.card.isHidden) continue;
      sum += summary.currentBalance;
    }
    return sum;
  }

  int hiddenCountOf(List<CardBalanceSummary> summaries) {
    return summaries.where((s) => s.card.isHidden).length;
  }
}
