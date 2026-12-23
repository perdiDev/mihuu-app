import 'package:material_ui/material_ui.dart';

import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/presentation/widgets/transaction_list_tile.dart';

class RecentTransactionsSection extends StatelessWidget {
  const RecentTransactionsSection({
    super.key,
    required this.transactions,
    required this.onSeeAll,
    required this.onTapTransaction,
    required this.onDeleteTransaction,
  });

  final List<TransactionEntity> transactions;
  final VoidCallback onSeeAll;
  final ValueChanged<TransactionEntity> onTapTransaction;
  final ValueChanged<TransactionEntity> onDeleteTransaction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Transaksi Terakhir',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: onSeeAll,
                child: const Text('Lihat Semua'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        for (final transaction in transactions)
          TransactionListTile(
            transaction: transaction,
            onTap: () => onTapTransaction(transaction),
            onDelete: () => onDeleteTransaction(transaction),
          ),
      ],
    );
  }
}
