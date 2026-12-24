import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../widgets/settings_group_card.dart';

enum _FeatureCategory {
  all('Semua'),
  daily('Keuangan Harian'),
  shopping('Belanja & Utilitas'),
  goals('Target & Refleksi'),
  insights('Wawasan & Apresiasi');

  const _FeatureCategory(this.label);
  final String label;
}

class _FeatureEntry {
  const _FeatureEntry({
    required this.title,
    required this.subtitle,
    required this.route,
    required this.icon,
    required this.category,
    required this.keywords,
  });

  final String title;
  final String subtitle;
  final String route;
  final IconData icon;
  final _FeatureCategory category;
  final List<String> keywords;
}

const List<_FeatureEntry> _allFeatures = [
  // Keuangan Harian
  _FeatureEntry(
    title: 'Kartu & Dompet',
    subtitle: 'Atur Cash, Tabungan, Bank, dan E-Wallet',
    route: '/kartu',
    icon: LucideIcons.creditCard,
    category: _FeatureCategory.daily,
    keywords: ['kartu', 'dompet', 'wallet', 'bank', 'ewallet', 'tunai'],
  ),
  _FeatureEntry(
    title: 'Transaksi Berulang',
    subtitle: 'Gaji, kos, kuota, dan langganan rutin',
    route: '/berulang',
    icon: LucideIcons.repeat,
    category: _FeatureCategory.daily,
    keywords: ['berulang', 'rutin', 'gaji', 'kos', 'otomatis'],
  ),
  _FeatureEntry(
    title: 'Template Favorit (1 Ketuk)',
    subtitle: 'Pintasan Parkir 2rb, Kopi 20rb, Bensin 30rb',
    route: '/template',
    icon: LucideIcons.zap,
    category: _FeatureCategory.daily,
    keywords: ['template', 'cepat', 'favorit', 'pintasan'],
  ),
  _FeatureEntry(
    title: 'Antrean Draf Cepat',
    subtitle: 'Catat kilat di kasir & rapikan sekaligus nanti',
    route: '/antrean',
    icon: LucideIcons.inbox,
    category: _FeatureCategory.daily,
    keywords: ['antrean', 'draf', 'inbox', 'kasir', 'quick'],
  ),
  _FeatureEntry(
    title: 'Rekonsiliasi Saldo Cepat',
    subtitle: 'Cek selisih dompet asli & catat penyesuaian 1 ketuk',
    route: '/cek-selisih',
    icon: LucideIcons.scale,
    category: _FeatureCategory.daily,
    keywords: ['selisih', 'rekonsiliasi', 'saldo', 'cocok'],
  ),
  _FeatureEntry(
    title: 'Penghitung Uang Fisik',
    subtitle: 'Hitung per pecahan & sinkronkan ke dompet Tunai',
    route: '/hitung-uang',
    icon: LucideIcons.banknote,
    category: _FeatureCategory.daily,
    keywords: ['hitung', 'uang', 'tunai', 'fisik', 'pecahan', 'cash'],
  ),

  // Belanja & Utilitas
  _FeatureEntry(
    title: 'Daftar Belanja Otomatis',
    subtitle: 'Checklist belanja yang langsung jadi 1 transaksi',
    route: '/daftar-belanja',
    icon: LucideIcons.shoppingCart,
    category: _FeatureCategory.shopping,
    keywords: ['belanja', 'shopping', 'daftar', 'checklist'],
  ),
  _FeatureEntry(
    title: 'Kalkulator Cek Promo',
    subtitle: 'Bandingkan diskon bertumpuk & harga per gram/ml',
    route: '/kalkulator-promo',
    icon: LucideIcons.calculator,
    category: _FeatureCategory.shopping,
    keywords: ['promo', 'diskon', 'kalkulator', 'harga satuan'],
  ),
  _FeatureEntry(
    title: 'Buku Catatan Harga',
    subtitle: 'Riwayat harga barang rutin & toko termurah',
    route: '/buku-harga',
    icon: LucideIcons.tag,
    category: _FeatureCategory.shopping,
    keywords: ['harga', 'buku', 'termurah', 'riwayat'],
  ),
  _FeatureEntry(
    title: 'Brankas Rekening & VA',
    subtitle: 'Simpan nomor penting offline dengan salin 1 ketuk',
    route: '/brankas',
    icon: LucideIcons.vault,
    category: _FeatureCategory.shopping,
    keywords: ['brankas', 'rekening', 'va', 'nomor', 'bank'],
  ),
  _FeatureEntry(
    title: 'Garansi & Masa Pakai',
    subtitle: 'Simpan struk garansi & pengingat restock otomatis',
    route: '/garansi',
    icon: LucideIcons.shieldCheck,
    category: _FeatureCategory.shopping,
    keywords: ['garansi', 'masa pakai', 'restock', 'struk'],
  ),
  _FeatureEntry(
    title: 'Pelacak Arisan & Iuran',
    subtitle: 'Pantau progres setoran bulanan & status giliran',
    route: '/arisan',
    icon: LucideIcons.users,
    category: _FeatureCategory.shopping,
    keywords: ['arisan', 'iuran', 'grup', 'setoran'],
  ),
  _FeatureEntry(
    title: 'Radar Free Trial & Langganan',
    subtitle: 'Total biaya tahunan & pengingat H-2 free trial',
    route: '/langganan',
    icon: LucideIcons.radar,
    category: _FeatureCategory.shopping,
    keywords: ['langganan', 'trial', 'radar', 'subscription'],
  ),

  // Target & Refleksi
  _FeatureEntry(
    title: 'Celengan Target',
    subtitle: 'Wishlist tabungan dengan progres persentase',
    route: '/tabungan',
    icon: LucideIcons.coins,
    category: _FeatureCategory.goals,
    keywords: ['celengan', 'tabungan', 'target', 'wishlist'],
  ),
  _FeatureEntry(
    title: 'Mode Tabungan Kencan (Date Jar)',
    subtitle: 'Celengan kegiatan bersama & hitung mundur spesial',
    route: '/date-jar',
    icon: LucideIcons.heart,
    category: _FeatureCategory.goals,
    keywords: ['date', 'jar', 'kencan', 'tabungan', 'bersama'],
  ),
  _FeatureEntry(
    title: 'Tahan Beli Dulu',
    subtitle: 'Timer 24/72 jam untuk rem belanja impulsif',
    route: '/tahan-beli',
    icon: LucideIcons.hourglass,
    category: _FeatureCategory.goals,
    keywords: ['tahan', 'beli', 'impulsif', 'timer', 'cooling off'],
  ),
  _FeatureEntry(
    title: 'Coin Flip & Roda Jajan',
    subtitle: 'Bantu putuskan beli atau tahan sesuai Safe-to-Spend',
    route: '/coin-flip',
    icon: LucideIcons.coins,
    category: _FeatureCategory.goals,
    keywords: ['coin', 'flip', 'roda', 'jajan', 'keputusan'],
  ),
  _FeatureEntry(
    title: 'Pembelian Paling Worth It',
    subtitle: 'Beri bintang pada 1–3 transaksi terbaik bulan ini',
    route: '/worth-it',
    icon: LucideIcons.star,
    category: _FeatureCategory.goals,
    keywords: ['worth it', 'bintang', 'terbaik', 'evaluasi'],
  ),
  _FeatureEntry(
    title: 'Kapsul Waktu Keuangan',
    subtitle: 'Pesan & target terkunci 3, 6, atau 12 bulan',
    route: '/kapsul-waktu',
    icon: LucideIcons.lock,
    category: _FeatureCategory.goals,
    keywords: ['kapsul', 'waktu', 'pesan', 'time capsule'],
  ),
  _FeatureEntry(
    title: 'Banner Tanggal Spesial',
    subtitle: 'Ulang tahun, anniversary, wisuda & pesan khusus',
    route: '/tanggal-spesial',
    icon: LucideIcons.partyPopper,
    category: _FeatureCategory.goals,
    keywords: ['tanggal', 'spesial', 'ulang tahun', 'anniversary'],
  ),

  // Wawasan & Apresiasi
  _FeatureEntry(
    title: 'Top Merchant (Leaderboard)',
    subtitle: 'Tempat paling sering jajan bulan & tahun ini',
    route: '/top-merchant',
    icon: LucideIcons.store,
    category: _FeatureCategory.insights,
    keywords: ['merchant', 'toko', 'top', 'jajan', 'leaderboard'],
  ),
  _FeatureEntry(
    title: 'Ringkasan Tag',
    subtitle: 'Kelompokkan pengeluaran dengan label khusus',
    route: '/tag',
    icon: LucideIcons.hash,
    category: _FeatureCategory.insights,
    keywords: ['tag', 'label', 'hashtag', 'ringkasan'],
  ),
  _FeatureEntry(
    title: 'Rapor Mingguan',
    subtitle: 'Evaluasi minggu ini & stempel kucing Mihuu',
    route: '/rapor-mingguan',
    icon: LucideIcons.award,
    category: _FeatureCategory.insights,
    keywords: ['rapor', 'mingguan', 'evaluasi', 'stempel'],
  ),
  _FeatureEntry(
    title: 'Mihuu Wrapped & Kartu Rekap',
    subtitle: 'Rekap pastel yang bisa disimpan PNG / dibagikan',
    route: '/wrapped',
    icon: LucideIcons.sparkles,
    category: _FeatureCategory.insights,
    keywords: ['wrapped', 'rekap', 'pastel', 'png', 'share'],
  ),
  _FeatureEntry(
    title: 'Streak & Lencana Hemat',
    subtitle: 'Lihat konsistensi & koleksi badge imutmu',
    route: '/lencana',
    icon: LucideIcons.trophy,
    category: _FeatureCategory.insights,
    keywords: ['streak', 'lencana', 'badge', 'hemat'],
  ),
  _FeatureEntry(
    title: 'Kupon Hadiah',
    subtitle: 'Klaim kupon spesial dari streak & target hemat',
    route: '/kupon',
    icon: LucideIcons.gift,
    category: _FeatureCategory.insights,
    keywords: ['kupon', 'hadiah', 'reward', 'voucher'],
  ),
  _FeatureEntry(
    title: 'Tips Keuangan 1 Menit',
    subtitle: 'Bacaan ringan & praktis biar makin bijak atur uang',
    route: '/tips',
    icon: LucideIcons.lightbulb,
    category: _FeatureCategory.insights,
    keywords: ['tips', 'hemat', 'edukasi', 'baca'],
  ),
];

