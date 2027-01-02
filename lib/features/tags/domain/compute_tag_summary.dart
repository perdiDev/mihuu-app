import '../../transactions/domain/entities/category_entity.dart';
import '../../transactions/domain/entities/transaction_entity.dart';
import '../../transactions/domain/usecases/tag_parser.dart';

class TagSummaryItem {
  const TagSummaryItem({
    required this.tag,
    required this.totalExpense,
    required this.totalIncome,
    required this.transactionCount,
    required this.transactions,
  });

  final String tag;
  final int totalExpense;
  final int totalIncome;
  final int transactionCount;
  final List<TransactionEntity> transactions;
}

class ComputeTagSummaryUseCase {
  const ComputeTagSummaryUseCase();

  List<TagSummaryItem> call(List<TransactionEntity> transactions) {
    final expenses = <String, int>{};
    final incomes = <String, int>{};
    final grouped = <String, List<TransactionEntity>>{};

    for (final tx in transactions) {
      final tags = TagParser.extractTags(tx.tag);
      for (final tag in tags) {
        grouped.putIfAbsent(tag, () => []).add(tx);
        if (tx.type == TransactionKind.expense) {
          if (tx.nature.countsAsSpending) {
            expenses[tag] = (expenses[tag] ?? 0) + tx.amount;
          }
        } else {
          if (tx.nature.countsAsIncome) {
            incomes[tag] = (incomes[tag] ?? 0) + tx.amount;
          }
        }
      }
    }

    return grouped.entries
        .map(
          (entry) => TagSummaryItem(
            tag: entry.key,
            totalExpense: expenses[entry.key] ?? 0,
            totalIncome: incomes[entry.key] ?? 0,
            transactionCount: entry.value.length,
            transactions: entry.value,
          ),
        )
        .toList()
      ..sort((a, b) {
        final expCompare = b.totalExpense.compareTo(a.totalExpense);
        if (expCompare != 0) return expCompare;
        return b.transactionCount.compareTo(a.transactionCount);
      });
  }
}
