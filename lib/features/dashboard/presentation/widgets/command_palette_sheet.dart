import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/highlighted_text.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/widgets/transaction_detail_sheet.dart';

class _CommandDestination {
  const _CommandDestination({
    required this.title,
    required this.subtitle,
    this.titleEn,
    this.subtitleEn,
    required this.route,
    required this.icon,
    required this.keywords,
  });

  final String title;
  final String subtitle;
  final String? titleEn;
  final String? subtitleEn;
  final String route;
  final IconData icon;
  final List<String> keywords;

  String displayTitle(bool isEn) => isEn ? (titleEn ?? title) : title;
  String displaySubtitle(bool isEn) =>
      isEn ? (subtitleEn ?? subtitle) : subtitle;
}

const List<_CommandDestination> _allDestinations = [
  _CommandDestination(
    title: 'Studio Tema',
    subtitle: 'Ubah warna, font & gaya kartu',
    titleEn: 'Theme Studio',
    subtitleEn: 'Change colors, fonts & card styles',
    route: '/pengaturan/tema',
    icon: LucideIcons.palette,
    keywords: ['tema', 'warna', 'font', 'tampilan', 'dark', 'mode', 'theme'],
  ),
  _CommandDestination(
    title: 'Tata Letak Beranda',
    subtitle: 'Urutkan, sembunyikan kartu & pintasan',
    titleEn: 'Home Layout',
    subtitleEn: 'Reorder, hide cards & shortcuts',
    route: '/pengaturan/beranda',
    icon: LucideIcons.layoutDashboard,
    keywords: ['beranda', 'modular', 'customizer', 'layout', 'pin', 'home'],
  ),
  _CommandDestination(
    title: 'Antrean Draf Cepat',
    subtitle: 'Catat kilat di kasir & rapikan nanti',
    titleEn: 'Quick Draft Inbox',
    subtitleEn: 'Jot fast at checkout & tidy up later',
    route: '/antrean',
    icon: LucideIcons.inbox,
    keywords: ['draf', 'inbox', 'antrean', 'kasir', 'cepat', 'quick'],
  ),
  _CommandDestination(
    title: 'Kapsul Waktu Keuangan',
    subtitle: 'Pesan & target terkunci 3–12 bulan',
    titleEn: 'Money Time Capsule',
    subtitleEn: 'Notes & goals locked for 3–12 months',
    route: '/kapsul-waktu',
    icon: LucideIcons.lock,
    keywords: ['kapsul', 'waktu', 'pesan', 'time capsule'],
  ),
  _CommandDestination(
    title: 'Penghitung Uang Fisik',
    subtitle: 'Cash counter per pecahan Rupiah',
    titleEn: 'Cash Counter',
    subtitleEn: 'Count bills & coins by denomination',
    route: '/hitung-uang',
    icon: LucideIcons.banknote,
    keywords: ['cash', 'counter', 'hitung', 'uang', 'tunai', 'fisik'],
  ),
  _CommandDestination(
    title: 'Brankas Rekening & VA',
    subtitle: 'Nomor rekening favorit salin 1 ketuk',
    titleEn: 'Account & VA Vault',
    subtitleEn: 'Copy favorite bank numbers in 1 tap',
    route: '/brankas',
    icon: LucideIcons.vault,
    keywords: ['brankas', 'rekening', 'va', 'bank', 'nomor', 'vault'],
  ),
  _CommandDestination(
    title: 'Kunci Privasi & Log PIN',
    subtitle: 'PIN, biometrik & riwayat akses',
    titleEn: 'Privacy Lock & PIN Log',
    subtitleEn: 'PIN, biometrics & access history',
    route: '/pengaturan/privasi',
    icon: LucideIcons.shieldCheck,
    keywords: ['pin', 'privasi', 'kunci', 'log', 'audit', 'biometrik'],
  ),
  _CommandDestination(
    title: 'Backup & Restore Lokal',
    subtitle: 'Cadangkan JSON atau ekspor CSV',
    titleEn: 'Local Backup & Restore',
    subtitleEn: 'Back up JSON or export CSV',
    route: '/pengaturan/backup',
    icon: LucideIcons.database,
    keywords: ['backup', 'restore', 'ekspor', 'csv', 'cadangan'],
  ),
  _CommandDestination(
    title: 'Riwayat Transaksi',
    subtitle: 'Cari, filter & edit massal catatan',
    titleEn: 'Transactions',
    subtitleEn: 'Search, filter & bulk edit entries',
    route: '/riwayat',
    icon: LucideIcons.receipt,
    keywords: ['riwayat', 'history', 'transaksi', 'cari', 'filter'],
  ),
  _CommandDestination(
    title: 'Kalkulator Cek Promo',
    subtitle: 'Diskon bertumpuk & harga satuan',
    titleEn: 'Promo Calculator',
    subtitleEn: 'Stacked discounts & unit prices',
    route: '/kalkulator-promo',
    icon: LucideIcons.calculator,
    keywords: ['promo', 'diskon', 'kalkulator', 'satuan', 'discount'],
  ),
  _CommandDestination(
    title: 'Date Jar (Tabungan Kencan)',
    subtitle: 'Celengan kegiatan bersama',
    titleEn: 'Date Jar',
    subtitleEn: 'Shared activity savings jar',
    route: '/date-jar',
    icon: LucideIcons.heart,
    keywords: ['date', 'jar', 'kencan', 'tabungan'],
  ),
  _CommandDestination(
    title: 'Daftar Belanja Otomatis',
    subtitle: 'Checklist belanja jadi transaksi',
    titleEn: 'Shopping List',
    subtitleEn: 'Turn checklist items into transactions',
    route: '/daftar-belanja',
    icon: LucideIcons.shoppingCart,
    keywords: ['belanja', 'shopping', 'daftar', 'checklist'],
  ),
  _CommandDestination(
    title: 'Pelacak Arisan',
    subtitle: 'Progres setoran & giliran arisan',
    titleEn: 'Arisan Tracker',
    subtitleEn: 'Contribution progress & payout turns',
    route: '/arisan',
    icon: LucideIcons.users,
    keywords: ['arisan', 'iuran', 'grup'],
  ),
  _CommandDestination(
    title: 'Kartu & Dompet',
    subtitle: 'Atur Cash, Bank & E-Wallet',
    titleEn: 'Cards & Wallets',
    subtitleEn: 'Manage Cash, Bank & E-Wallets',
    route: '/kartu',
    icon: LucideIcons.creditCard,
    keywords: ['kartu', 'dompet', 'wallet', 'bank', 'ewallet', 'cards'],
  ),
  _CommandDestination(
    title: 'Celengan Target',
    subtitle: 'Wishlist tabungan & progres',
    titleEn: 'Savings Goals',
    subtitleEn: 'Wishlist savings & progress',
    route: '/tabungan',
    icon: LucideIcons.coins,
    keywords: ['celengan', 'tabungan', 'target', 'wishlist', 'savings'],
  ),
  _CommandDestination(
    title: 'Impor Mutasi CSV / PDF',
    subtitle: 'Pindai mutasi bank offline',
    titleEn: 'Import Statement CSV / PDF',
    subtitleEn: 'Scan bank statements offline',
    route: '/impor-mutasi',
    icon: LucideIcons.fileInput,
    keywords: ['impor', 'mutasi', 'csv', 'pdf', 'bank', 'import'],
  ),
  _CommandDestination(
    title: 'Tong Sampah 30 Hari',
    subtitle: 'Pulihkan transaksi terhapus',
    titleEn: '30-Day Trash',
    subtitleEn: 'Restore deleted transactions',
    route: '/sampah',
    icon: LucideIcons.trash2,
    keywords: ['sampah', 'trash', 'hapus', 'pulihkan', 'restore'],
  ),
  _CommandDestination(
    title: 'Top Merchant',
    subtitle: 'Tempat paling sering jajan',
    titleEn: 'Top Merchants',
    subtitleEn: 'Places you spend at most often',
    route: '/top-merchant',
    icon: LucideIcons.store,
    keywords: ['merchant', 'toko', 'top', 'jajan'],
  ),
  _CommandDestination(
    title: 'Cek Selisih Saldo',
    subtitle: 'Rekonsiliasi dompet asli',
    titleEn: 'Balance Reconcile',
    subtitleEn: 'Match app & real wallet balances',
    route: '/cek-selisih',
    icon: LucideIcons.scale,
    keywords: ['selisih', 'rekonsiliasi', 'cocok', 'reconcile'],
  ),
  _CommandDestination(
    title: 'Buku Catatan Harga',
    subtitle: 'Riwayat harga barang termurah',
    titleEn: 'Price Book',
    subtitleEn: 'Track lowest item prices over time',
    route: '/buku-harga',
    icon: LucideIcons.tag,
    keywords: ['harga', 'buku', 'termurah', 'price'],
  ),
  _CommandDestination(
    title: 'Semua Fitur & Alat',
    subtitle: 'Jelajahi seluruh alat bantu Mihuu',
    titleEn: 'All Features & Tools',
    subtitleEn: 'Explore every tool in Mihuu',
    route: '/fitur',
    icon: LucideIcons.layoutGrid,
    keywords: ['fitur', 'alat', 'hub', 'semua', 'features', 'tools'],
  ),
  _CommandDestination(
    title: 'Transaksi Berulang',
    subtitle: 'Gaji, kos, kuota & langganan rutin',
    titleEn: 'Recurring Transactions',
    subtitleEn: 'Salary, rent, data plan & routines',
    route: '/berulang',
    icon: LucideIcons.repeat,
    keywords: ['berulang', 'rutin', 'gaji', 'kos', 'recurring'],
  ),
  _CommandDestination(
    title: 'Template Favorit',
    subtitle: 'Pintasan transaksi 1 ketuk',
    titleEn: 'Favorite Templates',
    subtitleEn: 'One-tap transaction shortcuts',
    route: '/template',
    icon: LucideIcons.zap,
    keywords: ['template', 'favorit', 'cepat', 'shortcuts'],
  ),
  _CommandDestination(
    title: 'Radar Free Trial & Langganan',
    subtitle: 'Tagihan rutin & pengingat H-2',
    titleEn: 'Subscriptions & Trial Radar',
    subtitleEn: 'Recurring bills & D-2 reminders',
    route: '/langganan',
    icon: LucideIcons.radar,
    keywords: ['langganan', 'trial', 'subscription'],
  ),
  _CommandDestination(
    title: 'Garansi & Masa Pakai',
    subtitle: 'Struk garansi & pengingat restock',
    titleEn: 'Warranty & Lifespan',
    subtitleEn: 'Warranty receipts & restock alerts',
    route: '/garansi',
    icon: LucideIcons.shieldCheck,
    keywords: ['garansi', 'restock', 'masa pakai', 'warranty'],
  ),
  _CommandDestination(
    title: 'Tahan Beli Dulu',
    subtitle: 'Timer 24/72 jam rem belanja impulsif',
    titleEn: 'Cooling-Off Timer',
    subtitleEn: '24/72h pause for impulse buys',
    route: '/tahan-beli',
    icon: LucideIcons.hourglass,
    keywords: ['tahan', 'beli', 'impulsif', 'cooling'],
  ),
  _CommandDestination(
    title: 'Coin Flip & Roda Jajan',
    subtitle: 'Bantu putuskan beli atau tahan',
    titleEn: 'Coin Flip & Spend Wheel',
    subtitleEn: 'Help decide whether to buy or skip',
    route: '/coin-flip',
    icon: LucideIcons.coins,
    keywords: ['coin', 'flip', 'roda', 'jajan', 'wheel'],
  ),
  _CommandDestination(
    title: 'Pembelian Paling Worth It',
    subtitle: 'Beri bintang pada transaksi terbaik',
    titleEn: 'Most Worth-It Buys',
    subtitleEn: 'Star your best purchases',
    route: '/worth-it',
    icon: LucideIcons.star,
    keywords: ['worth it', 'bintang', 'terbaik', 'star'],
  ),
  _CommandDestination(
    title: 'Banner Tanggal Spesial',
    subtitle: 'Ulang tahun, anniversary & pesan khusus',
    titleEn: 'Special Dates Banner',
    subtitleEn: 'Birthdays, anniversaries & notes',
    route: '/tanggal-spesial',
    icon: LucideIcons.partyPopper,
    keywords: ['tanggal', 'spesial', 'anniversary', 'ultah', 'birthday'],
  ),
  _CommandDestination(
    title: 'Streak & Lencana Hemat',
    subtitle: 'Konsistensi & koleksi badge imut',
    titleEn: 'Streaks & Saving Badges',
    subtitleEn: 'Consistency & cute badge collection',
    route: '/lencana',
    icon: LucideIcons.trophy,
    keywords: ['streak', 'lencana', 'badge', 'badges'],
  ),
  _CommandDestination(
    title: 'Kupon Hadiah',
    subtitle: 'Klaim kupon spesial dari streak',
    titleEn: 'Reward Vouchers',
    subtitleEn: 'Claim special vouchers from streaks',
    route: '/kupon',
    icon: LucideIcons.gift,
    keywords: ['kupon', 'hadiah', 'voucher', 'reward'],
  ),
  _CommandDestination(
    title: 'Mihuu Wrapped',
    subtitle: 'Rekap pastel yang bisa dibagikan',
    titleEn: 'Mihuu Wrapped',
    subtitleEn: 'Shareable pastel recap',
    route: '/wrapped',
    icon: LucideIcons.sparkles,
    keywords: ['wrapped', 'rekap', 'png', 'share'],
  ),
  _CommandDestination(
    title: 'Rapor Mingguan',
    subtitle: 'Evaluasi minggu ini & stempel kucing',
    titleEn: 'Weekly Report',
    subtitleEn: 'Weekly review & cat stamp',
    route: '/rapor-mingguan',
    icon: LucideIcons.award,
    keywords: ['rapor', 'mingguan', 'evaluasi', 'weekly', 'report'],
  ),
  _CommandDestination(
    title: 'Ringkasan Tag',
    subtitle: 'Pengeluaran per label khusus',
    titleEn: 'Tag Summary',
    subtitleEn: 'Spending grouped by custom tags',
    route: '/tag',
    icon: LucideIcons.hash,
    keywords: ['tag', 'label', 'hashtag', 'summary'],
  ),
  _CommandDestination(
    title: 'Tips Keuangan 1 Menit',
    subtitle: 'Bacaan ringan biar makin hemat',
    titleEn: '1-Minute Money Tips',
    subtitleEn: 'Quick reads to save smarter',
    route: '/tips',
    icon: LucideIcons.lightbulb,
    keywords: ['tips', 'hemat', 'edukasi', 'money'],
  ),
  _CommandDestination(
    title: 'Kelola Kategori',
    subtitle: 'Tambah, ubah ikon & warna kategori',
    titleEn: 'Manage Categories',
    subtitleEn: 'Add, edit category icons & colors',
    route: '/kategori',
    icon: LucideIcons.tags,
    keywords: ['kategori', 'ikon', 'warna', 'categories'],
  ),
  _CommandDestination(
    title: 'Manajer Penyimpanan',
    subtitle: 'Bersihkan foto struk lama offline',
    titleEn: 'Storage Manager',
    subtitleEn: 'Clean up old offline receipt photos',
    route: '/penyimpanan',
    icon: LucideIcons.hardDrive,
    keywords: ['penyimpanan', 'storage', 'foto', 'bersihkan'],
  ),
  _CommandDestination(
    title: 'Kustomisasi Navbar',
    subtitle: 'Pilih 3–6 tab & atur urutannya',
    titleEn: 'Customize Navbar',
    subtitleEn: 'Choose 3–6 tabs & reorder them',
    route: '/pengaturan/navbar',
    icon: LucideIcons.panelBottom,
    keywords: ['navbar', 'menu bawah', 'tab'],
  ),
  _CommandDestination(
    title: 'Ikon Aplikasi',
    subtitle: 'Pilih wajah kucing di layar utama',
    titleEn: 'App Icon',
    subtitleEn: 'Choose your home screen cat face',
    route: '/pengaturan/ikon',
    icon: LucideIcons.cat,
    keywords: ['ikon', 'icon', 'kucing', 'app icon'],
  ),
  _CommandDestination(
    title: 'Contekan Gestur',
    subtitle: 'Daftar pintasan cepat di Mihuu',
    titleEn: 'Gesture Cheat Sheet',
    subtitleEn: 'All quick shortcuts in Mihuu',
    route: '/pengaturan/gestur',
    icon: LucideIcons.hand,
    keywords: ['gestur', 'pintasan', 'swipe', 'gesture'],
  ),
  _CommandDestination(
    title: 'Cek Izin & Notifikasi',
    subtitle: 'Pastikan pengingat & baterai aman',
    titleEn: 'Permissions & Notifications',
    subtitleEn: 'Check reminders & battery settings',
    route: '/pengaturan/cek-izin',
    icon: LucideIcons.bellRing,
    keywords: ['izin', 'notifikasi', 'pengingat', 'notifications'],
  ),
  _CommandDestination(
    title: 'Log Error & Diagnostik',
    subtitle: 'Catatan teknis saat ada kendala',
    titleEn: 'Error Log & Diagnostics',
    subtitleEn: 'Technical logs when issues occur',
    route: '/pengaturan/log-error',
    icon: LucideIcons.bug,
    keywords: ['log', 'error', 'bug'],
  ),
  _CommandDestination(
    title: 'Pengaturan Umum',
    subtitle: 'Profil, mode tenang, suara & reality check',
    titleEn: 'General Settings',
    subtitleEn: 'Profile, zen mode, sound & reality check',
    route: '/pengaturan/umum',
    icon: LucideIcons.userCog,
    keywords: ['pengaturan', 'umum', 'zen', 'suara', 'nama', 'general'],
  ),
  _CommandDestination(
    title: 'Aksesibilitas & Kenyamanan',
    subtitle: 'Ukuran nominal, kontras & hemat baterai',
    titleEn: 'Accessibility & Comfort',
    subtitleEn: 'Amount scale, contrast & battery saver',
    route: '/pengaturan/kenyamanan',
    icon: LucideIcons.sunMedium,
    keywords: ['aksesibilitas', 'huruf', 'kontras', 'baterai', 'accessibility'],
  ),
  _CommandDestination(
    title: 'Cerita Sambutan Mihuu',
    subtitle: 'Putar ulang intro & tanggal gajian',
    titleEn: 'Mihuu Welcome Story',
    subtitleEn: 'Replay intro & payday setup',
    route: '/welcome-story',
    icon: LucideIcons.sparkles,
    keywords: ['sambutan', 'intro', 'gajian', 'welcome'],
  ),
];

