/// Pure Dart registry of modular Beranda cards and pinnable quick actions.
class DashboardCardMeta {
  const DashboardCardMeta({
    required this.id,
    required this.label,
    required this.description,
    this.labelEn,
    this.descriptionEn,
    this.isZenEssential = false,
  });

  final String id;
  final String label;
  final String description;
  final String? labelEn;
  final String? descriptionEn;
  final bool isZenEssential;

  String localizedLabel({required bool isEn}) => isEn ? (labelEn ?? label) : label;
  String localizedDescription({required bool isEn}) =>
      isEn ? (descriptionEn ?? description) : description;
}

class QuickActionMeta {
  const QuickActionMeta({
    required this.id,
    required this.label,
    this.labelEn,
    required this.route,
    required this.keywords,
  });

  final String id;
  final String label;
  final String? labelEn;
  final String route;
  final List<String> keywords;

  String localizedLabel({required bool isEn}) => isEn ? (labelEn ?? label) : label;
}

abstract final class DashboardModules {
  static const cardQuickInbox = 'quick_inbox';
  static const cardStreakBar = 'streak_bar';
  static const cardBalance = 'balance';
  static const cardLowBalance = 'low_balance';
  static const cardPostPurchase = 'post_purchase';
  static const cardRunway = 'runway';
  static const cardDailyQuest = 'daily_quest';
  static const cardPinnedActions = 'pinned_actions';
  static const cardTemplates = 'templates';
  static const cardCardsStrip = 'cards_strip';
  static const cardRecentTx = 'recent_transactions';

  static const List<DashboardCardMeta> allCards = [
    DashboardCardMeta(
      id: cardBalance,
      label: 'Kartu Saldo',
      labelEn: 'Balance Card',
      description: 'Ringkasan saldo, pemasukan & pengeluaran',
      descriptionEn: 'Balance, income & expense summary',
      isZenEssential: true,
    ),
    DashboardCardMeta(
      id: cardQuickInbox,
      label: 'Antrean Draf Cepat',
      labelEn: 'Quick Draft Queue',
      description: 'Shortcut draf kasir yang belum dirapikan',
      descriptionEn: 'Shortcut for unorganized quick drafts',
      isZenEssential: true,
    ),
    DashboardCardMeta(
      id: cardPinnedActions,
      label: 'Pintasan Sematan',
      labelEn: 'Pinned Shortcuts',
      description: 'Kumpulan fitur favorit pilihanmu di Beranda',
      descriptionEn: 'Favorite features on Home',
      isZenEssential: false,
    ),
    DashboardCardMeta(
      id: cardStreakBar,
      label: 'Streak & Lencana',
      labelEn: 'Streak & Badges',
      description: 'Jumlah hari streak konsisten mencatat',
      descriptionEn: 'Consecutive days logging transactions',
      isZenEssential: false,
    ),
    DashboardCardMeta(
      id: cardLowBalance,
      label: 'Semangat Saldo Tipis',
      labelEn: 'Low Balance Reminder',
      description: 'Pengingat lembut saat saldo mendekati batas',
      descriptionEn: 'Gentle nudge when balance gets low',
      isZenEssential: false,
    ),
    DashboardCardMeta(
      id: cardPostPurchase,
      label: 'Check-In Setelah Beli',
      labelEn: 'Post-Purchase Check-In',
      description: 'Evaluasi singkat barang baru dibeli',
      descriptionEn: 'Quick review of recent purchases',
      isZenEssential: false,
    ),
    DashboardCardMeta(
      id: cardRunway,
      label: 'Cashflow Runway',
      labelEn: 'Cashflow Runway',
      description: 'Estimasi daya tahan saldo bulan ini',
      descriptionEn: 'Estimated days your balance will last',
      isZenEssential: false,
    ),
    DashboardCardMeta(
      id: cardDailyQuest,
      label: 'Misi Harian',
      labelEn: 'Daily Quest',
      description: 'Quest kecil harian dari kucing Mihuu',
      descriptionEn: 'Small daily quest from Mihuu the cat',
      isZenEssential: false,
    ),
    DashboardCardMeta(
      id: cardTemplates,
      label: 'Template 1 Ketuk',
      labelEn: '1-Tap Templates',
      description: 'Transaksi cepat favoritmu',
      descriptionEn: 'Your favorite quick transactions',
      isZenEssential: true,
    ),
    DashboardCardMeta(
      id: cardCardsStrip,
      label: 'Kartu & Dompet',
      labelEn: 'Cards & Wallets',
      description: 'Daftar saldo per dompet',
      descriptionEn: 'Balance list per wallet',
      isZenEssential: false,
    ),
    DashboardCardMeta(
      id: cardRecentTx,
      label: 'Transaksi Terbaru',
      labelEn: 'Recent Transactions',
      description: 'Catatan terbaru bulan ini',
      descriptionEn: 'Latest records this month',
      isZenEssential: true,
    ),
  ];

