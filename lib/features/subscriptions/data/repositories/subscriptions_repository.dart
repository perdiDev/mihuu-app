import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/subscription_entity.dart';

class SubscriptionsRepository {
  const SubscriptionsRepository(this._db);

  final AppDatabase _db;

  Stream<List<SubscriptionEntity>> watchAll() {
    final q = _db.select(_db.subscriptions)
      ..orderBy([
        (t) => OrderingTerm.desc(t.isActive),
        (t) => OrderingTerm.asc(t.nextBillingDate),
      ]);
    return q.watch().map((rows) => rows.map(_map).toList());
  }

  Future<int> addSubscription({
    required String name,
    required int amount,
    required SubscriptionCycle billingCycle,
    required bool isFreeTrial,
    DateTime? trialEndsAt,
    required DateTime nextBillingDate,
    String? note,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('Nama langganan wajib diisi.');
    }
    if (amount < 0) {
      throw ArgumentError('Biaya tidak boleh negatif.');
    }
    return _db.into(_db.subscriptions).insert(
          SubscriptionsCompanion.insert(
            name: trimmedName,
            amount: amount,
            billingCycle: Value(billingCycle.key),
            isFreeTrial: Value(isFreeTrial),
            trialEndsAt: Value(trialEndsAt?.toUtc()),
            nextBillingDate: nextBillingDate.toUtc(),
            isActive: const Value(true),
            note: Value(note?.trim().isEmpty == true ? null : note?.trim()),
            createdAt: Value(DateTime.now().toUtc()),
          ),
        );
  }

  Future<void> toggleActive(int id, {required bool isActive}) {
    return (_db.update(_db.subscriptions)..where((t) => t.id.equals(id))).write(
      SubscriptionsCompanion(isActive: Value(isActive)),
    );
  }

  Future<void> deleteSubscription(int id) {
    return (_db.delete(_db.subscriptions)..where((t) => t.id.equals(id))).go();
  }

  SubscriptionEntity _map(Subscription row) {
    return SubscriptionEntity(
      id: row.id,
      name: row.name,
      amount: row.amount,
      billingCycle: SubscriptionCycle.fromKey(row.billingCycle),
      isFreeTrial: row.isFreeTrial,
      trialEndsAt: row.trialEndsAt,
      nextBillingDate: row.nextBillingDate,
      isActive: row.isActive,
      note: row.note,
      createdAt: row.createdAt,
    );
  }
}
