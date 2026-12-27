import 'package:drift/drift.dart';

enum CardKind { cash, savings, bank, ewallet, paylater, other }

class Cards extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get kind => textEnum<CardKind>()();
  IntColumn get initialBalance => integer().withDefault(const Constant(0))();
  IntColumn get creditLimit => integer().withDefault(const Constant(0))();
  IntColumn get billingDay => integer().nullable()();
  IntColumn get dueDay => integer().nullable()();
  IntColumn get colorHex => integer()();
  TextColumn get iconKey => text()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    'CHECK (initial_balance >= 0)',
    'CHECK (credit_limit >= 0)',
    'CHECK (billing_day IS NULL OR (billing_day >= 1 AND billing_day <= 31))',
    'CHECK (due_day IS NULL OR (due_day >= 1 AND due_day <= 31))',
  ];
}
