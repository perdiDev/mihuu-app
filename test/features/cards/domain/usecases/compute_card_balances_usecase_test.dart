import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/cards/domain/entities/card_entity.dart';
import 'package:mihuu/features/cards/domain/usecases/compute_card_balances_usecase.dart';

void main() {
  const useCase = ComputeCardBalancesUseCase();
  final now = DateTime.utc(2026, 12, 23);

  final cash = CardEntity(
    id: 1,
    name: 'Cash',
    kind: CardType.cash,
    initialBalance: 100000,
    colorHex: 0xFF2E6F4E,
    iconKey: 'payments',
    isDefault: true,
    createdAt: now,
    updatedAt: now,
  );
  final savings = CardEntity(
    id: 2,
    name: 'Tabungan',
    kind: CardType.savings,
    initialBalance: 500000,
    colorHex: 0xFF3B6EA5,
    iconKey: 'savings',
    isDefault: true,
    createdAt: now,
    updatedAt: now,
  );

  test('computes cumulative integer balance per card and total across cards',
      () {
    final summaries = useCase(
      cards: [cash, savings],
      totals: const [
        CardTransactionTotals(
          cardId: 1,
          totalIncome: 250000,
          totalExpense: 75000,
        ),
      ],
    );

    expect(summaries.length, 2);
    expect(summaries[0].currentBalance, 275000);
    expect(summaries[1].currentBalance, 500000);
    expect(useCase.totalBalanceOf(summaries), 775000);
  });
}
