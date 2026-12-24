import 'package:drift/drift.dart';

class CoolingOffItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  IntColumn get price => integer()();
  TextColumn get note => text().nullable()();
  IntColumn get durationHours => integer()();
  TextColumn get status => text().withDefault(const Constant('waiting'))();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endsAt => dateTime()();
  DateTimeColumn get resolvedAt => dateTime().nullable()();

  @override
  List<String> get customConstraints => [
    'CHECK (price > 0)',
    'CHECK (duration_hours IN (24, 72))',
  ];
}
