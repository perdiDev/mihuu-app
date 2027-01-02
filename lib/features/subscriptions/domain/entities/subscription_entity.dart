enum SubscriptionCycle {
  weekly('weekly', 'Mingguan'),
  monthly('monthly', 'Bulanan'),
  yearly('yearly', 'Tahunan');

  const SubscriptionCycle(this.key, this.label);

  final String key;
  final String label;

  static SubscriptionCycle fromKey(String? key) {
    return SubscriptionCycle.values.firstWhere(
      (c) => c.key == key,
      orElse: () => SubscriptionCycle.monthly,
    );
  }
}

class SubscriptionEntity {
  const SubscriptionEntity({
    required this.id,
    required this.name,
    required this.amount,
    required this.billingCycle,
    required this.isFreeTrial,
    this.trialEndsAt,
    required this.nextBillingDate,
    required this.isActive,
    this.note,
    required this.createdAt,
  });

  final int id;
  final String name;
  final int amount;
  final SubscriptionCycle billingCycle;
  final bool isFreeTrial;
  final DateTime? trialEndsAt;
  final DateTime nextBillingDate;
  final bool isActive;
  final String? note;
  final DateTime createdAt;

  int get annualCost {
    if (!isActive || amount <= 0) return 0;
    return switch (billingCycle) {
      SubscriptionCycle.weekly => amount * 52,
      SubscriptionCycle.monthly => amount * 12,
      SubscriptionCycle.yearly => amount,
    };
  }

  int? trialDaysRemaining(DateTime now) {
    if (!isActive || !isFreeTrial || trialEndsAt == null) return null;
    final today = DateTime(now.year, now.month, now.day);
    final localEnd = trialEndsAt!.toLocal();
    final end = DateTime(localEnd.year, localEnd.month, localEnd.day);
    return end.difference(today).inDays;
  }

  bool isTrialEndingSoon(DateTime now) {
    final days = trialDaysRemaining(now);
    return days != null && days >= 0 && days <= 2;
  }
}

class SubscriptionPreset {
  const SubscriptionPreset({
    required this.name,
    required this.defaultAmount,
    required this.cycle,
  });

  final String name;
  final int defaultAmount;
  final SubscriptionCycle cycle;
}

const kSubscriptionPresets = <SubscriptionPreset>[
  SubscriptionPreset(
    name: 'Spotify',
    defaultAmount: 54990,
    cycle: SubscriptionCycle.monthly,
  ),
  SubscriptionPreset(
    name: 'Canva Pro',
    defaultAmount: 95000,
    cycle: SubscriptionCycle.monthly,
  ),
  SubscriptionPreset(
    name: 'iCloud+',
    defaultAmount: 15000,
    cycle: SubscriptionCycle.monthly,
  ),
  SubscriptionPreset(
    name: 'Netflix',
    defaultAmount: 54000,
    cycle: SubscriptionCycle.monthly,
  ),
  SubscriptionPreset(
    name: 'YouTube Premium',
    defaultAmount: 59000,
    cycle: SubscriptionCycle.monthly,
  ),
];
