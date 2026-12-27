import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/mihuu_ui.dart';

class _FeatureGroup {
  const _FeatureGroup({
    required this.title,
    required this.items,
  });

  final String title;
  final List<_FeatureEntry> items;
}

class _FeatureEntry {
  const _FeatureEntry({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;
}

List<_FeatureGroup> _buildFeatureGroups({required bool isEn}) {
  return [
    _FeatureGroup(
      title: isEn ? 'Tracking & Scanning' : 'Pencatatan & Pemindaian',
      items: [
        _FeatureEntry(
          icon: LucideIcons.plusCircle,
          label: isEn ? 'Quick Transactions' : 'Catat Transaksi',
        ),
        _FeatureEntry(
          icon: LucideIcons.scanLine,
          label: isEn ? 'Offline Receipt OCR' : 'Scan Struk Offline',
        ),
        _FeatureEntry(
          icon: LucideIcons.inbox,
          label: isEn ? 'Quick Inbox' : 'Quick Inbox',
        ),
        _FeatureEntry(
          icon: LucideIcons.fileSpreadsheet,
          label: isEn ? 'Statement Import' : 'Impor Mutasi',
        ),
        _FeatureEntry(
          icon: LucideIcons.zap,
          label: isEn ? 'Transaction Templates' : 'Template Cepat',
        ),
        _FeatureEntry(
          icon: LucideIcons.repeat,
          label: isEn ? 'Recurring Bills' : 'Transaksi Berulang',
        ),
        _FeatureEntry(
          icon: LucideIcons.tag,
          label: isEn ? 'Tags & Labels' : 'Tag & Label',
        ),
        _FeatureEntry(
          icon: LucideIcons.store,
          label: isEn ? 'Merchant Book' : 'Daftar Merchant',
        ),
      ],
    ),
    _FeatureGroup(
      title: isEn ? 'Wallets & Planning' : 'Dompet & Perencanaan',
      items: [
        _FeatureEntry(
          icon: LucideIcons.wallet,
          label: isEn ? 'Cards & Wallets' : 'Kartu & Dompet',
        ),
        _FeatureEntry(
          icon: LucideIcons.pieChart,
          label: isEn ? 'Monthly Budget' : 'Anggaran Bulanan',
        ),
        _FeatureEntry(
          icon: LucideIcons.piggyBank,
          label: isEn ? 'Savings Goals' : 'Tabungan & Target',
        ),
        _FeatureEntry(
          icon: LucideIcons.handCoins,
          label: isEn ? 'Debts & Receivables' : 'Hutang & Piutang',
        ),
        _FeatureEntry(
          icon: LucideIcons.users,
          label: isEn ? 'Arisan Tracker' : 'Pencatat Arisan',
        ),
        _FeatureEntry(
          icon: LucideIcons.calendarSync,
          label: isEn ? 'Subscriptions' : 'Langganan',
        ),
        _FeatureEntry(
          icon: LucideIcons.banknote,
          label: isEn ? 'Cash Counter' : 'Hitung Uang Tunai',
        ),
        _FeatureEntry(
          icon: LucideIcons.scale,
          label: isEn ? 'Balance Reconcile' : 'Rekonsiliasi Saldo',
        ),
      ],
    ),
    _FeatureGroup(
      title: isEn ? 'Smart Insights & Decisions' : 'Analisis & Keputusan Pintar',
      items: [
        _FeatureEntry(
          icon: LucideIcons.barChart3,
          label: isEn ? 'Weekly Report' : 'Ringkasan Mingguan',
        ),
        _FeatureEntry(
          icon: LucideIcons.sparkles,
          label: isEn ? 'Mihuu Wrapped' : 'Mihuu Wrapped',
        ),
        _FeatureEntry(
          icon: LucideIcons.droplets,
          label: isEn ? 'Micro Leak Detector' : 'Deteksi Bocor Halus',
        ),
        _FeatureEntry(
          icon: LucideIcons.percent,
          label: isEn ? 'Promo Calculator' : 'Kalkulator Promo',
        ),
        _FeatureEntry(
          icon: LucideIcons.bookOpen,
          label: isEn ? 'Price Book' : 'Buku Harga',
        ),
        _FeatureEntry(
          icon: LucideIcons.messageSquareHeart,
          label: isEn ? 'Post-Purchase Check' : 'Evaluasi Pasca-Beli',
        ),
        _FeatureEntry(
          icon: LucideIcons.compass,
          label: isEn ? 'Worth It Checker' : 'Cek Worth It',
        ),
        _FeatureEntry(
          icon: LucideIcons.lightbulb,
          label: isEn ? 'Decision Helper' : 'Asisten Keputusan',
        ),
        _FeatureEntry(
          icon: LucideIcons.timer,
          label: isEn ? 'Cooling Off Timer' : 'Jeda Impulsif',
        ),
      ],
    ),
    _FeatureGroup(
      title: isEn ? 'Lifestyle & Security' : 'Gaya Hidup & Keamanan',
      items: [
        _FeatureEntry(
          icon: LucideIcons.shoppingBasket,
          label: isEn ? 'Shopping List' : 'Daftar Belanja',
        ),
        _FeatureEntry(
          icon: LucideIcons.calendarHeart,
          label: isEn ? 'Special Dates' : 'Tanggal Spesial',
        ),
        _FeatureEntry(
          icon: LucideIcons.shield,
          label: isEn ? 'Warranty Vault' : 'Simpan Garansi',
        ),
        _FeatureEntry(
          icon: LucideIcons.hourglass,
          label: isEn ? 'Time Capsule' : 'Kapsul Waktu',
        ),
        _FeatureEntry(
          icon: LucideIcons.keyRound,
          label: isEn ? 'Account Vault' : 'Brankas Akun',
        ),
        _FeatureEntry(
          icon: LucideIcons.lock,
          label: isEn ? 'App Lock (PIN)' : 'Kunci Aplikasi',
        ),
        _FeatureEntry(
          icon: LucideIcons.hardDriveDownload,
          label: isEn ? 'Offline Backup' : 'Backup & Restore',
        ),
        _FeatureEntry(
          icon: LucideIcons.layoutGrid,
          label: isEn ? 'Home Widget Studio' : 'Home Widget Studio',
        ),
        _FeatureEntry(
          icon: LucideIcons.graduationCap,
          label: isEn ? 'Financial Tips' : 'Tips Keuangan',
        ),
        _FeatureEntry(
          icon: LucideIcons.trophy,
          label: isEn ? 'Badges & Streak' : 'Lencana & Streak',
        ),
        _FeatureEntry(
          icon: LucideIcons.trash2,
          label: isEn ? 'Storage Cleaner' : 'Pembersih Memori',
        ),
      ],
    ),
  ];
}

/// Opens a minimalist bottom sheet listing all 35+ real offline features in Mihuu.
Future<void> showMihuuFeaturesSheet(
  BuildContext context, {
  required bool isEn,
}) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;
  final groups = _buildFeatureGroups(isEn: isEn);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: cs.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (_, scrollController) {
          return SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: cs.onSurface.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEn
                                  ? '36+ Features in Mihuu'
                                  : '36+ Fitur Lengkap Mihuu',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isEn
                                  ? 'All work 100% offline on your device.'
                                  : 'Semuanya aktif 100% offline di perangkatmu.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      MihuuIconButton(
                        icon: LucideIcons.x,
                        tooltip: isEn ? 'Close' : 'Tutup',
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: groups.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 18),
                    itemBuilder: (_, index) {
                      final group = groups[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.title,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: cs.primary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: group.items.map((item) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: cs.primary.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: cs.onSurface.withValues(alpha: 0.06),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      item.icon,
                                      size: 14,
                                      color: cs.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      item.label,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: cs.onSurface,
                                          ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