  static const List<String> defaultCardOrder = [
    cardBalance,
    cardPinnedActions,
    cardQuickInbox,
    cardTemplates,
    cardRecentTx,
    cardPostPurchase,
    cardStreakBar,
    cardDailyQuest,
    cardCardsStrip,
    cardLowBalance,
    cardRunway,
  ];

  static const List<QuickActionMeta> allQuickActions = [
    QuickActionMeta(
      id: 'top_merchant',
      label: 'Top Toko',
      labelEn: 'Top Merchants',
      route: '/top-merchant',
      keywords: ['toko', 'merchant', 'jajan', 'favorit'],
    ),
    QuickActionMeta(
      id: 'tips',
      label: 'Tips 1m',
      labelEn: '1m Tips',
      route: '/tips',
      keywords: ['tips', 'hemat', 'baca', 'edukasi'],
    ),
    QuickActionMeta(
      id: 'weekly_report',
      label: 'Rapor',
      labelEn: 'Weekly Report',
      route: '/rapor-mingguan',
      keywords: ['rapor', 'mingguan', 'evaluasi'],
    ),
    QuickActionMeta(
      id: 'promo',
      label: 'Cek Promo',
      labelEn: 'Promo Calc',
      route: '/kalkulator-promo',
      keywords: ['promo', 'diskon', 'kalkulator', 'satuan'],
    ),
    QuickActionMeta(
      id: 'cash_counter',
      label: 'Hitung Uang',
      labelEn: 'Cash Counter',
      route: '/hitung-uang',
      keywords: ['cash', 'counter', 'uang', 'fisik', 'tunai'],
    ),
    QuickActionMeta(
      id: 'date_jar',
      label: 'Date Jar',
      labelEn: 'Date Jar',
      route: '/date-jar',
      keywords: ['date', 'kencan', 'jar', 'tabungan'],
    ),
    QuickActionMeta(
      id: 'shopping',
      label: 'Belanja',
      labelEn: 'Shopping',
      route: '/daftar-belanja',
      keywords: ['belanja', 'shopping', 'list', 'checklist'],
    ),
    QuickActionMeta(
      id: 'vault',
      label: 'Brankas',
      labelEn: 'Vault',
      route: '/brankas',
      keywords: ['brankas', 'rekening', 'va', 'nomor'],
    ),
    QuickActionMeta(
      id: 'capsule',
      label: 'Kapsul',
      labelEn: 'Time Capsule',
      route: '/kapsul-waktu',
      keywords: ['kapsul', 'waktu', 'pesan'],
    ),
    QuickActionMeta(
      id: 'quick_inbox',
      label: 'Draf Cepat',
      labelEn: 'Quick Drafts',
      route: '/antrean',
      keywords: ['draf', 'inbox', 'antrean', 'kasir', 'cepat'],
    ),
    QuickActionMeta(
      id: 'arisan',
      label: 'Arisan',
      labelEn: 'Arisan',
      route: '/arisan',
      keywords: ['arisan', 'iuran', 'grup'],
    ),
    QuickActionMeta(
      id: 'savings',
      label: 'Celengan',
      labelEn: 'Savings',
      route: '/tabungan',
      keywords: ['celengan', 'tabungan', 'target'],
    ),
    QuickActionMeta(
      id: 'reconcile',
      label: 'Cek Selisih',
      labelEn: 'Reconcile',
      route: '/cek-selisih',
      keywords: ['selisih', 'rekonsiliasi', 'cocok'],
    ),
    QuickActionMeta(
      id: 'price_book',
      label: 'Buku Harga',
      labelEn: 'Price Book',
      route: '/buku-harga',
      keywords: ['harga', 'buku', 'termurah'],
    ),
  ];

  static const List<String> defaultPinnedActions = [
    'promo',
    'cash_counter',
    'shopping',
    'vault',
  ];

  static DashboardCardMeta? findCard(String id) {
    for (final c in allCards) {
      if (c.id == id) return c;
    }
    return null;
  }

  static QuickActionMeta? findAction(String id) {
    for (final a in allQuickActions) {
      if (a.id == id) return a;
    }
    return null;
  }

  /// Ensures stored order contains every known card once.
  static List<String> normalizeCardOrder(List<String> stored) {
    final validIds = allCards.map((c) => c.id).toSet();
    final result = <String>[];
    for (final id in stored) {
      if (validIds.contains(id) && !result.contains(id)) {
        result.add(id);
      }
    }
    for (final id in defaultCardOrder) {
      if (!result.contains(id)) {
        result.add(id);
      }
    }
    return result;
  }
}
