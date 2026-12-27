import 'package:drift/drift.dart';

import '../../features/transactions/domain/entities/transaction_nature.dart';
import 'app_database.dart';

/// Populates an isolated in-memory [AppDatabase] with rich, realistic
/// Indonesian personal finance data for Mode Pamer (Showcase / Demo Mode).
///
/// Dates are anchored to [referenceNow] (default: [DateTime.now]) so charts
/// always show data from today back through the previous 6 months.
Future<void> seedDemoDatabase(
  AppDatabase db, {
  DateTime? referenceNow,
}) async {
  final now = referenceNow ?? DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final createdUtc = today.toUtc();

  // 1. Seed additional cards/wallets besides default Cash & Tabungan.
  final existingCards = await db.select(db.cards).get();
  final cardByName = <String, int>{
    for (final c in existingCards) c.name.trim().toLowerCase(): c.id,
  };

  Future<int> ensureCard({
    required String name,
    required CardKind kind,
    required int initialBalance,
    required int colorHex,
    required String iconKey,
  }) async {
    final existing = cardByName[name.trim().toLowerCase()];
    if (existing != null) return existing;
    final id = await db.into(db.cards).insert(
          CardsCompanion.insert(
            name: name,
            kind: kind,
            initialBalance: Value(initialBalance),
            colorHex: colorHex,
            iconKey: iconKey,
            isDefault: const Value(false),
            createdAt: Value(createdUtc),
            updatedAt: Value(createdUtc),
          ),
        );
    cardByName[name.trim().toLowerCase()] = id;
    return id;
  }

  final cashId = cardByName['cash'] ?? existingCards.first.id;
  final savingsCardId = cardByName['tabungan'] ?? existingCards.first.id;

  // Give default cards realistic starting balances in demo mode.
  await (db.update(db.cards)..where((c) => c.id.equals(cashId))).write(
    const CardsCompanion(initialBalance: Value(450000)),
  );
  await (db.update(db.cards)..where((c) => c.id.equals(savingsCardId))).write(
    const CardsCompanion(initialBalance: Value(6500000)),
  );

  final bcaId = await ensureCard(
    name: 'BCA Utama',
    kind: CardKind.bank,
    initialBalance: 4200000,
    colorHex: 0xFF2B6CB0,
    iconKey: 'account_balance',
  );
  final mandiriId = await ensureCard(
    name: 'Mandiri Payroll',
    kind: CardKind.bank,
    initialBalance: 3100000,
    colorHex: 0xFFD69E2E,
    iconKey: 'credit_card',
  );
  final gopayId = await ensureCard(
    name: 'GoPay',
    kind: CardKind.ewallet,
    initialBalance: 650000,
    colorHex: 0xFF00AA13,
    iconKey: 'smartphone',
  );
  final ovoId = await ensureCard(
    name: 'OVO',
    kind: CardKind.ewallet,
    initialBalance: 420000,
    colorHex: 0xFF6B46C1,
    iconKey: 'wallet',
  );
  final seabankId = await ensureCard(
    name: 'SeaBank',
    kind: CardKind.savings,
    initialBalance: 5000000,
    colorHex: 0xFFDD6B20,
    iconKey: 'savings',
  );

  // 2. Resolve seeded categories by (type, lowercased name).
  final allCategories = await db.select(db.categories).get();
  final catMap = <(TransactionType, String), int>{
    for (final cat in allCategories)
      (cat.type, cat.name.trim().toLowerCase()): cat.id,
  };

  int expCat(String name) =>
      catMap[(TransactionType.expense, name.toLowerCase())] ??
      allCategories
          .firstWhere((c) => c.type == TransactionType.expense)
          .id;

  int incCat(String name) =>
      catMap[(TransactionType.income, name.toLowerCase())] ??
      allCategories
          .firstWhere((c) => c.type == TransactionType.income)
          .id;

  final txRows = <TransactionsCompanion>[];

  void addTx({
    required String title,
    required int amount,
    required TransactionType type,
    TransactionNature nature = TransactionNature.regular,
    required int categoryId,
    required int cardId,
    required DateTime localTime,
    String? note,
    String? tag,
    String? mood,
    bool isWorthIt = false,
    bool isPinned = false,
    String? postPurchaseRating,
    String? transferGroupId,
  }) {
    final safeLocal = localTime.isAfter(now) ? now : localTime;
    final utc = safeLocal.toUtc();
    txRows.add(
      TransactionsCompanion.insert(
        title: title,
        amount: amount,
        type: type,
        nature: Value(nature),
        categoryId: categoryId,
        cardId: cardId,
        occurredAt: utc,
        note: Value(note),
        tag: Value(tag),
        mood: Value(mood),
        isWorthIt: Value(isWorthIt),
        isPinned: Value(isPinned),
        postPurchaseRating: Value(postPurchaseRating),
        transferGroupId: Value(transferGroupId),
        createdAt: Value(utc),
      ),
    );
  }

  void addTransfer({
    required String groupId,
    required String title,
    required int amount,
    required int fromCardId,
    required int toCardId,
    required DateTime localTime,
    String? note,
  }) {
    addTx(
      title: title,
      amount: amount,
      type: TransactionType.expense,
      nature: TransactionNature.walletTransfer,
      categoryId: expCat('Lainnya'),
      cardId: fromCardId,
      localTime: localTime,
      note: note ?? 'Transfer keluar',
      transferGroupId: groupId,
    );
    addTx(
      title: title,
      amount: amount,
      type: TransactionType.income,
      nature: TransactionNature.walletTransfer,
      categoryId: incCat('Lainnya'),
      cardId: toCardId,
      localTime: localTime.add(const Duration(seconds: 5)),
      note: note ?? 'Transfer masuk',
      transferGroupId: groupId,
    );
  }

  DateTime clampedDay(int year, int month, int day, int hour, int minute) {
    final lastDay = DateTime(year, month + 1, 0).day;
    final safeDay = day.clamp(1, lastDay);
    return DateTime(year, month, safeDay, hour, minute);
  }

  // 3. Seed 6 months of realistic monthly history (current month + 5 previous).
  for (var monthsAgo = 5; monthsAgo >= 0; monthsAgo--) {
    final monthAnchor = DateTime(today.year, today.month - monthsAgo, 1);
    final y = monthAnchor.year;
    final m = monthAnchor.month;
    final isCurrentMonth = monthsAgo == 0;
    final maxDay = isCurrentMonth ? today.day : DateTime(y, m + 1, 0).day;

    void addMonthly(
      int preferredDay, {
      required String title,
      required int amount,
      required TransactionType type,
      required int categoryId,
      required int cardId,
      int hour = 12,
      int minute = 0,
      String? note,
      String? tag,
      String? mood,
      bool isWorthIt = false,
      bool isPinned = false,
      String? rating,
    }) {
      if (isCurrentMonth && preferredDay > today.day) return;
      final dt = clampedDay(y, m, preferredDay.clamp(1, maxDay), hour, minute);
      addTx(
        title: title,
        amount: amount,
        type: type,
        categoryId: categoryId,
        cardId: cardId,
        localTime: dt,
        note: note,
        tag: tag,
        mood: mood,
        isWorthIt: isWorthIt,
        isPinned: isPinned,
        postPurchaseRating: rating,
      );
    }

    // Monthly Income (slight natural variation per month)
    final salaryBonus = (5 - monthsAgo) * 100000;
    addMonthly(
      1,
      title: 'Gaji Bulanan',
      amount: 9500000 + salaryBonus,
      type: TransactionType.income,
      categoryId: incCat('Gaji'),
      cardId: mandiriId,
      hour: 9,
      minute: 0,
      note: 'Transfer payroll bulanan',
      tag: 'gaji',
      mood: 'happy',
      isPinned: isCurrentMonth,
    );

    if (monthsAgo.isEven) {
      addMonthly(
        10,
        title: 'Proyek Desain UI Freelance',
        amount: 1750000 + (monthsAgo * 150000),
        type: TransactionType.income,
        categoryId: incCat('Freelance'),
        cardId: bcaId,
        hour: 15,
        minute: 30,
        note: 'Pembayaran termin klien lokal',
        tag: 'freelance',
        mood: 'happy',
      );
    } else {
      addMonthly(
        12,
        title: 'Omzet Toko Online',
        amount: 1250000 + (monthsAgo * 120000),
        type: TransactionType.income,
        categoryId: incCat('Usaha & Jualan'),
        cardId: bcaId,
        hour: 17,
        minute: 15,
        note: 'Penjualan minggu kedua',
        tag: 'bisnis',
      );
    }

    addMonthly(
      18,
      title: 'Bunga & Dividen Tabungan',
      amount: 185000 + (monthsAgo * 15000),
      type: TransactionType.income,
      categoryId: incCat('Investasi & Dividen'),
      cardId: seabankId,
      hour: 8,
      minute: 0,
      tag: 'investasi',
    );

    if (monthsAgo == 1 || monthsAgo == 4) {
      addMonthly(
        22,
        title: 'Bonus Kinerja Kuartal',
        amount: 2500000,
        type: TransactionType.income,
        categoryId: incCat('Bonus'),
        cardId: mandiriId,
        hour: 14,
        minute: 0,
        tag: 'bonus',
        mood: 'happy',
      );
    }

    // Core Fixed Monthly Expenses
    addMonthly(
      2,
      title: 'Bayar Kos / Kontrakan',
      amount: 1800000,
      type: TransactionType.expense,
      categoryId: expCat('Tempat Tinggal'),
      cardId: bcaId,
      hour: 10,
      minute: 0,
      note: 'Termasuk air bersih & sampah',
      tag: 'rumah',
      isWorthIt: true,
    );

    addMonthly(
      4,
      title: 'Token Listrik & Air',
      amount: 280000 + (monthsAgo % 3) * 35000,
      type: TransactionType.expense,
      categoryId: expCat('Tagihan'),
      cardId: bcaId,
      hour: 11,
      minute: 10,
      tag: 'tagihan',
    );

    addMonthly(
      5,
      title: 'Wi-Fi Rumah & Paket Data',
      amount: 399000,
      type: TransactionType.expense,
      categoryId: expCat('Internet & Pulsa'),
      cardId: bcaId,
      hour: 9,
      minute: 45,
      tag: 'internet',
    );

    // Recurring-like monthly variable spending
    final groceriesBase = 620000 + ((5 - monthsAgo) % 3) * 85000;
    addMonthly(
      6,
      title: 'Belanja Bulanan Supermarket',
      amount: groceriesBase,
      type: TransactionType.expense,
      categoryId: expCat('Groceries'),
      cardId: bcaId,
      hour: 16,
      minute: 30,
      note: 'Beras, telur, sayur, buah, kebutuhan dapur',
      tag: 'dapur',
      isWorthIt: true,
      rating: 'worth_it',
    );

    addMonthly(
      8,
      title: 'Isi Bensin Full Tank',
      amount: 195000 + (monthsAgo % 2) * 25000,
      type: TransactionType.expense,
      categoryId: expCat('Bensin & Parkir'),
      cardId: cashId,
      hour: 8,
      minute: 20,
      tag: 'kendaraan',
    );

    addMonthly(
      9,
      title: 'Nongkrong & Kopi Weekend',
      amount: 115000 + (monthsAgo % 4) * 22000,
      type: TransactionType.expense,
      categoryId: expCat('Kopi & Nongkrong'),
      cardId: gopayId,
      hour: 19,
      minute: 30,
      tag: 'kopi',
      mood: 'happy',
      isWorthIt: true,
    );

    addMonthly(
      11,
      title: 'Makan Siang Warteg & Katering',
      amount: 42000 + (monthsAgo % 3) * 6000,
      type: TransactionType.expense,
      categoryId: expCat('Makan & Minum'),
      cardId: gopayId,
      hour: 12,
      minute: 25,
      tag: 'makan',
    );

    addMonthly(
      13,
      title: 'Vitamin & Cek Kesehatan',
      amount: 165000 + (monthsAgo % 2) * 55000,
      type: TransactionType.expense,
      categoryId: expCat('Kesehatan'),
      cardId: bcaId,
      hour: 10,
      minute: 40,
      tag: 'sehat',
      isWorthIt: true,
    );

    addMonthly(
      15,
      title: 'Belanja Pakaian & Kebutuhan',
      amount: 320000 + ((monthsAgo * 7) % 4) * 90000,
      type: TransactionType.expense,
      categoryId: expCat('Belanja'),
      cardId: ovoId,
      hour: 14,
      minute: 15,
      tag: 'belanja',
      mood: 'neutral',
      rating: monthsAgo == 2 ? 'regret' : 'worth_it',
    );

    addMonthly(
      17,
      title: 'Nonton Bioskop & Streaming',
      amount: 145000 + (monthsAgo % 3) * 35000,
      type: TransactionType.expense,
      categoryId: expCat('Hiburan'),
      cardId: gopayId,
      hour: 20,
      minute: 0,
      tag: 'hiburan',
      mood: 'happy',
    );

    addMonthly(
      20,
      title: 'Skincare & Potong Rambut',
      amount: 210000 + (monthsAgo % 2) * 45000,
      type: TransactionType.expense,
      categoryId: expCat('Perawatan Diri'),
      cardId: ovoId,
      hour: 13,
      minute: 50,
      tag: 'perawatan',
    );

    addMonthly(
      23,
      title: 'Buku & Kursus Online',
      amount: 189000 + (monthsAgo % 2) * 60000,
      type: TransactionType.expense,
      categoryId: expCat('Pendidikan'),
      cardId: bcaId,
      hour: 21,
      minute: 10,
      tag: 'belajar',
      isWorthIt: true,
      rating: 'worth_it',
    );

    addMonthly(
      25,
      title: 'Donasi & Traktir Keluarga',
      amount: 250000,
      type: TransactionType.expense,
      categoryId: expCat('Hadiah & Donasi'),
      cardId: bcaId,
      hour: 18,
      minute: 0,
      tag: 'berbagi',
      mood: 'happy',
    );

    if (monthsAgo == 3) {
      addMonthly(
        26,
        title: 'Tiket Kereta & Hotel Weekend',
        amount: 1350000,
        type: TransactionType.expense,
        categoryId: expCat('Liburan & Travel'),
        cardId: bcaId,
        hour: 11,
        minute: 30,
        note: 'Short escape Bandung',
        tag: 'liburan',
        mood: 'happy',
        isWorthIt: true,
      );
    }

    // Monthly internal transfer to savings
    if (!isCurrentMonth || today.day >= 3) {
      addTransfer(
        groupId: 'demo_tf_sav_${y}_$m',
        title: 'Transfer ke SeaBank',
        amount: 1500000,
        fromCardId: mandiriId,
        toCardId: seabankId,
        localTime: clampedDay(y, m, 3, 10, 5),
        note: 'Sisihkan tabungan otomatis awal bulan',
      );
    }

    // Extra spread transactions for past months so charts look organic.
    if (!isCurrentMonth) {
      for (final d in [7, 14, 21, 27]) {
        addMonthly(
          d,
          title: d.isEven ? 'Makan Malam & Jajan' : 'Ojol Aktivitas Harian',
          amount: d.isEven ? 58000 + (d * 1000) : 24000 + (monthsAgo * 2000),
          type: TransactionType.expense,
          categoryId: d.isEven ? expCat('Jajan') : expCat('Transport'),
          cardId: d.isEven ? gopayId : ovoId,
          hour: d.isEven ? 19 : 8,
          minute: 20,
          tag: d.isEven ? 'jajan' : 'transport',
        );
      }
    }
  }

  // 4. Dense recent-day activity (today back through 13 days ago) so daily/weekly charts shine.
  final recentTemplates = <(String, int, String, int, String?, String?)>[
    ('Kopi Susu Gula Aren', 28000, 'Kopi & Nongkrong', gopayId, 'kopi', 'happy'),
    ('Makan Siang Ayam Bakar', 36000, 'Makan & Minum', gopayId, 'makan', 'neutral'),
    ('Ojol Berangkat Kerja', 19000, 'Transport', ovoId, 'transport', null),
    ('Camilan Sore & Es Teh', 22000, 'Jajan', cashId, 'jajan', 'happy'),
    ('Belanja Sayur & Buah', 94000, 'Groceries', cashId, 'dapur', null),
    ('Parkir & Tol Harian', 27000, 'Bensin & Parkir', ovoId, 'kendaraan', null),
    ('Makan Malam Mie & Dimsum', 52000, 'Makan & Minum', gopayId, 'makan', 'happy'),
    ('Cashback Promo QRIS', 15000, 'Cashback & Refund', gopayId, 'cashback', 'happy'),
  ];

  for (var daysAgo = 13; daysAgo >= 0; daysAgo--) {
    final dayDate = today.subtract(Duration(days: daysAgo));
    final first = recentTemplates[daysAgo % recentTemplates.length];
    final second = recentTemplates[(daysAgo + 3) % recentTemplates.length];

    // Morning / midday entry
    addTx(
      title: first.$1,
      amount: first.$2 + ((daysAgo % 3) * 3000),
      type: first.$3 == 'Cashback & Refund'
          ? TransactionType.income
          : TransactionType.expense,
      categoryId: first.$3 == 'Cashback & Refund'
          ? incCat(first.$3)
          : expCat(first.$3),
      cardId: first.$4,
      localTime: DateTime(dayDate.year, dayDate.month, dayDate.day, 9, 15),
      tag: first.$5,
      mood: first.$6,
      isWorthIt: first.$3 == 'Groceries',
    );

    // Afternoon / evening entry for richer daily bar variance
    if (daysAgo % 2 == 0 || daysAgo <= 2) {
      addTx(
        title: second.$1,
        amount: second.$2 + ((daysAgo % 4) * 5000),
        type: second.$3 == 'Cashback & Refund'
            ? TransactionType.income
            : TransactionType.expense,
        categoryId: second.$3 == 'Cashback & Refund'
            ? incCat(second.$3)
            : expCat(second.$3),
        cardId: second.$4,
        localTime: DateTime(dayDate.year, dayDate.month, dayDate.day, 17, 45),
        tag: second.$5,
        mood: second.$6,
      );
    }
  }

  // Extra top-up transfer today / yesterday so transfer filter & cards showcase nicely.
  addTransfer(
    groupId: 'demo_tf_gopay_now',
    title: 'Top Up GoPay',
    amount: 250000,
    fromCardId: bcaId,
    toCardId: gopayId,
    localTime: DateTime(today.year, today.month, today.day, 8, 30),
    note: 'Isi saldo e-wallet minggu ini',
  );

  await db.batch((b) {
    b.insertAll(db.transactions, txRows);
  });

  // 5. Seed Budgets (Monthly, Weekly, Yearly) + category mappings.
  Future<void> addBudget({
    required String title,
    required String iconKey,
    required int colorHex,
    required String periodKind,
    required int limitAmount,
    required List<int> categoryIds,
    String? note,
    int alertThresholdPercent = 80,
  }) async {
    final isMonthly = periodKind == 'monthly';
    final budgetId = await db.into(db.budgets).insert(
          BudgetsCompanion.insert(
            title: title,
            note: Value(note),
            iconKey: Value(iconKey),
            colorHex: Value(colorHex),
            periodKind: Value(periodKind),
            inputAmount: limitAmount,
            year: Value(isMonthly ? today.year : null),
            month: Value(isMonthly ? today.month : null),
            limitAmount: limitAmount,
            isActive: const Value(true),
            alertEnabled: const Value(true),
            alertThresholdPercent: Value(alertThresholdPercent),
            createdAt: Value(createdUtc),
            updatedAt: Value(createdUtc),
          ),
        );
    await db.batch((b) {
      b.insertAll(
        db.budgetCategories,
        [
          for (final catId in categoryIds)
            BudgetCategoriesCompanion.insert(
              budgetId: budgetId,
              categoryId: catId,
            ),
        ],
      );
    });
  }

  await addBudget(
    title: 'Makan & Kopi',
    iconKey: 'restaurant',
    colorHex: 0xFFF2A7A0,
    periodKind: 'monthly',
    limitAmount: 1200000,
    categoryIds: [expCat('Makan & Minum'), expCat('Kopi & Nongkrong'), expCat('Jajan')],
    note: 'Termasuk makan siang, jajan, dan ngopi',
  );
  await addBudget(
    title: 'Belanja & Groceries',
    iconKey: 'shopping_bag',
    colorHex: 0xFFD7A8C8,
    periodKind: 'monthly',
    limitAmount: 1400000,
    categoryIds: [expCat('Belanja'), expCat('Groceries')],
    note: 'Kebutuhan dapur dan barang harian',
  );
  await addBudget(
    title: 'Transportasi',
    iconKey: 'directions_bus',
    colorHex: 0xFF9AC5DB,
    periodKind: 'monthly',
    limitAmount: 450000,
    categoryIds: [expCat('Transport'), expCat('Bensin & Parkir')],
    alertThresholdPercent: 75,
  );
  await addBudget(
    title: 'Jajan Mingguan',
    iconKey: 'coffee',
    colorHex: 0xFFD9A982,
    periodKind: 'weekly',
    limitAmount: 150000,
    categoryIds: [expCat('Kopi & Nongkrong'), expCat('Jajan')],
    note: 'Biar jajan tetap terkendali tiap pekan',
  );
  await addBudget(
    title: 'Liburan & Travel',
    iconKey: 'plane',
    colorHex: 0xFF8ECAE6,
    periodKind: 'yearly',
    limitAmount: 6000000,
    categoryIds: [expCat('Liburan & Travel')],
    note: 'Pos liburan sepanjang tahun',
  );

  // 6. Seed Savings Goals (Celengan).
  await db.batch((b) {
    b.insertAll(db.savingsGoals, [
      SavingsGoalsCompanion.insert(
        name: 'Dana Darurat',
        targetAmount: 15000000,
        currentAmount: const Value(9750000),
        iconKey: 'shield',
        colorHex: 0xFF2E6F4E,
        targetDate: Value(DateTime(today.year + 1, 6, 1).toUtc()),
        createdAt: Value(createdUtc),
        updatedAt: Value(createdUtc),
      ),
      SavingsGoalsCompanion.insert(
        name: 'Liburan ke Bali',
        targetAmount: 5000000,
        currentAmount: const Value(3250000),
        iconKey: 'plane',
        colorHex: 0xFF3B82A6,
        targetDate: Value(today.add(const Duration(days: 120)).toUtc()),
        createdAt: Value(createdUtc),
        updatedAt: Value(createdUtc),
      ),
      SavingsGoalsCompanion.insert(
        name: 'Upgrade Laptop',
        targetAmount: 18000000,
        currentAmount: const Value(6400000),
        iconKey: 'laptop',
        colorHex: 0xFF7B61A8,
        targetDate: Value(today.add(const Duration(days: 240)).toUtc()),
        createdAt: Value(createdUtc),
        updatedAt: Value(createdUtc),
      ),
      SavingsGoalsCompanion.insert(
        name: 'Sepatu Lari Baru',
        targetAmount: 1200000,
        currentAmount: const Value(1200000),
        iconKey: 'sparkles',
        colorHex: 0xFFD99A6C,
        isCompleted: const Value(true),
        targetDate: Value(today.subtract(const Duration(days: 15)).toUtc()),
        createdAt: Value(createdUtc),
        updatedAt: Value(createdUtc),
      ),
    ]);
  });

  // 7. Seed Subscriptions (including 1 trial ending soon for notice banner).
  await db.batch((b) {
    b.insertAll(db.subscriptions, [
      SubscriptionsCompanion.insert(
        name: 'Spotify Premium',
        amount: 54990,
        billingCycle: const Value('monthly'),
        nextBillingDate: today.add(const Duration(days: 9)).toUtc(),
        note: const Value('Paket Individual'),
        createdAt: Value(createdUtc),
      ),
      SubscriptionsCompanion.insert(
        name: 'Netflix Standard',
        amount: 120000,
        billingCycle: const Value('monthly'),
        nextBillingDate: today.add(const Duration(days: 16)).toUtc(),
        createdAt: Value(createdUtc),
      ),
      SubscriptionsCompanion.insert(
        name: 'iCloud+ 50GB',
        amount: 15000,
        billingCycle: const Value('monthly'),
        nextBillingDate: today.add(const Duration(days: 4)).toUtc(),
        createdAt: Value(createdUtc),
      ),
      SubscriptionsCompanion.insert(
        name: 'Canva Pro (Trial)',
        amount: 95000,
        billingCycle: const Value('monthly'),
        isFreeTrial: const Value(true),
        trialEndsAt: Value(today.add(const Duration(days: 1)).toUtc()),
        nextBillingDate: today.add(const Duration(days: 1)).toUtc(),
        note: const Value('Cek dulu sebelum auto-debit'),
        createdAt: Value(createdUtc),
      ),
    ]);
  });

  // 8. Seed Recurring Transactions.
  await db.batch((b) {
    b.insertAll(db.recurringTransactions, [
      RecurringTransactionsCompanion.insert(
        title: 'Gaji Bulanan',
        amount: 10000000,
        type: TransactionType.income,
        categoryId: incCat('Gaji'),
        cardId: mandiriId,
        frequency: RecurringFrequency.monthly,
        nextDueDate: DateTime(today.year, today.month + 1, 1, 9, 0).toUtc(),
        note: const Value('Otomatis setiap tanggal 1'),
        createdAt: Value(createdUtc),
      ),
      RecurringTransactionsCompanion.insert(
        title: 'Bayar Kos / Kontrakan',
        amount: 1800000,
        type: TransactionType.expense,
        categoryId: expCat('Tempat Tinggal'),
        cardId: bcaId,
        frequency: RecurringFrequency.monthly,
        nextDueDate: DateTime(today.year, today.month + 1, 2, 10, 0).toUtc(),
        createdAt: Value(createdUtc),
      ),
      RecurringTransactionsCompanion.insert(
        title: 'Wi-Fi Rumah',
        amount: 399000,
        type: TransactionType.expense,
        categoryId: expCat('Internet & Pulsa'),
        cardId: bcaId,
        frequency: RecurringFrequency.monthly,
        nextDueDate: DateTime(today.year, today.month + 1, 5, 9, 0).toUtc(),
        createdAt: Value(createdUtc),
      ),
    ]);
  });

  // 9. Seed Transaction Templates.
  await db.batch((b) {
    b.insertAll(db.transactionTemplates, [
      TransactionTemplatesCompanion.insert(
        title: 'Kopi Susu Gula Aren',
        amount: 28000,
        type: TransactionType.expense,
        categoryId: expCat('Kopi & Nongkrong'),
        cardId: gopayId,
        iconKey: 'coffee',
        note: const Value('Ngopi pagi'),
        createdAt: Value(createdUtc),
      ),
      TransactionTemplatesCompanion.insert(
        title: 'Ojol ke Kantor',
        amount: 20000,
        type: TransactionType.expense,
        categoryId: expCat('Transport'),
        cardId: ovoId,
        iconKey: 'directions_bus',
        createdAt: Value(createdUtc),
      ),
      TransactionTemplatesCompanion.insert(
        title: 'Makan Siang',
        amount: 35000,
        type: TransactionType.expense,
        categoryId: expCat('Makan & Minum'),
        cardId: gopayId,
        iconKey: 'restaurant',
        createdAt: Value(createdUtc),
      ),
      TransactionTemplatesCompanion.insert(
        title: 'Isi Bensin Motor',
        amount: 45000,
        type: TransactionType.expense,
        categoryId: expCat('Bensin & Parkir'),
        cardId: cashId,
        iconKey: 'fuel',
        createdAt: Value(createdUtc),
      ),
    ]);
  });

  // 10. Seed other showcase features (Cooling Off, Shopping List, Warranty, Arisan, Vault, Price Book, Time Capsule, Special Dates).
  await db.batch((b) {
    b.insertAll(db.coolingOffItems, [
      CoolingOffItemsCompanion.insert(
        name: 'Mechanical Keyboard',
        price: 890000,
        note: const Value('Tahan dulu 72 jam, masih butuh atau cuma lapar mata?'),
        durationHours: 72,
        status: const Value('waiting'),
        startedAt: today.subtract(const Duration(hours: 18)).toUtc(),
        endsAt: today.add(const Duration(hours: 54)).toUtc(),
      ),
      CoolingOffItemsCompanion.insert(
        name: 'Jaket Denim Diskon',
        price: 450000,
        durationHours: 24,
        status: const Value('resisted'),
        startedAt: today.subtract(const Duration(days: 6)).toUtc(),
        endsAt: today.subtract(const Duration(days: 5)).toUtc(),
        resolvedAt: Value(today.subtract(const Duration(days: 5)).toUtc()),
      ),
    ]);

    b.insertAll(db.shoppingItems, [
      ShoppingItemsCompanion.insert(
        listName: const Value('Belanja Mingguan'),
        name: 'Beras 5 kg',
        estimatedPrice: const Value(74000),
        isChecked: const Value(true),
        createdAt: Value(createdUtc),
      ),
      ShoppingItemsCompanion.insert(
        listName: const Value('Belanja Mingguan'),
        name: 'Telur 1 kg',
        estimatedPrice: const Value(29000),
        isChecked: const Value(false),
        createdAt: Value(createdUtc),
      ),
      ShoppingItemsCompanion.insert(
        listName: const Value('Belanja Mingguan'),
        name: 'Minyak Goreng 2L',
        estimatedPrice: const Value(38000),
        isChecked: const Value(false),
        createdAt: Value(createdUtc),
      ),
      ShoppingItemsCompanion.insert(
        listName: const Value('Belanja Mingguan'),
        name: 'Susu UHT 1L',
        estimatedPrice: const Value(19500),
        quantity: const Value(2),
        isChecked: const Value(false),
        createdAt: Value(createdUtc),
      ),
    ]);

    b.insertAll(db.trackedItems, [
      TrackedItemsCompanion.insert(
        name: 'Headphone Wireless',
        itemKind: const Value('warranty'),
        purchaseDate: today.subtract(const Duration(days: 90)).toUtc(),
        expiryDate: today.add(const Duration(days: 275)).toUtc(),
        note: const Value('Garansi resmi 1 tahun'),
        createdAt: Value(createdUtc),
      ),
      TrackedItemsCompanion.insert(
        name: 'Filter Air Minum',
        itemKind: const Value('restock'),
        purchaseDate: today.subtract(const Duration(days: 50)).toUtc(),
        expiryDate: today.add(const Duration(days: 10)).toUtc(),
        note: const Value('Ganti setiap 2 bulan'),
        createdAt: Value(createdUtc),
      ),
    ]);

    b.insertAll(db.arisanGroups, [
      ArisanGroupsCompanion.insert(
        name: 'Arisan Teman Kantor',
        contributionAmount: 250000,
        memberCount: const Value(10),
        paidCycles: const Value(4),
        totalCycles: const Value(10),
        dueDay: const Value(15),
        notes: const Value('Kocok tiap tanggal 15 lewat grup'),
        createdAt: Value(createdUtc),
      ),
    ]);

    b.insertAll(db.favoriteAccounts, [
      FavoriteAccountsCompanion.insert(
        label: 'BCA Pribadi (Demo)',
        category: const Value('bank'),
        providerName: 'BCA',
        accountNumber: '1234567890',
        accountHolder: const Value('Pemilik Mihuu'),
        createdAt: Value(createdUtc),
      ),
      FavoriteAccountsCompanion.insert(
        label: 'GoPay Utama (Demo)',
        category: const Value('ewallet'),
        providerName: 'GoPay',
        accountNumber: '081234567890',
        accountHolder: const Value('Pemilik Mihuu'),
        createdAt: Value(createdUtc),
      ),
      FavoriteAccountsCompanion.insert(
        label: 'Token Listrik Kos',
        category: const Value('utility'),
        providerName: 'PLN',
        accountNumber: '54123456789',
        accountHolder: const Value('Kamar 2B'),
        createdAt: Value(createdUtc),
      ),
    ]);

    b.insertAll(db.priceBookEntries, [
      PriceBookEntriesCompanion.insert(
        itemName: 'Beras Premium 5 kg',
        storeName: 'Super Indo',
        price: 72500,
        unitLabel: const Value('5 kg'),
        recordedAt: today.subtract(const Duration(days: 6)).toUtc(),
      ),
      PriceBookEntriesCompanion.insert(
        itemName: 'Beras Premium 5 kg',
        storeName: 'Minimarket Dekat Rumah',
        price: 77000,
        unitLabel: const Value('5 kg'),
        recordedAt: today.subtract(const Duration(days: 14)).toUtc(),
      ),
      PriceBookEntriesCompanion.insert(
        itemName: 'Telur Ayam 1 kg',
        storeName: 'Pasar Pagi',
        price: 27000,
        unitLabel: const Value('1 kg'),
        recordedAt: today.subtract(const Duration(days: 4)).toUtc(),
      ),
    ]);

    b.insertAll(db.timeCapsules, [
      TimeCapsulesCompanion.insert(
        title: 'Target Tabungan Tahun Depan',
        message: 'Semoga dana darurat sudah penuh dan bisa liburan tanpa utang.',
        targetAmount: const Value(15000000),
        unlockAt: today.add(const Duration(days: 180)).toUtc(),
        createdAt: Value(createdUtc),
      ),
      TimeCapsulesCompanion.insert(
        title: 'Refleksi Awal Tahun',
        message: 'Hebat sudah rutin mencatat keuangan setiap hari!',
        targetAmount: const Value(5000000),
        unlockAt: today.subtract(const Duration(days: 10)).toUtc(),
        createdAt: Value(today.subtract(const Duration(days: 120)).toUtc()),
      ),
    ]);

    b.insertAll(db.specialDates, [
      SpecialDatesCompanion.insert(
        title: 'Hari Gajian & Review Bulanan',
        kind: const Value('other'),
        month: today.month,
        day: today.day,
        message: 'Waktunya cek progres celengan dan atur budget bulan depan!',
        createdAt: Value(createdUtc),
      ),
    ]);
  });
}
