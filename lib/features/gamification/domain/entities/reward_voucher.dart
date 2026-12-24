/// Pure Dart reward voucher definition unlocked by saving/streak milestones.
class RewardVoucher {
  const RewardVoucher({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.requirementLabel,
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
  final String iconKey;
  final int accentHex;
  final int requiredStreak;
  final int requiredTransactions;
  final bool isUnlocked;
  final DateTime? claimedAt;

  bool get isClaimed => claimedAt != null;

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
    subtitle: 'Bebas pilih rasa & topping favorit kapan aja!',
    requirementLabel: 'Catat minimal 3 transaksi',
    iconKey: 'ice_cream',
    accentHex: 0xFFE58BA0,
    requiredStreak: 0,
    requiredTransactions: 3,
  ),
  RewardVoucher(
    id: 'choose_dinner',
    title: 'Kupon Bebas Pilih Tempat Makan',
    subtitle: 'Kamu yang tentuin mau makan di mana, aku tinggal ikut.',
    requirementLabel: 'Capai streak 3 hari',
    iconKey: 'utensils',
    accentHex: 0xFFD9915B,
    requiredStreak: 3,
    requiredTransactions: 0,
  ),
  RewardVoucher(
    id: 'massage_15',
    title: 'Kupon Pijat 15 Menit',
    subtitle: 'Pijat bahu & punggung santai pas lagi capek.',
    requirementLabel: 'Capai streak 7 hari',
    iconKey: 'sparkles',
    accentHex: 0xFF8C7AE6,
    requiredStreak: 7,
    requiredTransactions: 0,
  ),
  RewardVoucher(
    id: 'favorite_coffee',
    title: 'Kupon Kopi Favorit',
    subtitle: 'Satu gelas kopi atau matcha pilihanmu tanpa protes.',
    requirementLabel: 'Catat minimal 15 transaksi',
    iconKey: 'coffee',
    accentHex: 0xFF4F8A6D,
    requiredStreak: 0,
    requiredTransactions: 15,
  ),
  RewardVoucher(
    id: 'movie_night',
    title: 'Kupon Nonton Film Pilihan',
    subtitle: 'Bebas pilih film & camilan untuk malam santai berdua.',
    requirementLabel: 'Capai streak 14 hari',
    iconKey: 'film',
    accentHex: 0xFF5A88B5,
    requiredStreak: 14,
    requiredTransactions: 0,
  ),
];
