import '../../../transactions/domain/entities/category_entity.dart';

class CategoryFailure implements Exception {
  const CategoryFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class CategoryRepository {
  Stream<List<CategoryEntity>> watchByType(TransactionKind type);

  Future<int> createCategory({
    required String name,
    String? description,
    required TransactionKind type,
    required String iconKey,
    required int colorHex,
  });

  Future<void> updateCategory({
    required int id,
    required String name,
    String? description,
    required TransactionKind type,
    required String iconKey,
    required int colorHex,
  });

  Future<void> deleteCategory(int id);
}
