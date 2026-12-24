import 'package:freezed_annotation/freezed_annotation.dart';

part 'category_entity.freezed.dart';

enum TransactionKind { income, expense }

@freezed
abstract class CategoryEntity with _$CategoryEntity {
  const factory CategoryEntity({
    required int id,
    required String name,
    String? description,
    required TransactionKind type,
    required String iconKey,
    required int colorHex,
    required bool isDefault,
  }) = _CategoryEntity;
}
