import '../entities/card_entity.dart';

class CardFailure implements Exception {
  const CardFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class CardRepository {
  Stream<List<CardEntity>> watchCards();

  Stream<List<CardTransactionTotals>> watchCardTransactionTotals();

  Future<int> saveCard({
    required String name,
    required CardType kind,
    required int initialBalance,
    int creditLimit = 0,
    int? billingDay,
    int? dueDay,
    required int colorHex,
    required String iconKey,
    bool isHidden = false,
  });

  Future<void> updateCard({
    required int id,
    required String name,
    required CardType kind,
    required int initialBalance,
    int creditLimit = 0,
    int? billingDay,
    int? dueDay,
    required int colorHex,
    required String iconKey,
    bool isHidden = false,
  });

  Future<void> setDefaultCard(int id);

  Future<void> setCardHidden({
    required int id,
    required bool isHidden,
  });

  Future<void> deleteCard(int id);
}
