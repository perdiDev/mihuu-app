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

  test('computes hiddenBalanceOf and positiveShareOf accurately', () {
    final hiddenStash = CardEntity(
      id: 3,
      name: 'Dana Darurat',
      kind: CardType.savings,
      initialBalance: 1000000,
      colorHex: 0xFF8C6FB8,
      iconKey: 'savings',
      isDefault: false,
      isHidden: true,
      createdAt: now,
      updatedAt: now,
    );
    final negativeCard = CardEntity(
      id: 4,
      name: 'Paylater',
      kind: CardType.other,
      initialBalance: 0,
      colorHex: 0xFFB85D72,
      iconKey: 'credit_card',
      isDefault: false,
      createdAt: now,
      updatedAt: now,
    );

    final summaries = useCase(
      cards: [cash, savings, hiddenStash, negativeCard],
      totals: const [
        CardTransactionTotals(
          cardId: 1,
          totalIncome: 250000,
          totalExpense: 100000,
        ),
        CardTransactionTotals(
          cardId: 4,
          totalIncome: 0,
          totalExpense: 50000,
        ),
      ],
    );

    expect(useCase.hiddenCountOf(summaries), 1);
    expect(useCase.hiddenBalanceOf(summaries), 1000000);
    expect(useCase.totalBalanceOf(summaries), 700000);

    // Positive visible total = cash (250000) + savings (500000) = 750000
    expect(useCase.positiveShareOf(summaries[0], summaries), closeTo(1 / 3, 0.0001));
    expect(useCase.positiveShareOf(summaries[1], summaries), closeTo(2 / 3, 0.0001));
    expect(useCase.positiveShareOf(summaries[2], summaries), isNull);
    expect(useCase.positiveShareOf(summaries[3], summaries), isNull);
  });
}
