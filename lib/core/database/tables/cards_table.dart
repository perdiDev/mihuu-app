import 'package:drift/drift.dart';

enum CardKind { cash, savings, bank, ewallet, other }

class Cards extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get kind => textEnum<CardKind>()();
  IntColumn get initialBalance => integer().withDefault(const Constant(0))();
  IntColumn get colorHex => integer()();
  TextColumn get iconKey => text()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => ['CHECK (initial_balance >= 0)'];
}
