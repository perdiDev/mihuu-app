import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/settings_group_card.dart';

enum _FeatureCategory {
  all('Semua', 'All'),
  daily('Keuangan Harian', 'Daily Finance'),
  shopping('Belanja & Utilitas', 'Shopping & Utilities'),
  goals('Target & Refleksi', 'Goals & Reflection'),
  insights('Wawasan & Apresiasi', 'Insights & Rewards');

  const _FeatureCategory(this.labelId, this.labelEn);
  final String labelId;
  final String labelEn;

  String label(bool isEn) => isEn ? labelEn : labelId;
}

class _FeatureEntry {
  const _FeatureEntry({
    required this.title,
    required this.titleEn,
    required this.subtitle,
    required this.subtitleEn,
    required this.route,
    required this.icon,
    required this.category,
    required this.keywords,
  });

  final String title;
  final String titleEn;
  final String subtitle;
  final String subtitleEn;
  final String route;
  final IconData icon;
  final _FeatureCategory category;
  final List<String> keywords;

  String displayTitle(bool isEn) => isEn ? titleEn : title;
  String displaySubtitle(bool isEn) => isEn ? subtitleEn : subtitle;
}

const List<_FeatureEntry> _allFeatures = [
  // Keuangan Harian
  _FeatureEntry(
    title: 'Kartu & Dompet',
    titleEn: 'Cards & Wallets',
    subtitle: 'Atur Cash, Tabungan, Bank, dan E-Wallet',
    subtitleEn: 'Manage Cash, Savings, Bank, and E-Wallets',
    route: '/kartu',
    icon: LucideIcons.creditCard,
    category: _FeatureCategory.daily,
    keywords: ['kartu', 'dompet', 'wallet', 'bank', 'ewallet', 'tunai', 'cards'],
  ),
  _FeatureEntry(
    title: 'Utang & Piutang',
    titleEn: 'Debts & Receivables',
    subtitle: 'Cicilan bertahap & simulator Snowball vs Avalanche',
    subtitleEn: 'Installments & Snowball vs Avalanche simulator',
    route: '/utang-piutang',
    icon: LucideIcons.handCoins,
    category: _FeatureCategory.daily,
    keywords: [
      'utang',
      'piutang',
      'cicilan',
      'debt',
      'loan',
      'snowball',
      'avalanche',
      'bunga',
    ],
  ),
  _FeatureEntry(
    title: 'Transaksi Berulang',
    titleEn: 'Recurring Transactions',
    subtitle: 'Gaji, kos, kuota, dan langganan rutin',
    subtitleEn: 'Salary, rent, data plans, and routine bills',
    route: '/berulang',
    icon: LucideIcons.repeat,
    category: _FeatureCategory.daily,
    keywords: ['berulang', 'rutin', 'gaji', 'kos', 'otomatis', 'recurring'],
  ),
  _FeatureEntry(
    title: 'Template Favorit (1 Ketuk)',
    titleEn: 'Favorite Templates (1 Tap)',
    subtitle: 'Pintasan Parkir 2rb, Kopi 20rb, Bensin 30rb',
    subtitleEn: 'Quick shortcuts for Parking, Coffee, or Fuel',
    route: '/template',
    icon: LucideIcons.zap,
    category: _FeatureCategory.daily,
    keywords: ['template', 'cepat', 'favorit', 'pintasan', 'shortcut'],
  ),
  _FeatureEntry(
    title: 'Antrean Draf Cepat',
    titleEn: 'Quick Draft Queue',
    subtitle: 'Catat kilat di kasir & rapikan sekaligus nanti',
    subtitleEn: 'Log fast at checkout & tidy up later',
    route: '/antrean',
    icon: LucideIcons.inbox,
    category: _FeatureCategory.daily,
    keywords: ['antrean', 'draf', 'inbox', 'kasir', 'quick', 'draft'],
  ),
  _FeatureEntry(
    title: 'Rekonsiliasi Saldo Cepat',
    titleEn: 'Quick Balance Reconciliation',
    subtitle: 'Cek selisih dompet asli & catat penyesuaian 1 ketuk',
    subtitleEn: 'Check real wallet difference & adjust in 1 tap',
    route: '/cek-selisih',
    icon: LucideIcons.scale,
    category: _FeatureCategory.daily,
    keywords: ['selisih', 'rekonsiliasi', 'saldo', 'cocok', 'reconcile'],
  ),
  _FeatureEntry(
    title: 'Penghitung Uang Fisik',
    titleEn: 'Physical Cash Counter',
    subtitle: 'Hitung per pecahan & sinkronkan ke dompet Tunai',
    subtitleEn: 'Count by denomination & sync to Cash wallet',
    route: '/hitung-uang',
    icon: LucideIcons.banknote,
    category: _FeatureCategory.daily,
    keywords: ['hitung', 'uang', 'tunai', 'fisik', 'pecahan', 'cash', 'counter'],
  ),

  // Belanja & Utilitas
  _FeatureEntry(
    title: 'Daftar Belanja Otomatis',
    titleEn: 'Auto Shopping List',
    subtitle: 'Checklist belanja yang langsung jadi 1 transaksi',
    subtitleEn: 'Shopping checklist that turns into 1 transaction',
    route: '/daftar-belanja',
    icon: LucideIcons.shoppingCart,
    category: _FeatureCategory.shopping,
    keywords: ['belanja', 'shopping', 'daftar', 'checklist', 'list'],
  ),
  _FeatureEntry(
    title: 'Kalkulator Cek Promo',
    titleEn: 'Promo Check Calculator',
    subtitle: 'Bandingkan diskon bertumpuk & harga per gram/ml',
    subtitleEn: 'Compare stacked discounts & unit price per g/ml',
    route: '/kalkulator-promo',
    icon: LucideIcons.calculator,
    category: _FeatureCategory.shopping,
    keywords: ['promo', 'diskon', 'kalkulator', 'harga satuan', 'discount'],
  ),
  _FeatureEntry(
    title: 'Buku Catatan Harga',
    titleEn: 'Price Notebook',
    subtitle: 'Riwayat harga barang rutin & toko termurah',
    subtitleEn: 'Price history of routine items & cheapest store',
    route: '/buku-harga',
    icon: LucideIcons.tag,
    category: _FeatureCategory.shopping,
    keywords: ['harga', 'buku', 'termurah', 'riwayat', 'price'],
  ),
  _FeatureEntry(
    title: 'Brankas Rekening & VA',
    titleEn: 'Account & VA Vault',
    subtitle: 'Simpan nomor penting offline dengan salin 1 ketuk',
    subtitleEn: 'Store key numbers offline with 1-tap copy',
    route: '/brankas',
    icon: LucideIcons.vault,
    category: _FeatureCategory.shopping,
    keywords: ['brankas', 'rekening', 'va', 'nomor', 'bank', 'vault'],
  ),
  _FeatureEntry(
    title: 'Garansi & Masa Pakai',
    titleEn: 'Warranty & Lifespan',
    subtitle: 'Simpan struk garansi & pengingat restock otomatis',
    subtitleEn: 'Save warranty receipts & auto restock reminders',
    route: '/garansi',
    icon: LucideIcons.shieldCheck,
    category: _FeatureCategory.shopping,
    keywords: ['garansi', 'masa pakai', 'restock', 'struk', 'warranty'],
  ),
  _FeatureEntry(
    title: 'Pelacak Arisan & Iuran',
    titleEn: 'Arisan & Dues Tracker',
    subtitle: 'Pantau progres setoran bulanan & status giliran',
    subtitleEn: 'Track monthly contributions & turn status',
    route: '/arisan',
    icon: LucideIcons.users,
    category: _FeatureCategory.shopping,
    keywords: ['arisan', 'iuran', 'grup', 'setoran', 'dues'],
  ),
  _FeatureEntry(
    title: 'Radar Free Trial & Langganan',
    titleEn: 'Free Trial & Subscription Radar',
    subtitle: 'Total biaya tahunan & pengingat H-2 free trial',
    subtitleEn: 'Annual cost total & D-2 free trial reminders',
    route: '/langganan',
    icon: LucideIcons.radar,
    category: _FeatureCategory.shopping,
    keywords: ['langganan', 'trial', 'radar', 'subscription'],
  ),

  // Target & Refleksi
  _FeatureEntry(
    title: 'Celengan Target',
    titleEn: 'Savings Goals',
    subtitle: 'Wishlist tabungan dengan progres persentase',
    subtitleEn: 'Savings wishlist with progress percentage',
    route: '/tabungan',
    icon: LucideIcons.coins,
    category: _FeatureCategory.goals,
    keywords: ['celengan', 'tabungan', 'target', 'wishlist', 'savings', 'goals'],
  ),
  _FeatureEntry(
    title: 'Mode Tabungan Kencan (Date Jar)',
    titleEn: 'Date Jar Savings Mode',
    subtitle: 'Celengan kegiatan bersama & hitung mundur spesial',
    subtitleEn: 'Shared activity jar & special countdown',
    route: '/date-jar',
    icon: LucideIcons.heart,
    category: _FeatureCategory.goals,
    keywords: ['date', 'jar', 'kencan', 'tabungan', 'bersama'],
  ),
  _FeatureEntry(
    title: 'Tahan Beli Dulu',
    titleEn: 'Cooling-Off Timer',
    subtitle: 'Timer 24/72 jam untuk rem belanja impulsif',
    subtitleEn: '24/72-hour timer to curb impulse buying',
    route: '/tahan-beli',
    icon: LucideIcons.hourglass,
    category: _FeatureCategory.goals,
    keywords: ['tahan', 'beli', 'impulsif', 'timer', 'cooling off'],
  ),
  _FeatureEntry(
    title: 'Coin Flip & Roda Jajan',
    titleEn: 'Coin Flip & Snack Wheel',
    subtitle: 'Bantu putuskan beli atau tahan sesuai Safe-to-Spend',
    subtitleEn: 'Decide to buy or hold based on Safe-to-Spend',
    route: '/coin-flip',
    icon: LucideIcons.coins,
    category: _FeatureCategory.goals,
    keywords: ['coin', 'flip', 'roda', 'jajan', 'keputusan', 'wheel'],
  ),
  _FeatureEntry(
    title: 'Pembelian Paling Worth It',
    titleEn: 'Most Worth-It Purchases',
    subtitle: 'Beri bintang pada 1–3 transaksi terbaik bulan ini',
    subtitleEn: 'Star your top 1–3 best purchases this month',
    route: '/worth-it',
    icon: LucideIcons.star,
    category: _FeatureCategory.goals,
    keywords: ['worth it', 'bintang', 'terbaik', 'evaluasi'],
  ),
  _FeatureEntry(
    title: 'Kapsul Waktu Keuangan',
    titleEn: 'Financial Time Capsule',
    subtitle: 'Pesan & target terkunci 3, 6, atau 12 bulan',
    subtitleEn: 'Locked notes & goals for 3, 6, or 12 months',
    route: '/kapsul-waktu',
    icon: LucideIcons.lock,
    category: _FeatureCategory.goals,
    keywords: ['kapsul', 'waktu', 'pesan', 'time capsule'],
  ),
  _FeatureEntry(
    title: 'Banner Tanggal Spesial',
    titleEn: 'Special Date Banner',
    subtitle: 'Ulang tahun, anniversary, wisuda & pesan khusus',
    subtitleEn: 'Birthdays, anniversaries, graduations & notes',
    route: '/tanggal-spesial',
    icon: LucideIcons.partyPopper,
    category: _FeatureCategory.goals,
    keywords: ['tanggal', 'spesial', 'ulang tahun', 'anniversary', 'special'],
  ),

  // Wawasan & Apresiasi
  _FeatureEntry(
    title: 'Top Merchant (Leaderboard)',
    titleEn: 'Top Merchants (Leaderboard)',
    subtitle: 'Tempat paling sering jajan bulan & tahun ini',
    subtitleEn: 'Your most frequent spending spots this month & year',
    route: '/top-merchant',
    icon: LucideIcons.store,
    category: _FeatureCategory.insights,
    keywords: ['merchant', 'toko', 'top', 'jajan', 'leaderboard'],
  ),
  _FeatureEntry(
    title: 'Ringkasan Tag',
    titleEn: 'Tag Summary',
    subtitle: 'Kelompokkan pengeluaran dengan label khusus',
    subtitleEn: 'Group expenses with custom labels',
    route: '/tag',
    icon: LucideIcons.hash,
    category: _FeatureCategory.insights,
    keywords: ['tag', 'label', 'hashtag', 'ringkasan', 'summary'],
  ),
  _FeatureEntry(
    title: 'Rapor Mingguan',
    titleEn: 'Weekly Report',
    subtitle: 'Evaluasi minggu ini & stempel kucing Mihuu',
    subtitleEn: 'Weekly review & Mihuu cat stamp',
    route: '/rapor-mingguan',
    icon: LucideIcons.award,
    category: _FeatureCategory.insights,
    keywords: ['rapor', 'mingguan', 'evaluasi', 'stempel', 'weekly', 'report'],
  ),
  _FeatureEntry(
    title: 'Mihuu Wrapped & Kartu Rekap',
    titleEn: 'Mihuu Wrapped & Recap Card',
    subtitle: 'Rekap pastel yang bisa disimpan PNG / dibagikan',
    subtitleEn: 'Pastel recap you can save as PNG or share',
    route: '/wrapped',
    icon: LucideIcons.sparkles,
    category: _FeatureCategory.insights,
    keywords: ['wrapped', 'rekap', 'pastel', 'png', 'share'],
  ),
  _FeatureEntry(
    title: 'Streak & Lencana Hemat',
    titleEn: 'Streaks & Saving Badges',
    subtitle: 'Lihat konsistensi & koleksi badge imutmu',
    subtitleEn: 'Track consistency & your cute badge collection',
    route: '/lencana',
    icon: LucideIcons.trophy,
    category: _FeatureCategory.insights,
    keywords: ['streak', 'lencana', 'badge', 'hemat', 'badges'],
  ),
  _FeatureEntry(
    title: 'Kupon Hadiah',
    titleEn: 'Reward Coupons',
    subtitle: 'Klaim kupon spesial dari streak & target hemat',
    subtitleEn: 'Claim special coupons from streaks & saving goals',
    route: '/kupon',
    icon: LucideIcons.gift,
    category: _FeatureCategory.insights,
    keywords: ['kupon', 'hadiah', 'reward', 'voucher', 'coupons'],
  ),
  _FeatureEntry(
    title: 'Tips Keuangan 1 Menit',
    titleEn: '1-Minute Money Tips',
    subtitle: 'Bacaan ringan & praktis biar makin bijak atur uang',
    subtitleEn: 'Quick, practical reads to manage money wiser',
    route: '/tips',
    icon: LucideIcons.lightbulb,
    category: _FeatureCategory.insights,
    keywords: ['tips', 'hemat', 'edukasi', 'baca', 'money'],
  ),
];

