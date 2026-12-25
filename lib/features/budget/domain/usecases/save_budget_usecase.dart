import '../entities/budget_entity.dart';
import '../repositories/budget_repository.dart';
import 'budget_math.dart';

class SaveBudgetUseCase {
  const SaveBudgetUseCase(this._repository);

  final BudgetRepository _repository;

  /// When [endDate] is provided, it is treated as inclusive and converted to
  /// an exclusive midnight boundary before saving.
  Future<int> call({
    int? id,
    required String title,
    String? note,
    required String iconKey,
    int? colorHex,
    required BudgetPeriodKind periodKind,
    required int inputAmount,
    int? customDays,
    DateTime? startDate,
    DateTime? endDate,
    bool isActive = true,
    bool alertEnabled = true,
    int alertThresholdPercent = 80,
    required List<int> categoryIds,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw const BudgetFailure('Judul budget wajib diisi ya.');
    }
    final uniqueCategories = categoryIds.toSet().toList(growable: false);
    if (uniqueCategories.isEmpty) {
      throw const BudgetFailure('Pilih minimal satu kategori ya.');
    }
    if (inputAmount <= 0) {
      throw const BudgetFailure('Batas budget harus lebih dari Rp0.');
    }
    if (alertThresholdPercent < 1 || alertThresholdPercent > 100) {
      throw const BudgetFailure('Batas pengingat harus antara 1% sampai 100%.');
    }

    final trimmedNote = note?.trim();
    final normalizedNote =
        (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote;

    if (periodKind == BudgetPeriodKind.range) {
      if (startDate == null || endDate == null) {
        throw const BudgetFailure('Pilih tanggal mulai dan selesai ya.');
      }
      final startMidnight = localMidnight(startDate);
      final endInclusiveMidnight = localMidnight(endDate);
      if (endInclusiveMidnight.isBefore(startMidnight)) {
        throw const BudgetFailure(
          'Tanggal selesai tidak boleh sebelum tanggal mulai.',
        );
      }
      final endExclusive = DateTime(
        endInclusiveMidnight.year,
        endInclusiveMidnight.month,
        endInclusiveMidnight.day + 1,
      );

      final draft = BudgetDraft(
        title: trimmedTitle,
        note: normalizedNote,
        iconKey: iconKey,
        colorHex: colorHex,
        periodKind: periodKind,
        inputAmount: inputAmount,
        customDays: null,
        year: null,
        month: null,
        startDate: startMidnight,
        endDate: endExclusive,
        limitAmount: inputAmount,
        isActive: isActive,
        alertEnabled: alertEnabled,
        alertThresholdPercent: alertThresholdPercent,
        categoryIds: uniqueCategories,
      );
      if (id == null) return _repository.createBudget(draft);
      await _repository.updateBudget(id: id, draft: draft);
      return id;
    }

    if (periodKind == BudgetPeriodKind.customDays &&
        (customDays == null || customDays <= 0)) {
      throw const BudgetFailure('Jumlah hari harus lebih dari 0.');
    }

    final startMidnight = localMidnight(startDate ?? DateTime.now());
    DateTime? endExclusive;
    if (endDate != null) {
      final endInclusiveMidnight = localMidnight(endDate);
      if (endInclusiveMidnight.isBefore(startMidnight)) {
        throw const BudgetFailure(
          'Tanggal selesai tidak boleh sebelum tanggal mulai.',
        );
      }
      endExclusive = DateTime(
        endInclusiveMidnight.year,
        endInclusiveMidnight.month,
        endInclusiveMidnight.day + 1,
      );
    }

    final draft = BudgetDraft(
      title: trimmedTitle,
      note: normalizedNote,
      iconKey: iconKey,
      colorHex: colorHex,
      periodKind: periodKind,
      inputAmount: inputAmount,
      customDays: periodKind == BudgetPeriodKind.customDays ? customDays : null,
      year: null,
      month: null,
      startDate: startMidnight,
      endDate: endExclusive,
      limitAmount: inputAmount,
      isActive: isActive,
      alertEnabled: alertEnabled,
      alertThresholdPercent: alertThresholdPercent,
      categoryIds: uniqueCategories,
    );
    if (id == null) return _repository.createBudget(draft);
    await _repository.updateBudget(id: id, draft: draft);
    return id;
  }
}
