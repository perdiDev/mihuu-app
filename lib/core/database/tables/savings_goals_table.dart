import 'package:drift/drift.dart';

import 'cards_table.dart';

class SavingsGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  IntColumn get targetAmount => integer()();
  IntColumn get currentAmount => integer().withDefault(const Constant(0))();
  TextColumn get iconKey => text().withLength(min: 1, max: 50)();
  IntColumn get colorHex => integer()();
  IntColumn get defaultCardId => integer()
      .nullable()
      .references(Cards, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get targetDate => dateTime().nullable()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    'CHECK (target_amount > 0)',
    'CHECK (current_amount >= 0)',
  ];
}
