import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';

class _GestureItem {
  const _GestureItem({
    required this.icon,
    required this.title,
    required this.gesture,
    required this.result,
  });

  final IconData icon;
  final String title;
  final String gesture;
  final String result;
}

class GestureCheatSheetScreen extends ConsumerWidget {
  const GestureCheatSheetScreen({super.key});

  static const _itemsId = <_GestureItem>[
    _GestureItem(
      icon: LucideIcons.plus,
      title: 'Aksi Cepat Tombol +',
      gesture: 'Tahan tombol + lalu geser',
      result: 'Kiri: Scan struk • Atas: Transfer • Kanan: Pemasukan',
    ),
    _GestureItem(
      icon: LucideIcons.copy,
      title: 'Duplikasi Transaksi',
      gesture: 'Geser kartu transaksi ke kanan',
      result: 'Salin catatan serupa langsung ke hari ini',
    ),
    _GestureItem(
      icon: LucideIcons.trash2,
      title: 'Hapus ke Tong Sampah',
      gesture: 'Geser kartu transaksi ke kiri',
      result: 'Pindahkan ke Tong Sampah 30 hari (bisa dibatalkan)',
    ),
    _GestureItem(
      icon: LucideIcons.listChecks,
      title: 'Edit Massal di Riwayat',
      gesture: 'Tekan lama salah satu transaksi',
      result: 'Pilih banyak catatan untuk ubah kategori, dompet, tag, atau hapus',
    ),
    _GestureItem(
      icon: LucideIcons.smartphone,
      title: 'Sensor Saldo Instan',
      gesture: 'Goyang HP sedikit',
      result: 'Sembunyikan atau tampilkan semua nominal di layar',
    ),
    _GestureItem(
      icon: LucideIcons.pawPrint,
      title: 'Elus Kucing Mihuu',
      gesture: 'Ketuk ikon kucing di Beranda',
      result: 'Dengarkan sapaan hangat & animasi imut dari Mihuu',
    ),
    _GestureItem(
      icon: LucideIcons.search,
      title: 'Pencarian Universal',
      gesture: 'Tarik layar Beranda ke bawah',
      result: 'Buka Command Palette untuk lompat ke fitur apa pun',
    ),
    _GestureItem(
      icon: LucideIcons.calendarRange,
      title: 'Pindah Bulan Cepat',
      gesture: 'Geser kartu saldo kiri/kanan',
      result: 'Ganti bulan sekejap, atau ketuk nama bulan untuk pilih grid tahun',
    ),
    _GestureItem(
      icon: LucideIcons.chartPie,
      title: 'Saring dari Grafik',
      gesture: 'Ketuk irisan donut di Statistik',
      result: 'Lihat daftar transaksi kategori tersebut tanpa pindah halaman',
    ),
    _GestureItem(
      icon: LucideIcons.chevronsUpDown,
      title: 'Lompat Tanggal Cepat',
      gesture: 'Seret scrollbar tipis di tepi kanan Riwayat',
      result: 'Balon tanggal muncul agar langsung melompat ke awal bulan',
    ),
  ];

  static const _itemsEn = <_GestureItem>[
    _GestureItem(
      icon: LucideIcons.plus,
      title: 'Quick Actions on + Button',
      gesture: 'Hold the + button and swipe',
      result: 'Left: Scan receipt • Up: Transfer • Right: Income',
    ),
    _GestureItem(
      icon: LucideIcons.copy,
      title: 'Duplicate Transaction',
      gesture: 'Swipe a transaction card right',
      result: 'Copy a similar entry directly to today',
    ),
    _GestureItem(
      icon: LucideIcons.trash2,
      title: 'Move to Trash',
      gesture: 'Swipe a transaction card left',
      result: 'Move to 30-day Trash (can be undone)',
    ),
    _GestureItem(
      icon: LucideIcons.listChecks,
      title: 'Bulk Edit in Transactions',
      gesture: 'Long-press any transaction',
      result: 'Select multiple entries to change category, wallet, tag, or delete',
    ),
    _GestureItem(
      icon: LucideIcons.smartphone,
      title: 'Instant Balance Privacy',
      gesture: 'Gently shake your phone',
      result: 'Hide or show all amounts on screen',
    ),
    _GestureItem(
      icon: LucideIcons.pawPrint,
      title: 'Pet Mihuu the Cat',
      gesture: 'Tap the cat icon on Home',
      result: 'Hear a warm greeting & cute animation from Mihuu',
    ),
    _GestureItem(
      icon: LucideIcons.search,
      title: 'Universal Search',
      gesture: 'Pull down on the Home screen',
      result: 'Open the Command Palette to jump to any feature',
    ),
    _GestureItem(
      icon: LucideIcons.calendarRange,
      title: 'Quick Month Switch',
      gesture: 'Swipe the balance card left/right',
      result: 'Switch months instantly, or tap the month name for a year grid',
    ),
    _GestureItem(
      icon: LucideIcons.chartPie,
      title: 'Filter from Chart',
      gesture: 'Tap a donut slice in Analytics',
      result: 'View transactions for that category without leaving the page',
    ),
    _GestureItem(
      icon: LucideIcons.chevronsUpDown,
      title: 'Quick Date Jump',
      gesture: 'Drag the thin scrollbar on the right of Transactions',
      result: 'A date bubble appears to jump straight to the start of a month',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final items = isEn ? _itemsEn : _itemsId;
    final theme = Theme.of(context);

    return MihuuThemedScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 36),
        children: [
          MihuuHeader(
            title: isEn ? 'Gesture Cheat Sheet' : 'Contekan Gestur',
            subtitle: isEn
                ? 'All quick shortcuts in Mihuu'
                : 'Semua pintasan cepat di Mihuu',
            showBack: true,
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 14),
          ),
          MihuuSurfaceCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  LucideIcons.sparkles,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isEn
                        ? 'Forgot a shortcut? Check this list anytime to log even faster!'
                        : 'Lupa cara pakai pintasan? Cek daftar ini kapan saja biar mencatat makin sat-set!',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < items.length; i++) ...[
            _GestureCard(item: items[i]),
            if (i < items.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _GestureCard extends StatelessWidget {
  const _GestureCard({required this.item});

  final _GestureItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              item.icon,
              size: 20,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.gesture,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  item.result,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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
