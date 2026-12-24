import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/dashboard/domain/entities/dashboard_module_config.dart';
import 'package:mihuu/features/quick_inbox/domain/entities/quick_draft_entity.dart';
import 'package:mihuu/features/security/presentation/providers/app_lock_provider.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';
import 'package:mihuu/features/transactions/domain/usecases/smart_category_helper.dart';

void main() {
  group('DashboardModules', () {
    test('normalizeCardOrder removes duplicates and appends missing cards', () {
      final normalized = DashboardModules.normalizeCardOrder([
        DashboardModules.cardBalance,
        DashboardModules.cardBalance,
        'unknown_card',
      ]);

      expect(normalized.first, DashboardModules.cardBalance);
      expect(normalized.contains('unknown_card'), isFalse);
      expect(normalized.length, DashboardModules.allCards.length);
      expect(normalized.toSet().length, DashboardModules.allCards.length);
    });
  });

  group('QuickDraftEntity', () {
    test('round-trips JSON with integer IDR amount and UTC timestamp', () {
      final now = DateTime.utc(2026, 12, 24, 1, 30);
      final draft = QuickDraftEntity(
        id: '123',
        amount: 25000,
        createdAtUtc: now,
        note: 'Kopi susu',
      );
      final restored = QuickDraftEntity.fromJson(draft.toJson());
      expect(restored.id, '123');
      expect(restored.amount, 25000);
      expect(restored.note, 'Kopi susu');
      expect(restored.createdAtUtc, now);
    });
  });

  group('PrivacyAuditEntry', () {
    test('round-trips JSON event log entry', () {
      final now = DateTime.utc(2026, 12, 24, 2, 0);
      final entry = PrivacyAuditEntry(
        timestampUtc: now,
        event: PrivacyAuditEvent.failedPin,
      );
      final restored = PrivacyAuditEntry.fromJson(entry.toJson());
      expect(restored.event, PrivacyAuditEvent.failedPin);
      expect(restored.timestampUtc, now);
    });
  });

  group('SmartCategoryHelper', () {
    const cats = [
      CategoryEntity(
        id: 1,
        name: 'Sarapan',
        type: TransactionKind.expense,
        iconKey: 'food',
        colorHex: 0xFFFFD8CC,
        isDefault: true,
      ),
      CategoryEntity(
        id: 2,
        name: 'Tagihan',
        type: TransactionKind.expense,
        iconKey: 'bill',
        colorHex: 0xFFCCE5FF,
        isDefault: true,
      ),
      CategoryEntity(
        id: 3,
        name: 'Jajan',
        type: TransactionKind.expense,
        iconKey: 'coffee',
        colorHex: 0xFFFFE5B4,
        isDefault: true,
      ),
    ];

    TransactionEntity tx({
      required int id,
      required int categoryId,
      required int hour,
      int cardId = 1,
    }) {
      return TransactionEntity(
        id: id,
        title: 'Test $id',
        amount: 20000,
        type: TransactionKind.expense,
        categoryId: categoryId,
        categoryName: 'Cat',
        categoryIconKey: 'food',
        categoryColorHex: 0xFFFFFFFF,
        cardId: cardId,
        occurredAt: DateTime(2026, 12, 20, hour),
        createdAt: DateTime(2026, 12, 20, hour),
      );
    }

    test('suggestForHour ranks morning categories higher at 08:00', () {
      final history = [
        tx(id: 1, categoryId: 1, hour: 8, cardId: 10),
        tx(id: 2, categoryId: 1, hour: 9, cardId: 10),
        tx(id: 3, categoryId: 2, hour: 21, cardId: 20),
      ];
      final suggested = SmartCategoryHelper.suggestForHour(
        categories: cats,
        recentTransactions: history,
        hour: 8,
        limit: 2,
      );
      expect(suggested.first.id, 1);
      expect(
        SmartCategoryHelper.suggestCardId(
          recentTransactions: history,
          hour: 8,
        ),
        10,
      );
    });

    test('sortCategories supports adaptive 30-day frequency and manual order', () {
      final history = [
        tx(id: 1, categoryId: 3, hour: 15),
        tx(id: 2, categoryId: 3, hour: 16),
        tx(id: 3, categoryId: 2, hour: 18),
      ];
      final adaptive = SmartCategoryHelper.sortCategories(
        categories: cats,
        last30DaysTransactions: history,
        adaptive: true,
        manualOrder: const [2, 1, 3],
      );
      expect(adaptive.map((c) => c.id).toList(), [3, 2, 1]);

      final manual = SmartCategoryHelper.sortCategories(
        categories: cats,
        last30DaysTransactions: history,
        adaptive: false,
        manualOrder: const [2, 1, 3],
      );
      expect(manual.map((c) => c.id).toList(), [2, 1, 3]);
    });
  });
}
