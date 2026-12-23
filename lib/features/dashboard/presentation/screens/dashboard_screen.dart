import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../receipt_scanner/domain/repositories/receipt_scanner_repository.dart';
import '../../../receipt_scanner/presentation/providers/receipt_scanner_providers.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/widgets/transaction_form_sheet.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/balance_summary_card.dart';
import '../widgets/dashboard_empty_state.dart';
import '../widgets/quick_action_row.dart';
import '../widgets/recent_transactions_section.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static const _indonesianMonths = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(currentMonthDashboardSummaryProvider);
    final now = DateTime.now();
    final monthLabel = '${_indonesianMonths[now.month - 1]} ${now.year}';

    return MihuuThemedScaffold(
      appBar: AppBar(title: const Text('Mihuu')),
      body: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Maaf, ringkasan bulan ini belum bisa dimuat. Coba lagi nanti ya.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (summary) => ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          children: [
            BalanceSummaryCard(
              monthLabel: monthLabel,
              balance: summary.balance,
              totalIncome: summary.totalIncome,
              totalExpense: summary.totalExpense,
            ),
            const SizedBox(height: 16),
            QuickActionRow(
              onManualEntry: () => showTransactionFormSheet(context),
              onScanReceipt: () => _scanReceipt(context, ref),
            ),
            const SizedBox(height: 20),
            if (summary.recentTransactions.isEmpty)
              DashboardEmptyState(
                onAddFirst: () => showTransactionFormSheet(context),
              )
            else
              RecentTransactionsSection(
                transactions: summary.recentTransactions,
                onSeeAll: () => context.go('/riwayat'),
                onTapTransaction: (tx) =>
                    showTransactionFormSheet(context, existing: tx),
                onDeleteTransaction: (tx) => _confirmDelete(context, ref, tx),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _scanReceipt(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final parsed = await ref.read(receiptScannerRepositoryProvider).scanReceipt();
      if (parsed == null || !context.mounted) return;

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(parsed.confidenceNote)));

      await showTransactionFormSheet(
        context,
        initialTitle: parsed.merchantName,
        initialAmount: parsed.totalAmount,
        initialOccurredAt: parsed.occurredAt,
        initialNote: parsed.items.isEmpty
            ? null
            : parsed.items.take(3).join('\n'),
      );
    } on ReceiptScanFailure catch (e) {
      if (!context.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    TransactionEntity transaction,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: Text('Transaksi "${transaction.title}" akan dihapus.'),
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

    final repository = ref.read(transactionRepositoryProvider);
    await repository.deleteTransaction(transaction.id);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Transaksi "${transaction.title}" dihapus.'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () => repository.saveTransaction(
              title: transaction.title,
              amount: transaction.amount,
              type: transaction.type,
              categoryId: transaction.categoryId,
              occurredAt: transaction.occurredAt,
              note: transaction.note,
            ),
          ),
        ),
      );
  }
}