class FeatureHubScreen extends StatefulWidget {
  const FeatureHubScreen({super.key});

  @override
  State<FeatureHubScreen> createState() => _FeatureHubScreenState();
}

class _FeatureHubScreenState extends State<FeatureHubScreen> {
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
    final q = _query.trim().toLowerCase();

    final filtered = _allFeatures.where((item) {
      if (_selectedCategory != _FeatureCategory.all &&
          item.category != _selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q) ||
          item.keywords.any((k) => k.contains(q));
    }).toList(growable: false);

    final sections = _selectedCategory == _FeatureCategory.all
        ? _FeatureCategory.values.where((c) => c != _FeatureCategory.all)
        : [_selectedCategory];

    return MihuuThemedScaffold(
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Semua Fitur & Alat',
            subtitle: 'Alat bantu harian, belanja, target & wawasan',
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
                        hintText: 'Cari fitur (arisan, promo, brankas...)',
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
                    label: cat.label,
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
                            'Fitur "$_query" belum ketemu.',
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
                          SettingsSectionLabel(section.label),
                          SettingsGroupCard(
                            children: [
                              for (final item in filtered
                                  .where((e) => e.category == section))
                                SettingsRowTile(
                                  icon: item.icon,
                                  title: item.title,
                                  subtitle: item.subtitle,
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
