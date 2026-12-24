import 'package:drift/drift.dart';

@TableIndex(name: 'idx_time_capsules_unlock_at', columns: {#unlockAt})
class TimeCapsules extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  TextColumn get message => text().withLength(min: 1, max: 1000)();
  IntColumn get targetAmount => integer().nullable()();
  DateTimeColumn get unlockAt => dateTime()();
  DateTimeColumn get openedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    'CHECK (target_amount IS NULL OR target_amount >= 0)',
  ];
}
