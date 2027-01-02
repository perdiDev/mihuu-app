import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/budget_entity.dart';

/// One-shot idempotent migrator that moves legacy SharedPreferences budget
/// metadata (`meta`, `color`, `period`) into the v14 Drift schema.
class LegacyBudgetPrefsMigrator {
  const LegacyBudgetPrefsMigrator({
    required this.db,
    required this.prefs,
  });

  static const migratedFlagKey = 'mihuu_budget_prefs_migrated_v1';
  static const metaPrefix = 'mihuu_budget_meta_v1_';
  static const colorPrefix = 'mihuu_budget_color_v1_';
  static const periodPrefix = 'mihuu_budget_period_v1_';

  final AppDatabase db;
  final SharedPreferences prefs;

  Future<void> migrateIfNeeded() async {
    if (prefs.getBool(migratedFlagKey) == true) return;

    final legacyKeys = prefs
        .getKeys()
        .where(
          (k) =>
              k.startsWith(metaPrefix) ||
              k.startsWith(colorPrefix) ||
              k.startsWith(periodPrefix),
        )
        .toList(growable: false);

    if (legacyKeys.isEmpty) {
      await prefs.setBool(migratedFlagKey, true);
      return;
    }

    final legacyCategoryIds = <int>{};
    for (final key in legacyKeys) {
      final suffix = _extractSuffix(key);
      final parsed = int.tryParse(suffix);
      if (parsed != null) legacyCategoryIds.add(parsed);
    }

    await db.transaction(() async {
      final expenseCategories = await (db.select(db.categories)
            ..where((c) => c.type.equalsValue(TransactionType.expense)))
          .get();
      final validExpenseCatIds = expenseCategories.map((c) => c.id).toSet();

      final allBudgets = await db.select(db.budgets).get();
      final budgetById = {for (final b in allBudgets) b.id: b};
      final allLinks = await db.select(db.budgetCategories).get();

      final linksByCatId = <int, List<int>>{};
      final catsByBudgetId = <int, Set<int>>{};
      for (final link in allLinks) {
        linksByCatId.putIfAbsent(link.categoryId, () => []).add(link.budgetId);
        catsByBudgetId
            .putIfAbsent(link.budgetId, () => <int>{})
            .add(link.categoryId);
      }

      for (final catId in legacyCategoryIds) {
        final matchingIds = (linksByCatId[catId] ?? const <int>[])
            .where(budgetById.containsKey)
            .toSet()
            .toList()
          ..sort();
        if (matchingIds.isEmpty) continue;

        final meta = _readMeta(catId);
        final colorHex = prefs.getInt('$colorPrefix$catId');
        final period = _readPeriod(catId);

        final targetCatIds = <int>{
          for (final id in meta.categoryIds)
            if (validExpenseCatIds.contains(id)) id,
        };
        if (targetCatIds.isEmpty) {
          if (validExpenseCatIds.contains(catId)) {
            targetCatIds.add(catId);
          } else {
            targetCatIds.addAll(catsByBudgetId[matchingIds.first] ?? const {});
          }
        }

        final hasValidRange = period.useRange &&
            period.start != null &&
            period.end != null &&
            !period.end!.isBefore(period.start!);

        if (hasValidRange) {
          final keeper = budgetById[matchingIds.first]!;
          for (final removeId in matchingIds.skip(1)) {
            await (db.delete(db.budgets)..where((b) => b.id.equals(removeId)))
                .go();
            budgetById.remove(removeId);
            for (final linked in linksByCatId.values) {
              linked.remove(removeId);
            }
          }

          final startUtc = DateTime(
            period.start!.year,
            period.start!.month,
            period.start!.day,
          ).toUtc();
          final endUtc = DateTime(
            period.end!.year,
            period.end!.month,
            period.end!.day + 1,
          ).toUtc();
          final amount = (period.amount != null && period.amount! > 0)
              ? period.amount!
              : keeper.limitAmount;

          await (db.update(db.budgets)..where((b) => b.id.equals(keeper.id)))
              .write(
            BudgetsCompanion(
              title: Value(meta.title ?? keeper.title),
              note: Value(meta.note ?? keeper.note),
              iconKey: Value(meta.iconKey ?? keeper.iconKey),
              colorHex: Value(colorHex ?? keeper.colorHex),
              periodKind: const Value('range'),
              inputAmount: Value(amount),
              customDays: const Value(null),
              year: const Value(null),
              month: const Value(null),
              startDate: Value(startUtc),
              endDate: Value(endUtc),
              limitAmount: Value(amount),
              updatedAt: Value(DateTime.now().toUtc()),
            ),
          );
          await _replaceCategories(keeper.id, targetCatIds);
        } else {
          final resolvedKind = period.useRange
              ? BudgetPeriodKind.monthly
              : (period.kind == BudgetPeriodKind.range
                  ? BudgetPeriodKind.monthly
                  : period.kind);
          for (final budgetId in matchingIds) {
            final current = budgetById[budgetId]!;
            final amount = (period.amount != null && period.amount! > 0)
                ? period.amount!
                : current.limitAmount;
            final customDays = resolvedKind == BudgetPeriodKind.customDays &&
                    period.days != null &&
                    period.days! > 0
                ? period.days
                : null;

            await (db.update(db.budgets)..where((b) => b.id.equals(budgetId)))
                .write(
              BudgetsCompanion(
                title: Value(meta.title ?? current.title),
                note: Value(meta.note ?? current.note),
                iconKey: Value(meta.iconKey ?? current.iconKey),
                colorHex: Value(colorHex ?? current.colorHex),
                periodKind: Value(resolvedKind.key),
                inputAmount: Value(amount),
                customDays: Value(customDays),
                updatedAt: Value(DateTime.now().toUtc()),
              ),
            );
            await _replaceCategories(budgetId, targetCatIds);
          }
        }
      }
    });

    for (final key in legacyKeys) {
      await prefs.remove(key);
    }
    await prefs.setBool(migratedFlagKey, true);
  }

