import 'package:drift/drift.dart';

@TableIndex(name: 'idx_budgets_year_month', columns: {#year, #month})
@TableIndex(name: 'idx_budgets_date_range', columns: {#startDate, #endDate})
@TableIndex(name: 'idx_budgets_is_active', columns: {#isActive})
class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get note => text().nullable()();
  TextColumn get iconKey => text().withDefault(const Constant('wallet'))();
  IntColumn get colorHex => integer().nullable()();
  TextColumn get periodKind => text().withDefault(const Constant('monthly'))();
  IntColumn get inputAmount => integer()();
  IntColumn get customDays => integer().nullable()();
  IntColumn get year => integer().nullable()();
  IntColumn get month => integer().nullable()();
  DateTimeColumn get startDate => dateTime().nullable()();
  DateTimeColumn get endDate => dateTime().nullable()();
  IntColumn get limitAmount => integer()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get alertEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get alertThresholdPercent =>
      integer().withDefault(const Constant(80))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
        'CHECK (limit_amount > 0)',
        'CHECK (input_amount > 0)',
        'CHECK (month IS NULL OR (month >= 1 AND month <= 12))',
        'CHECK (custom_days IS NULL OR custom_days > 0)',
        'CHECK (alert_threshold_percent >= 1 AND alert_threshold_percent <= 100)',
      ];
}
