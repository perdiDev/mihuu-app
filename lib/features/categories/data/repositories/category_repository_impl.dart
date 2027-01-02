import '../../../../core/database/app_database.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_local_datasource.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  const CategoryRepositoryImpl(this._dataSource);

  final CategoryLocalDataSource _dataSource;

  @override
  Stream<List<CategoryEntity>> watchByType(TransactionKind type) {
    return _dataSource
        .watchByType(_toDbType(type))
        .map((rows) => rows.map(_mapCategory).toList());
  }

  @override
  Future<int> createCategory({
    required String name,
    String? description,
    required TransactionKind type,
    required String iconKey,
    required int colorHex,
  }) async {
    final trimmedName = name.trim();
    final normalizedDesc = _normalizeDescription(description);
    _validateFields(trimmedName, normalizedDesc);

    try {
      final dbType = _toDbType(type);
      final duplicated = await _dataSource.existsWithName(
        type: dbType,
        name: trimmedName,
      );
      if (duplicated) {
        throw const CategoryFailure(
          'Nama kategori ini sudah ada. Coba nama lain ya.',
        );
      }

      return await _dataSource.insertCategory(
        name: trimmedName,
        description: normalizedDesc,
        type: dbType,
        iconKey: iconKey,
        colorHex: colorHex,
      );
    } on CategoryFailure {
      rethrow;
    } on Exception catch (_) {
      throw const CategoryFailure(
        'Gagal menambahkan kategori. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Future<void> updateCategory({
    required int id,
    required String name,
    String? description,
    required TransactionKind type,
    required String iconKey,
    required int colorHex,
  }) async {
    final trimmedName = name.trim();
    final normalizedDesc = _normalizeDescription(description);
    _validateFields(trimmedName, normalizedDesc);

    try {
      final existing = await _dataSource.getById(id);
      if (existing == null) {
        throw const CategoryFailure('Kategori tidak ditemukan.');
      }
      final dbType = _toDbType(type);
      if (existing.type != dbType) {
        final refCount = await _dataSource.countReferences(id);
        if (refCount > 0) {
          throw const CategoryFailure(
            'Tipe kategori tidak bisa diubah karena masih dipakai di transaksi, budget, atau template.',
          );
        }
      }
      final duplicated = await _dataSource.existsWithName(
        type: dbType,
        name: trimmedName,
        excludeId: id,
      );
      if (duplicated) {
        throw const CategoryFailure(
          'Nama kategori ini sudah ada. Coba nama lain ya.',
        );
      }

      final updated = await _dataSource.updateCategory(
        id: id,
        name: trimmedName,
        description: normalizedDesc,
        type: dbType,
        iconKey: iconKey,
        colorHex: colorHex,
      );
      if (updated == 0) {
        throw const CategoryFailure('Kategori tidak ditemukan.');
      }
    } on CategoryFailure {
      rethrow;
    } on Exception catch (_) {
      throw const CategoryFailure(
        'Gagal menyimpan perubahan kategori.',
      );
    }
  }

  @override
  Future<void> deleteCategory(int id) async {
    try {
      final existing = await _dataSource.getById(id);
      if (existing == null) {
        throw const CategoryFailure('Kategori tidak ditemukan.');
      }
      if (existing.isDefault) {
        throw const CategoryFailure(
          'Kategori bawaan tidak bisa dihapus agar catatan tetap rapi.',
        );
      }
      final refCount = await _dataSource.countReferences(id);
      if (refCount > 0) {
        throw const CategoryFailure(
          'Kategori masih dipakai di transaksi/budget. Gunakan Gabung Kategori Aman dulu ya.',
        );
      }
      await _dataSource.deleteCategory(id);
    } on CategoryFailure {
      rethrow;
    } on Exception catch (_) {
      throw const CategoryFailure(
        'Gagal menghapus kategori. Coba lagi sebentar ya.',
      );
    }
  }

  void _validateFields(String name, String? description) {
    if (name.isEmpty) {
      throw const CategoryFailure('Nama kategori tidak boleh kosong.');
    }
    if (name.length > 100) {
      throw const CategoryFailure('Nama kategori maksimal 100 karakter.');
    }
    if (description != null && description.length > 200) {
      throw const CategoryFailure('Deskripsi maksimal 200 karakter.');
    }
  }

  String? _normalizeDescription(String? description) {
    final trimmed = description?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  CategoryEntity _mapCategory(Category c) {
    return CategoryEntity(
      id: c.id,
      name: c.name,
      description: c.description,
      type: _toDomainType(c.type),
      iconKey: c.iconKey,
      colorHex: c.colorHex,
      isDefault: c.isDefault,
    );
  }

  TransactionType _toDbType(TransactionKind type) {
    return switch (type) {
      TransactionKind.income => TransactionType.income,
      TransactionKind.expense => TransactionType.expense,
    };
  }

  TransactionKind _toDomainType(TransactionType type) {
    return switch (type) {
      TransactionType.income => TransactionKind.income,
      TransactionType.expense => TransactionKind.expense,
    };
  }
}