  String _extractSuffix(String key) {
    if (key.startsWith(metaPrefix)) return key.substring(metaPrefix.length);
    if (key.startsWith(colorPrefix)) return key.substring(colorPrefix.length);
    return key.substring(periodPrefix.length);
  }

  Future<void> _replaceCategories(int budgetId, Set<int> categoryIds) async {
    if (categoryIds.isEmpty) return;
    await (db.delete(db.budgetCategories)
          ..where((bc) => bc.budgetId.equals(budgetId)))
        .go();
    await db.batch((batch) {
      batch.insertAll(
        db.budgetCategories,
        categoryIds
            .map(
              (catId) => BudgetCategoriesCompanion.insert(
                budgetId: budgetId,
                categoryId: catId,
              ),
            )
            .toList(),
      );
    });
  }

  _LegacyMeta _readMeta(int categoryId) {
    final raw = prefs.getString('$metaPrefix$categoryId');
    if (raw == null || raw.isEmpty) return const _LegacyMeta();
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final rawTitle = (decoded['title'] as String?)?.trim();
      final rawNote = (decoded['note'] as String?)?.trim();
      final rawIcon = (decoded['iconKey'] as String?)?.trim();
      final rawIds = decoded['categoryIds'];
      return _LegacyMeta(
        title: (rawTitle == null || rawTitle.isEmpty) ? null : rawTitle,
        note: (rawNote == null || rawNote.isEmpty) ? null : rawNote,
        iconKey: (rawIcon == null || rawIcon.isEmpty) ? null : rawIcon,
        categoryIds: rawIds is List
            ? rawIds.whereType<int>().toList()
            : const <int>[],
      );
    } catch (_) {
      return const _LegacyMeta();
    }
  }

  _LegacyPeriod _readPeriod(int categoryId) {
    final raw = prefs.getString('$periodPrefix$categoryId');
    if (raw == null || raw.isEmpty) return const _LegacyPeriod();
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return _LegacyPeriod(
        kind: BudgetPeriodKind.fromKey(decoded['kind'] as String?),
        amount: decoded['amount'] as int?,
        days: decoded['days'] as int?,
        useRange: decoded['useRange'] as bool? ?? false,
        start: DateTime.tryParse(decoded['start'] as String? ?? ''),
        end: DateTime.tryParse(decoded['end'] as String? ?? ''),
      );
    } catch (_) {
      return const _LegacyPeriod();
    }
  }
}

class _LegacyMeta {
  const _LegacyMeta({
    this.title,
    this.note,
    this.iconKey,
    this.categoryIds = const [],
  });

  final String? title;
  final String? note;
  final String? iconKey;
  final List<int> categoryIds;
}

class _LegacyPeriod {
  const _LegacyPeriod({
    this.kind = BudgetPeriodKind.monthly,
    this.amount,
    this.days,
    this.useRange = false,
    this.start,
    this.end,
  });

  final BudgetPeriodKind kind;
  final int? amount;
  final int? days;
  final bool useRange;
  final DateTime? start;
  final DateTime? end;
}
