import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/highlighted_text.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/widgets/transaction_form_sheet.dart';

class _CommandDestination {
  const _CommandDestination({
    required this.title,
    required this.subtitle,
    required this.route,
    required this.icon,
    required this.keywords,
  });

  final String title;
  final String subtitle;
  final String route;
  final IconData icon;
  final List<String> keywords;
}

const List<_CommandDestination> _allDestinations = [
  _CommandDestination(
    title: 'Studio Tema',
    subtitle: 'Ubah warna, font & gaya kartu',
    route: '/pengaturan/tema',
    icon: LucideIcons.palette,
    keywords: ['tema', 'warna', 'font', 'tampilan', 'dark', 'mode'],
  ),
  _CommandDestination(
    title: 'Tata Letak Beranda',
    subtitle: 'Urutkan, sembunyikan kartu & pintasan',
    route: '/pengaturan/beranda',
    icon: LucideIcons.layoutDashboard,
    keywords: ['beranda', 'modular', 'customizer', 'layout', 'pin', 'sematan'],
  ),
  _CommandDestination(
    title: 'Antrean Draf Cepat',
    subtitle: 'Catat kilat di kasir & rapikan nanti',
    route: '/antrean',
    icon: LucideIcons.inbox,
    keywords: ['draf', 'inbox', 'antrean', 'kasir', 'cepat', 'quick'],
  ),
  _CommandDestination(
    title: 'Kapsul Waktu Keuangan',
    subtitle: 'Pesan & target terkunci 3–12 bulan',
    route: '/kapsul-waktu',
    icon: LucideIcons.lock,
    keywords: ['kapsul', 'waktu', 'pesan', 'time capsule'],
  ),
  _CommandDestination(
    title: 'Penghitung Uang Fisik',
    subtitle: 'Cash counter per pecahan Rupiah',
    route: '/hitung-uang',
    icon: LucideIcons.banknote,
    keywords: ['cash', 'counter', 'hitung', 'uang', 'tunai', 'fisik'],
  ),
  _CommandDestination(
    title: 'Brankas Rekening & VA',
    subtitle: 'Nomor rekening favorit salin 1 ketuk',
    route: '/brankas',
    icon: LucideIcons.vault,
    keywords: ['brankas', 'rekening', 'va', 'bank', 'nomor'],
  ),
  _CommandDestination(
    title: 'Kunci Privasi & Log PIN',
    subtitle: 'PIN, biometrik & riwayat akses',
    route: '/pengaturan/privasi',
    icon: LucideIcons.shieldCheck,
    keywords: ['pin', 'privasi', 'kunci', 'log', 'audit', 'biometrik'],
  ),
  _CommandDestination(
    title: 'Backup & Restore Lokal',
    subtitle: 'Cadangkan JSON atau ekspor CSV',
    route: '/pengaturan/backup',
    icon: LucideIcons.database,
    keywords: ['backup', 'restore', 'ekspor', 'csv', 'cadangan'],
  ),
  _CommandDestination(
    title: 'Riwayat Transaksi',
    subtitle: 'Cari, filter & edit massal catatan',
    route: '/riwayat',
    icon: LucideIcons.receipt,
    keywords: ['riwayat', 'history', 'cari', 'filter', 'edit massal'],
  ),
  _CommandDestination(
    title: 'Kalkulator Cek Promo',
    subtitle: 'Diskon bertumpuk & harga satuan',
    route: '/kalkulator-promo',
    icon: LucideIcons.calculator,
    keywords: ['promo', 'diskon', 'kalkulator', 'satuan'],
  ),
  _CommandDestination(
    title: 'Date Jar (Tabungan Kencan)',
    subtitle: 'Celengan kegiatan bersama',
    route: '/date-jar',
    icon: LucideIcons.heart,
    keywords: ['date', 'jar', 'kencan', 'tabungan'],
  ),
  _CommandDestination(
    title: 'Daftar Belanja Otomatis',
    subtitle: 'Checklist belanja jadi transaksi',
    route: '/daftar-belanja',
    icon: LucideIcons.shoppingCart,
    keywords: ['belanja', 'shopping', 'daftar', 'checklist'],
  ),
  _CommandDestination(
    title: 'Pelacak Arisan',
    subtitle: 'Progres setoran & giliran arisan',
    route: '/arisan',
    icon: LucideIcons.users,
    keywords: ['arisan', 'iuran', 'grup'],
  ),
  _CommandDestination(
    title: 'Kartu & Dompet',
    subtitle: 'Atur Cash, Bank & E-Wallet',
    route: '/kartu',
    icon: LucideIcons.creditCard,
    keywords: ['kartu', 'dompet', 'wallet', 'bank', 'ewallet'],
  ),
  _CommandDestination(
    title: 'Celengan Target',
    subtitle: 'Wishlist tabungan & progres',
    route: '/tabungan',
    icon: LucideIcons.piggyBank,
    keywords: ['celengan', 'tabungan', 'target', 'wishlist'],
  ),
  _CommandDestination(
    title: 'Impor Mutasi CSV / PDF',
    subtitle: 'Pindai mutasi bank offline',
    route: '/impor-mutasi',
    icon: LucideIcons.fileInput,
    keywords: ['impor', 'mutasi', 'csv', 'pdf', 'bank'],
  ),
  _CommandDestination(
    title: 'Tong Sampah 30 Hari',
    subtitle: 'Pulihkan transaksi terhapus',
    route: '/sampah',
    icon: LucideIcons.trash2,
    keywords: ['sampah', 'trash', 'hapus', 'pulihkan'],
  ),
  _CommandDestination(
    title: 'Top Merchant',
    subtitle: 'Tempat paling sering jajan',
    route: '/top-merchant',
    icon: LucideIcons.store,
    keywords: ['merchant', 'toko', 'top', 'jajan'],
  ),
  _CommandDestination(
    title: 'Cek Selisih Saldo',
    subtitle: 'Rekonsiliasi dompet asli',
    route: '/cek-selisih',
    icon: LucideIcons.scale,
    keywords: ['selisih', 'rekonsiliasi', 'cocok'],
  ),
  _CommandDestination(
    title: 'Buku Catatan Harga',
    subtitle: 'Riwayat harga barang termurah',
    route: '/buku-harga',
    icon: LucideIcons.tag,
    keywords: ['harga', 'buku', 'termurah'],
  ),
];

