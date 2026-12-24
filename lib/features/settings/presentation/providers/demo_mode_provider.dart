import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../dashboard/domain/entities/dashboard_summary.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

/// Session-only Sandbox Demo Mode so users can safely explore or showcase
/// Mihuu with sample data without touching their real local database.
class DemoModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setEnabled(bool enabled) {
    state = enabled;
  }

  void toggle() {
    state = !state;
  }
}

final demoModeProvider = NotifierProvider<DemoModeNotifier, bool>(
  DemoModeNotifier.new,
);

/// Deterministic sample data used only when [demoModeProvider] is active.
class DemoSampleData {
  const DemoSampleData._();

  static DashboardSummary buildSummary(DateTime now) {
    final txs = <TransactionEntity>[
      TransactionEntity(
        id: -101,
        title: 'Gaji Bulanan (Contoh)',
        amount: 8500000,
        type: TransactionKind.income,
        categoryId: 901,
        categoryName: 'Gaji',
        categoryIconKey: 'wallet',
        categoryColorHex: 0xFFB8E0D2,
        cardId: 901,
        cardName: 'BCA Demo',
        occurredAt: DateTime(now.year, now.month, 1, 9, 0),
        createdAt: DateTime(now.year, now.month, 1, 9, 0),
        note: 'Data contoh untuk latihan & pamer fitur',
      ),
      TransactionEntity(
        id: -102,
        title: 'Kopi Susu Gula Aren',
        amount: 28000,
        type: TransactionKind.expense,
        categoryId: 902,
        categoryName: 'Makan & Minum',
        categoryIconKey: 'utensils',
        categoryColorHex: 0xFFFAD2E1,
        cardId: 902,
        cardName: 'GoPay Demo',
        occurredAt: DateTime(now.year, now.month, now.day, 10, 15),
        createdAt: DateTime(now.year, now.month, now.day, 10, 15),
        tag: 'kopi',
        mood: 'happy',
        note: 'Ngopi santai sambil kerja',
      ),
      TransactionEntity(
        id: -103,
        title: 'Belanja Mingguan',
        amount: 345000,
        type: TransactionKind.expense,
        categoryId: 903,
        categoryName: 'Belanja',
        categoryIconKey: 'shoppingBag',
        categoryColorHex: 0xFFFFE5B4,
        cardId: 903,
        cardName: 'Debit Demo',
        occurredAt: DateTime(now.year, now.month, now.day, 16, 40),
        createdAt: DateTime(now.year, now.month, now.day, 16, 40),
        tag: 'dapur',
        note: 'Sayur, buah, dan kebutuhan rumah',
      ),
      TransactionEntity(
        id: -104,
        title: 'Ojol Pulang Kerja',
        amount: 22000,
        type: TransactionKind.expense,
        categoryId: 904,
        categoryName: 'Transportasi',
        categoryIconKey: 'car',
        categoryColorHex: 0xFFBEE1E6,
        cardId: 904,
        cardName: 'OVO Demo',
        occurredAt: DateTime(
          now.year,
          now.month,
          now.day > 1 ? now.day - 1 : 1,
          18,
          20,
        ),
        createdAt: DateTime(
          now.year,
          now.month,
          now.day > 1 ? now.day - 1 : 1,
          18,
          20,
        ),
      ),
    ];

    var income = 0;
    var expense = 0;
    for (final tx in txs) {
      if (tx.type == TransactionKind.income) {
        income += tx.amount;
      } else {
        expense += tx.amount;
      }
    }

    return DashboardSummary(
      balance: income - expense,
      totalIncome: income,
      totalExpense: expense,
      recentTransactions: txs,
    );
  }
}