class FeatureHubScreen extends ConsumerStatefulWidget {
  const FeatureHubScreen({super.key});

  @override
  ConsumerState<FeatureHubScreen> createState() => _FeatureHubScreenState();
}

class _FeatureHubScreenState extends ConsumerState<FeatureHubScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  _FeatureCategory _selectedCategory = _FeatureCategory.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final isEn = language == AppLanguage.en;
    final s = AppStrings.of(language);
    final q = _query.trim().toLowerCase();

    final filtered = _allFeatures.where((item) {
      if (_selectedCategory != _FeatureCategory.all &&
          item.category != _selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return item.title.toLowerCase().contains(q) ||
          item.titleEn.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q) ||
          item.subtitleEn.toLowerCase().contains(q) ||
          item.keywords.any((k) => k.contains(q));
    }).toList(growable: false);

    final sections = _selectedCategory == _FeatureCategory.all
        ? _FeatureCategory.values.where((c) => c != _FeatureCategory.all)
        : [_selectedCategory];

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: s.featureHubTitle,
            subtitle: s.featureHubSubtitle,
            showBack: true,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: ds.cardBackground,
                borderRadius: BorderRadius.circular(ds.buttonRadius),
                border: Border.all(
                  color: ds.cardBorder.withValues(alpha: 0.75),
                  width: ds.borderWidth,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.search,
                    size: 17,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v),
                      style: theme.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: s.featureHubSearchHint,
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.7),
                        ),
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    MihuuPressable(
                      onTap: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                      child: Icon(
                        LucideIcons.x,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _FeatureCategory.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _FeatureCategory.values[index];
                return Center(
                  child: MihuuChip(
                    label: cat.label(isEn),
                    selected: _selectedCategory == cat,
                    onTap: () => setState(() => _selectedCategory = cat),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.searchX,
                            size: 36,
                            color: theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            s.featureHubNotFound(_query),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    children: [
                      for (final section in sections) ...[
                        if (filtered.any((e) => e.category == section)) ...[
                          SettingsSectionLabel(section.label(isEn)),
                          SettingsGroupCard(
                            children: [
                              for (final item in filtered
                                  .where((e) => e.category == section))
                                SettingsRowTile(
                                  icon: item.icon,
                                  title: item.displayTitle(isEn),
                                  subtitle: item.displaySubtitle(isEn),
                                  onTap: () => context.push(item.route),
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),
                        ],
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