Future<void> showCommandPaletteSheet(BuildContext context) {
  HapticFeedback.selectionClick();
  return showModalBottomSheet<void>(
    context: context,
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
  String _query = '';

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final now = DateTime.now();
    final rangeStart = DateTime(now.year, now.month - 6, 1);
    final rangeEnd = DateTime(now.year, now.month + 1, 1);
    final txAsync = ref.watch(
      transactionsInRangeProvider(start: rangeStart, end: rangeEnd),
    );

    final q = _query.trim().toLowerCase();
    final matchedDestinations = q.isEmpty
        ? _allDestinations.take(6).toList(growable: false)
        : _allDestinations.where((d) {
            return d.title.toLowerCase().contains(q) ||
                d.subtitle.toLowerCase().contains(q) ||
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
                      autofocus: true,
                      onChanged: (v) => setState(() => _query = v),
                      style: theme.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: 'Cari transaksi atau fitur (tema, brankas, kapsul)...',
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.65),
                        ),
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
                      q.isEmpty ? 'Pintasan Populer' : 'Fitur & Pengaturan',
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
                                    dest.title,
                                    query: _query,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  HighlightedText(
                                    dest.subtitle,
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
                      'Riwayat Transaksi',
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
                        showTransactionFormSheet(context, existing: tx);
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
                                    tx.categoryName ?? 'Tanpa kategori',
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
                        'Tidak ada hasil untuk "$_query".',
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