Future<void> showCommandPaletteSheet(BuildContext context) {
  HapticFeedback.selectionClick();
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _CommandPaletteSheet(),
  );
}

class _CommandPaletteSheet extends ConsumerStatefulWidget {
  const _CommandPaletteSheet();

  @override
  ConsumerState<_CommandPaletteSheet> createState() =>
      _CommandPaletteSheetState();
}

class _CommandPaletteSheetState extends ConsumerState<_CommandPaletteSheet> {
  final _queryCtrl = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _searchFocusNode.requestFocus();
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    });
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _queryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final now = DateTime.now();
    final rangeStart = DateTime(now.year, now.month - 6, 1);
    final rangeEnd = DateTime(now.year, now.month + 1, 1);
    final txAsync = ref.watch(
      transactionsInRangeProvider(start: rangeStart, end: rangeEnd),
    );

    final isEn = language == AppLanguage.en;
    final q = _query.trim().toLowerCase();
    final matchedDestinations = q.isEmpty
        ? _allDestinations.take(6).toList(growable: false)
        : _allDestinations.where((d) {
            return d.title.toLowerCase().contains(q) ||
                d.subtitle.toLowerCase().contains(q) ||
                (d.titleEn?.toLowerCase().contains(q) ?? false) ||
                (d.subtitleEn?.toLowerCase().contains(q) ?? false) ||
                d.keywords.any((k) => k.contains(q));
          }).toList(growable: false);

    final matchedTransactions = q.isEmpty
        ? const <TransactionEntity>[]
        : (txAsync.value ?? const <TransactionEntity>[])
            .where((tx) {
              return tx.title.toLowerCase().contains(q) ||
                  (tx.note?.toLowerCase().contains(q) ?? false) ||
                  (tx.tag?.toLowerCase().contains(q) ?? false);
            })
            .take(6)
            .toList(growable: false);

    return Container(
      height: MediaQuery.sizeOf(context).height * 0.78,
      margin: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            width: 38,
            height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: ds.cardBorder.withValues(alpha: 0.65),
                  width: ds.borderWidth,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.search,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _queryCtrl,
                      focusNode: _searchFocusNode,
                      autofocus: true,
                      onChanged: (v) => setState(() => _query = v),
                      style: theme.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: s.cmdSearchHint,
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.65),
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
                        _queryCtrl.clear();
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
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              children: [
                if (matchedDestinations.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
                    child: Text(
                      q.isEmpty ? s.cmdPopularShortcuts : s.cmdFeaturesAndSettings,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  for (final dest in matchedDestinations)
                    MihuuPressable(
                      onTap: () {
                        Navigator.of(context).pop();
                        context.push(dest.route);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.11),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                dest.icon,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  HighlightedText(
                                    dest.displayTitle(isEn),
                                    query: _query,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  HighlightedText(
                                    dest.displaySubtitle(isEn),
                                    query: _query,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              LucideIcons.arrowUpRight,
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
                if (matchedTransactions.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
                    child: Text(
                      s.cmdTransactions,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  for (final tx in matchedTransactions)
                    MihuuPressable(
                      onTap: () {
                        Navigator.of(context).pop();
                        showTransactionDetailSheet(context, transaction: tx);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: (tx.type == TransactionKind.income
                                        ? ds.incomeColor
                                        : ds.expenseColor)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                tx.type == TransactionKind.income
                                    ? LucideIcons.arrowDownLeft
                                    : LucideIcons.arrowUpRight,
                                size: 18,
                                color: tx.type == TransactionKind.income
                                    ? ds.incomeColor
                                    : ds.expenseColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  HighlightedText(
                                    tx.title,
                                    query: _query,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  HighlightedText(
                                    tx.categoryName ?? s.cmdNoCategory,
                                    query: _query,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              CurrencyFormatter.format(tx.amount),
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: tx.type == TransactionKind.income
                                    ? ds.incomeColor
                                    : ds.expenseColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
                if (q.isNotEmpty &&
                    matchedDestinations.isEmpty &&
                    matchedTransactions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        s.cmdNoResults(_query),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
