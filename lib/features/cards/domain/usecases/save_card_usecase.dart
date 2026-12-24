import '../entities/card_entity.dart';
import '../repositories/card_repository.dart';

class SaveCardUseCase {
  const SaveCardUseCase(this._repository);

  final CardRepository _repository;

  Future<int> call({
    int? id,
    required String name,
    required CardType kind,
    required int initialBalance,
    required int colorHex,
    required String iconKey,
    bool isHidden = false,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const CardFailure('Nama kartu wajib diisi ya.');
    }
    if (trimmedName.length > 60) {
      throw const CardFailure('Nama kartu maksimal 60 karakter ya.');
    }
    if (initialBalance < 0) {
      throw const CardFailure('Saldo awal tidak boleh negatif ya.');
    }

    if (id != null) {
      await _repository.updateCard(
        id: id,
        name: trimmedName,
        kind: kind,
        initialBalance: initialBalance,
        colorHex: colorHex,
        iconKey: iconKey,
        isHidden: isHidden,
      );
      return id;
    }

    return _repository.saveCard(
      name: trimmedName,
      kind: kind,
      initialBalance: initialBalance,
      colorHex: colorHex,
      iconKey: iconKey,
      isHidden: isHidden,
    );
  }
}
