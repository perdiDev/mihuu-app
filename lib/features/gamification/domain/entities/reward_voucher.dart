/// Pure Dart reward voucher definition unlocked by saving/streak milestones.
class RewardVoucher {
  const RewardVoucher({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.requirementLabel,
    this.titleEn,
    this.subtitleEn,
    this.requirementLabelEn,
    required this.iconKey,
    required this.accentHex,
    required this.requiredStreak,
    required this.requiredTransactions,
    this.isUnlocked = false,
    this.claimedAt,
  });

  final String id;
  final String title;
  final String subtitle;
  final String requirementLabel;
  final String? titleEn;
  final String? subtitleEn;
  final String? requirementLabelEn;
  final String iconKey;
  final int accentHex;
  final int requiredStreak;
  final int requiredTransactions;
  final bool isUnlocked;
  final DateTime? claimedAt;

  bool get isClaimed => claimedAt != null;

  String localizedTitle({required bool isEn}) => isEn ? (titleEn ?? title) : title;
  String localizedSubtitle({required bool isEn}) =>
      isEn ? (subtitleEn ?? subtitle) : subtitle;
  String localizedRequirementLabel({required bool isEn}) =>
      isEn ? (requirementLabelEn ?? requirementLabel) : requirementLabel;

  RewardVoucher resolve({
    required int currentStreak,
    required int longestStreak,
    required int totalTransactions,
    DateTime? claimedAt,
  }) {
    final bestStreak =
        currentStreak > longestStreak ? currentStreak : longestStreak;
    final unlocked = bestStreak >= requiredStreak &&
        totalTransactions >= requiredTransactions;
    return RewardVoucher(
      id: id,
      title: title,
      subtitle: subtitle,
      requirementLabel: requirementLabel,
      titleEn: titleEn,
      subtitleEn: subtitleEn,
      requirementLabelEn: requirementLabelEn,
      iconKey: iconKey,
      accentHex: accentHex,
      requiredStreak: requiredStreak,
      requiredTransactions: requiredTransactions,
      isUnlocked: unlocked,
      claimedAt: claimedAt,
    );
  }
}

const List<RewardVoucher> defaultRewardVouchers = [
  RewardVoucher(
    id: 'ice_cream',
    title: 'Kupon Es Krim',
    titleEn: 'Ice Cream Voucher',
    subtitle: 'Bebas pilih rasa & topping favorit kapan aja!',
    subtitleEn: 'Pick your favorite flavor & toppings anytime!',
    requirementLabel: 'Catat minimal 3 transaksi',
    requirementLabelEn: 'Log at least 3 transactions',
    iconKey: 'ice_cream',
    accentHex: 0xFFE58BA0,
    requiredStreak: 0,
    requiredTransactions: 3,
  ),
  RewardVoucher(
    id: 'choose_dinner',
    title: 'Kupon Bebas Pilih Tempat Makan',
    titleEn: 'Pick-the-Dinner Voucher',
    subtitle: 'Kamu yang tentuin mau makan di mana, aku tinggal ikut.',
    subtitleEn: 'You choose where to eat, I will happily tag along.',
    requirementLabel: 'Capai streak 3 hari',
    requirementLabelEn: 'Reach a 3-day streak',
    iconKey: 'utensils',
    accentHex: 0xFFD9915B,
    requiredStreak: 3,
    requiredTransactions: 0,
  ),
  RewardVoucher(
    id: 'massage_15',
    title: 'Kupon Pijat 15 Menit',
    titleEn: '15-Minute Massage Voucher',
    subtitle: 'Pijat bahu & punggung santai pas lagi capek.',
    subtitleEn: 'Relaxing shoulder & back massage whenever you are tired.',
    requirementLabel: 'Capai streak 7 hari',
    requirementLabelEn: 'Reach a 7-day streak',
    iconKey: 'sparkles',
    accentHex: 0xFF8C7AE6,
    requiredStreak: 7,
    requiredTransactions: 0,
  ),
  RewardVoucher(
    id: 'favorite_coffee',
    title: 'Kupon Kopi Favorit',
    titleEn: 'Favorite Coffee Voucher',
    subtitle: 'Satu gelas kopi atau matcha pilihanmu tanpa protes.',
    subtitleEn: 'One cup of your favorite coffee or matcha, no questions asked.',
    requirementLabel: 'Catat minimal 15 transaksi',
    requirementLabelEn: 'Log at least 15 transactions',
    iconKey: 'coffee',
    accentHex: 0xFF4F8A6D,
    requiredStreak: 0,
    requiredTransactions: 15,
  ),
  RewardVoucher(
    id: 'movie_night',
    title: 'Kupon Nonton Film Pilihan',
    titleEn: 'Movie Night Voucher',
    subtitle: 'Bebas pilih film & camilan untuk malam santai berdua.',
    subtitleEn: 'Pick the movie & snacks for a cozy night together.',
    requirementLabel: 'Capai streak 14 hari',
    requirementLabelEn: 'Reach a 14-day streak',
    iconKey: 'film',
    accentHex: 0xFF5A88B5,
    requiredStreak: 14,
    requiredTransactions: 0,
  ),
];
