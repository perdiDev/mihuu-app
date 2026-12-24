/// Pure Dart registry of modular Beranda cards and pinnable quick actions.
class DashboardCardMeta {
  const DashboardCardMeta({
    required this.id,
    required this.label,
    required this.description,
    this.isZenEssential = false,
  });

  final String id;
  final String label;
  final String description;
  final bool isZenEssential;
}

class QuickActionMeta {
  const QuickActionMeta({
    required this.id,
    required this.label,
    required this.route,
    required this.keywords,
  });

  final String id;
  final String label;
  final String route;
  final List<String> keywords;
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
      description: 'Ringkasan saldo, pemasukan & pengeluaran',
      isZenEssential: true,
    ),
    DashboardCardMeta(
      id: cardQuickInbox,
      label: 'Antrean Draf Cepat',
      description: 'Shortcut draf kasir yang belum dirapikan',
      isZenEssential: true,
    ),
    DashboardCardMeta(
      id: cardPinnedActions,
      label: 'Pintasan Sematan',
      description: 'Baris 4–6 fitur favorit pilihanmu',
      isZenEssential: false,
    ),
    DashboardCardMeta(
      id: cardStreakBar,
      label: 'Streak & Lencana',
      description: 'Jumlah hari streak konsisten mencatat',
      isZenEssential: false,
    ),
    DashboardCardMeta(
      id: cardLowBalance,
      label: 'Semangat Saldo Tipis',
      description: 'Pengingat lembut saat saldo mendekati batas',
      isZenEssential: false,
    ),
    DashboardCardMeta(
      id: cardPostPurchase,
      label: 'Check-In Setelah Beli',
      description: 'Evaluasi singkat barang baru dibeli',
      isZenEssential: false,
    ),
    DashboardCardMeta(
      id: cardRunway,
      label: 'Cashflow Runway',
      description: 'Estimasi daya tahan saldo bulan ini',
      isZenEssential: false,
    ),
    DashboardCardMeta(
      id: cardDailyQuest,
      label: 'Misi Harian',
      description: 'Quest kecil harian dari kucing Mihuu',
      isZenEssential: false,
    ),
    DashboardCardMeta(
      id: cardTemplates,
      label: 'Template 1 Ketuk',
      description: 'Transaksi cepat favoritmu',
      isZenEssential: true,
    ),
    DashboardCardMeta(
      id: cardCardsStrip,
      label: 'Kartu & Dompet',
      description: 'Daftar saldo per dompet',
      isZenEssential: false,
    ),
    DashboardCardMeta(
      id: cardRecentTx,
      label: 'Transaksi Terbaru',
      description: 'Catatan terbaru bulan ini',
      isZenEssential: true,
    ),
  ];

  static const List<String> defaultCardOrder = [
    cardQuickInbox,
    cardStreakBar,
    cardBalance,
    cardLowBalance,
    cardPostPurchase,
    cardRunway,
    cardDailyQuest,
    cardPinnedActions,
    cardTemplates,
    cardCardsStrip,
    cardRecentTx,
  ];

  static const List<QuickActionMeta> allQuickActions = [
    QuickActionMeta(
      id: 'top_merchant',
      label: 'Top Toko',
      route: '/top-merchant',
      keywords: ['toko', 'merchant', 'jajan', 'favorit'],
    ),
    QuickActionMeta(
      id: 'tips',
      label: 'Tips 1m',
      route: '/tips',
      keywords: ['tips', 'hemat', 'baca', 'edukasi'],
    ),
    QuickActionMeta(
      id: 'weekly_report',
      label: 'Rapor',
      route: '/rapor-mingguan',
      keywords: ['rapor', 'mingguan', 'evaluasi'],
    ),
    QuickActionMeta(
      id: 'promo',
      label: 'Cek Promo',
      route: '/kalkulator-promo',
      keywords: ['promo', 'diskon', 'kalkulator', 'satuan'],
    ),
    QuickActionMeta(
      id: 'cash_counter',
      label: 'Hitung Uang',
      route: '/hitung-uang',
      keywords: ['cash', 'counter', 'uang', 'fisik', 'tunai'],
    ),
    QuickActionMeta(
      id: 'date_jar',
      label: 'Date Jar',
      route: '/date-jar',
      keywords: ['date', 'kencan', 'jar', 'tabungan'],
    ),
    QuickActionMeta(
      id: 'shopping',
      label: 'Belanja',
      route: '/daftar-belanja',
      keywords: ['belanja', 'shopping', 'list', 'checklist'],
    ),
    QuickActionMeta(
      id: 'vault',
      label: 'Brankas',
      route: '/brankas',
      keywords: ['brankas', 'rekening', 'va', 'nomor'],
    ),
    QuickActionMeta(
      id: 'capsule',
      label: 'Kapsul',
      route: '/kapsul-waktu',
      keywords: ['kapsul', 'waktu', 'pesan'],
    ),
    QuickActionMeta(
      id: 'quick_inbox',
      label: 'Draf Cepat',
      route: '/antrean',
      keywords: ['draf', 'inbox', 'antrean', 'kasir', 'cepat'],
    ),
    QuickActionMeta(
      id: 'arisan',
      label: 'Arisan',
      route: '/arisan',
      keywords: ['arisan', 'iuran', 'grup'],
    ),
    QuickActionMeta(
      id: 'savings',
      label: 'Celengan',
      route: '/tabungan',
      keywords: ['celengan', 'tabungan', 'target'],
    ),
    QuickActionMeta(
      id: 'reconcile',
      label: 'Cek Selisih',
      route: '/cek-selisih',
      keywords: ['selisih', 'rekonsiliasi', 'cocok'],
    ),
    QuickActionMeta(
      id: 'price_book',
      label: 'Buku Harga',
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
