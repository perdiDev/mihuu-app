import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/transaction_entity.dart';
import '../providers/transaction_providers.dart';
import '../widgets/transaction_form_sheet.dart';
import '../widgets/transaction_list_tile.dart';

class TransactionsHistoryScreen extends ConsumerWidget {
  const TransactionsHistoryScreen({super.key});

  static final _monthFormat = DateFormat('MMMM yyyy', 'id_ID');
  static final _dayHeaderFormat = DateFormat('EEEE, d MMM yyyy', 'id_ID');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    final transactionsAsync = ref.watch(
      monthlyTransactionsProvider(
        year: selectedMonth.year,
        month: selectedMonth.month,
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTransactionFormSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Catat'),
      ),
      body: Column(
        children: [
          _MonthFilterBar(
            label: _monthFormat.format(selectedMonth),
            onPrevious: () =>
                ref.read(selectedMonthProvider.notifier).previousMonth(),
            onNext: () => ref.read(selectedMonthProvider.notifier).nextMonth(),
          ),
          Expanded(
            child: transactionsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const _EmptyOrErrorView(
                icon: Icons.error_outline_rounded,
                title: 'Wah, data belum bisa dimuat',
                subtitle: 'Coba buka ulang halaman ini sebentar lagi ya.',
              ),
              data: (transactions) {
                if (transactions.isEmpty) {
                  return const _EmptyOrErrorView(
                    icon: Icons.receipt_long_outlined,
                    title: 'Belum ada catatan bulan ini',
                    subtitle: 'Tekan tombol Catat untuk mulai mencatat ya.',
                  );
                }
                final grouped = _groupByDate(transactions);
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: grouped.length,
                  itemBuilder: (context, index) {
                    final entry = grouped[index];
                    return _DateGroupSection(
                      headerLabel: _dayHeaderFormat.format(entry.date),
                      transactions: entry.items,
                      onEdit: (tx) =>
                          showTransactionFormSheet(context, existing: tx),
                      onDelete: (tx) => _confirmAndDelete(context, ref, tx),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<_DateGroup> _groupByDate(List<TransactionEntity> items) {
    final map = <DateTime, List<TransactionEntity>>{};
    for (final tx in items) {
      final dayKey = DateTime(
        tx.occurredAt.year,
        tx.occurredAt.month,
        tx.occurredAt.day,
      );
      map.putIfAbsent(dayKey, () => []).add(tx);
    }
    final sortedDays = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return [for (final day in sortedDays) _DateGroup(day, map[day]!)];
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    WidgetRef ref,
    TransactionEntity tx,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: Text('Catatan "${tx.title}" akan dihapus dari riwayat.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final repo = ref.read(transactionRepositoryProvider);
    await repo.deleteTransaction(tx.id);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${tx.title}" dihapus.'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () {
              repo.saveTransaction(
                title: tx.title,
                amount: tx.amount,
                type: tx.type,
                categoryId: tx.categoryId,
                occurredAt: tx.occurredAt,
                note: tx.note,
              );
            },
          ),
        ),
      );
  }
}

class _DateGroup {
  const _DateGroup(this.date, this.items);

  final DateTime date;
  final List<TransactionEntity> items;
}

class _MonthFilterBar extends StatelessWidget {
  const _MonthFilterBar({
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: 'Bulan sebelumnya',
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          IconButton(
            tooltip: 'Bulan berikutnya',
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

class _DateGroupSection extends StatelessWidget {
  const _DateGroupSection({
    required this.headerLabel,
    required this.transactions,
    required this.onEdit,
    required this.onDelete,
  });

  final String headerLabel;
  final List<TransactionEntity> transactions;
  final ValueChanged<TransactionEntity> onEdit;
  final ValueChanged<TransactionEntity> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
          child: Text(
            headerLabel,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        for (final tx in transactions)
          TransactionListTile(
            transaction: tx,
            onTap: () => onEdit(tx),
            onDelete: () => onDelete(tx),
          ),
      ],
    );
  }
}

class _EmptyOrErrorView extends StatelessWidget {
  const _EmptyOrErrorView({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
