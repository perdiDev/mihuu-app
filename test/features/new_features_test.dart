import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/backup/data/backup_repository.dart';
import 'package:mihuu/features/gamification/domain/usecases/compute_streak_and_badges_usecase.dart';
import 'package:mihuu/features/recurring/data/repositories/recurring_repository.dart';
import 'package:mihuu/features/recurring/domain/entities/recurring_entity.dart';
import 'package:mihuu/features/savings/domain/entities/savings_goal_entity.dart';
import 'package:mihuu/features/settings/presentation/providers/user_profile_provider.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/spending_mood.dart';

void main() {
  test('SavingsGoalEntity computes integer-safe progress percentage', () {
    final now = DateTime.utc(2026, 12, 23);
    final goal = SavingsGoalEntity(
      id: 1,
      name: 'Liburan',
      targetAmount: 1000000,
      currentAmount: 250000,
      iconKey: 'plane',
      colorHex: 0xFF3B6EA5,
      isCompleted: false,
      createdAt: now,
      updatedAt: now,
    );
    expect(goal.progressPercent, 25);
    expect(goal.remainingAmount, 750000);
  });

  test('RecurringTransactionEntity clamps end-of-month dates', () {
    final next = RecurringTransactionEntity.advanceDate(
      DateTime(2026, 1, 31),
      RecurringPeriod.monthly,
    );
    expect(next, DateTime(2026, 2, 28));
  });

  test('SpendingMood maps keys and Indonesian labels', () {
    expect(SpendingMood.fromKey('impulsive'), SpendingMood.impulsive);
    expect(SpendingMood.fromKey('impulsive')?.label, 'Lapar Mata');
    expect(SpendingMood.fromKey('unknown'), isNull);
  });

  test('UserProfileState generates warm Indonesian greetings', () {
    const profile = UserProfileState(nickname: 'Alya');
    expect(profile.greetingFor(DateTime(2026, 12, 23, 7)), 'Selamat pagi, Alya!');
    expect(profile.greetingFor(DateTime(2026, 12, 23, 13)), 'Selamat siang, Alya!');
    expect(profile.greetingFor(DateTime(2026, 12, 23, 16)), 'Selamat sore, Alya!');
    expect(profile.greetingFor(DateTime(2026, 12, 23, 21)), 'Selamat malam, Alya!');
  });

  test('ComputeStreakAndBadgesUseCase computes streak and unlocks badges', () {
    final today = DateTime(2026, 12, 23);
    final activities = List.generate(7, (i) {
      return TransactionActivityPoint(
        occurredAt: DateTime(2026, 12, 23 - i, 10),
        amount: i == 0 ? 500000 : 15000,
        isIncome: i == 0,
        hasReceiptImage: i < 5,
      );
    });
    final summary = const ComputeStreakAndBadgesUseCase()(
      activities: activities,
      savingsGoalsWithProgress: 1,
      completedSavingsGoals: 0,
      today: today,
    );
    expect(summary.currentStreak, 7);
    expect(summary.longestStreak, 7);
    expect(
      summary.badges.firstWhere((b) => b.id == 'streak_7').unlocked,
      isTrue,
    );
    expect(
      summary.badges.firstWhere((b) => b.id == 'receipt_hunter').unlocked,
      isTrue,
    );
    expect(
      summary.badges.firstWhere((b) => b.id == 'saving_queen').unlocked,
      isTrue,
    );
  });

  test('Recurring processDueItems and Backup JSON/CSV roundtrip work in Drift v5',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final cats = await db.select(db.categories).get();
    final cards = await db.select(db.cards).get();
    final expenseCat = cats.firstWhere((c) => c.type == TransactionType.expense);
    final cashCard = cards.first;

    final recurringRepo = RecurringRepository(db);
    await recurringRepo.save(
      title: 'Spotify',
      amount: 55000,
      type: TransactionKind.expense,
      categoryId: expenseCat.id,
      cardId: cashCard.id,
      frequency: RecurringPeriod.monthly,
      nextDueDate: DateTime(2026, 12, 1),
    );
    final created = await recurringRepo.processDueItems(
      now: DateTime(2026, 12, 23),
    );
    expect(created, 1);

    final backupRepo = BackupRepository(db);
    final jsonStr = await backupRepo.buildJsonBackup();
    final csv = await backupRepo.buildMonthlyCsv(year: 2026, month: 12);
    expect(csv, contains('Spotify'));
    expect(csv, contains('55000'));

    final restoreRes = await backupRepo.restoreFromJsonString(jsonStr);
    expect(restoreRes.success, isTrue);

    final restoredTxs = await db.select(db.transactions).get();
    expect(restoredTxs.length, 1);
    expect(restoredTxs.first.title, 'Spotify');
    expect(restoredTxs.first.amount, 55000);
  });
}
