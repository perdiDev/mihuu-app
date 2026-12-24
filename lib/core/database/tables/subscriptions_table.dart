import 'package:drift/drift.dart';

@TableIndex(name: 'idx_subscriptions_next_billing', columns: {#nextBillingDate})
class Subscriptions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  IntColumn get amount => integer()();
  /// 'weekly', 'monthly', or 'yearly'
  TextColumn get billingCycle => text().withDefault(const Constant('monthly'))();
  BoolColumn get isFreeTrial => boolean().withDefault(const Constant(false))();
  DateTimeColumn get trialEndsAt => dateTime().nullable()();
  DateTimeColumn get nextBillingDate => dateTime()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => ['CHECK (amount >= 0)'];
}
