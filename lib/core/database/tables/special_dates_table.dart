import 'package:drift/drift.dart';

class SpecialDates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  /// 'birthday', 'anniversary', 'graduation', or 'other'
  TextColumn get kind => text().withDefault(const Constant('other'))();
  IntColumn get month => integer()();
  IntColumn get day => integer()();
  TextColumn get message => text().withLength(min: 1, max: 300)();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    'CHECK (month >= 1 AND month <= 12)',
    'CHECK (day >= 1 AND day <= 31)',
  ];
}
