import 'package:drift/drift.dart';

class ArisanGroups extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  IntColumn get contributionAmount => integer()();
  IntColumn get memberCount => integer().withDefault(const Constant(1))();
  IntColumn get paidCycles => integer().withDefault(const Constant(0))();
  IntColumn get totalCycles => integer().withDefault(const Constant(12))();
  IntColumn get dueDay => integer().withDefault(const Constant(1))();
  BoolColumn get hasReceivedTurn =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get receivedAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
        'CHECK (contribution_amount > 0)',
        'CHECK (member_count > 0)',
        'CHECK (total_cycles > 0)',
        'CHECK (due_day >= 1 AND due_day <= 31)',
      ];
}
