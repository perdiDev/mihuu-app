import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/cards/domain/entities/card_entity.dart';
import 'package:mihuu/features/cards/domain/repositories/card_repository.dart';
import 'package:mihuu/features/cards/domain/usecases/save_card_usecase.dart';

class _FakeCardRepository implements CardRepository {
  String? lastSavedName;
  int? lastSavedBalance;
  int? lastUpdatedId;

  @override
  Stream<List<CardEntity>> watchCards() => const Stream.empty();

  @override
  Stream<List<CardTransactionTotals>> watchCardTransactionTotals() =>
      const Stream.empty();

  @override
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
  }) async {
    lastSavedName = name;
    lastSavedBalance = initialBalance;
    return 1;
  }

  @override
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
  }) async {
    lastUpdatedId = id;
    lastSavedName = name;
    lastSavedBalance = initialBalance;
  }

  @override
  Future<void> setDefaultCard(int id) async {}

  @override
  Future<void> setCardHidden({
    required int id,
    required bool isHidden,
  }) async {}

  @override
  Future<void> deleteCard(int id) async {}
}

void main() {
  late _FakeCardRepository repository;
  late SaveCardUseCase useCase;

  setUp(() {
    repository = _FakeCardRepository();
    useCase = SaveCardUseCase(repository);
  });

  test('rejects empty name', () async {
    await expectLater(
      () => useCase(
        name: '   ',
        kind: CardType.bank,
        initialBalance: 0,
        colorHex: 0xFF3B6EA5,
        iconKey: 'account_balance',
      ),
      throwsA(isA<CardFailure>()),
    );
  });

  test('rejects negative initial balance', () async {
    await expectLater(
      () => useCase(
        name: 'BCA',
        kind: CardType.bank,
        initialBalance: -5000,
        colorHex: 0xFF3B6EA5,
        iconKey: 'account_balance',
      ),
      throwsA(isA<CardFailure>()),
    );
  });

  test('trims name and saves valid card', () async {
    final id = await useCase(
      name: '  BCA Utama  ',
      kind: CardType.bank,
      initialBalance: 1500000,
      colorHex: 0xFF3B6EA5,
      iconKey: 'account_balance',
    );
    expect(id, 1);
    expect(repository.lastSavedName, 'BCA Utama');
    expect(repository.lastSavedBalance, 1500000);
  });

  test('routes to updateCard when id is provided', () async {
    final id = await useCase(
      id: 7,
      name: 'GoPay',
      kind: CardType.ewallet,
      initialBalance: 50000,
      colorHex: 0xFF2F7E82,
      iconKey: 'account_balance_wallet',
    );
    expect(id, 7);
    expect(repository.lastUpdatedId, 7);
  });
}
