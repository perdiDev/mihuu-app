import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';

const String _kHasSeenDebtGuideKey = 'has_seen_debt_guide';

/// Persists whether the user has seen the first-time Utang & Piutang welcome sheet.
Future<bool> hasSeenDebtGuide() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_kHasSeenDebtGuideKey) ?? false;
}

Future<void> markDebtGuideSeen() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_kHasSeenDebtGuideKey, true);
}

/// Compact mini bottom sheet for contextual `(i)` help icons.
void showDebtInfoTip(
  BuildContext context, {
  required String title,
  required String description,
  String? example,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final cs = Theme.of(ctx).colorScheme;
      final ds = MihuuDesignSystem.of(ctx);
      return Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ds.cardBorder,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      LucideIcons.info,
                      size: 16,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                description,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: cs.onSurfaceVariant,
                ),
              ),
              if (example != null && example.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(ds.buttonRadius),
                  ),
                  child: Text(
                    example,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              MihuuButton(
                label: 'Mengerti',
                expand: true,
                variant: MihuuButtonVariant.soft,
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Small `(i)` icon button placed next to confusing form labels or headers.
class DebtInfoIconButton extends StatelessWidget {
  const DebtInfoIconButton({
    super.key,
    required this.title,
    required this.description,
    this.example,
  });

  final String title;
  final String description;
  final String? example;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showDebtInfoTip(
        context,
        title: title,
        description: description,
        example: example,
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          LucideIcons.info,
          size: 15,
          color: cs.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// First-time welcome sheet (shown once per device).
Future<void> showDebtWelcomeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final cs = Theme.of(ctx).colorScheme;
      final ds = MihuuDesignSystem.of(ctx);
      return Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.85,
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ds.cardBorder,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Kenalan dengan Utang & Piutang',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tiga hal penting sebelum kamu mulai mencatat:',
                  style: TextStyle(
                    fontSize: 13,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                const _GuidePoint(
                  icon: LucideIcons.arrowLeftRight,
                  title: 'Utang vs Piutang',
                  description:
                      'Utang adalah uang yang harus kamu bayar. Piutang adalah uangmu yang dipinjam orang lain.',
                ),
                const SizedBox(height: 12),
                const _GuidePoint(
                  icon: LucideIcons.wallet,
                  title: 'Catat Cicilan & Dompet',
                  description:
                      'Pinjaman baru bisa otomatis update saldo dompet. Untuk cicilan lama yang sudah berjalan, matikan opsi saldo dompet.',
                ),
                const SizedBox(height: 12),
                const _GuidePoint(
                  icon: LucideIcons.trendingDown,
                  title: 'Jadwal & Simulator',
                  description:
                      'Pantau jatuh tempo bulanan dan bandingkan strategi lunas tercepat di tab Simulator.',
                ),
                const SizedBox(height: 18),
                MihuuButton(
                  label: 'Mulai Catat',
                  expand: true,
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
                const SizedBox(height: 10),
                Text(
                  'Panduan ini bisa dibuka lagi kapan saja lewat ikon ? di pojok kanan atas.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Interactive Help Center Bottom Sheet opened from the `?` header button.
void showDebtHelpCenterSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _DebtHelpCenterSheet(),
  );
}

enum _HelpSection { scenarios, glossary, wallet }

class _DebtHelpCenterSheet extends StatefulWidget {
  const _DebtHelpCenterSheet();

  @override
  State<_DebtHelpCenterSheet> createState() => _DebtHelpCenterSheetState();
}

class _DebtHelpCenterSheetState extends State<_DebtHelpCenterSheet> {
  _HelpSection _section = _HelpSection.scenarios;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ds.cardBorder,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Panduan Utang & Piutang',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                MihuuChip(
                  label: 'Skenario Populer',
                  selected: _section == _HelpSection.scenarios,
                  onTap: () =>
                      setState(() => _section = _HelpSection.scenarios),
                ),
                MihuuChip(
                  label: 'Kamus Istilah',
                  selected: _section == _HelpSection.glossary,
                  onTap: () => setState(() => _section = _HelpSection.glossary),
                ),
                MihuuChip(
                  label: 'Tips Dompet',
                  selected: _section == _HelpSection.wallet,
                  onTap: () => setState(() => _section = _HelpSection.wallet),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Flexible(
              child: SingleChildScrollView(
                child: switch (_section) {
                  _HelpSection.scenarios => const Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _HelpCard(
                          icon: LucideIcons.creditCard,
                          title: 'Pinjaman / PayLater Baru',
                          body:
                              '1. Aktifkan "Pengaruhi saldo dompet?" agar uang pinjaman masuk ke saldo.\n2. Buka "Detail Cicilan & Biaya", pilih frekuensi Bulanan, tenor, dan skema bunga sesuai aplikasi pinjaman.',
                        ),
                        SizedBox(height: 10),
                        _HelpCard(
                          icon: LucideIcons.history,
                          title: 'Cicilan Lama yang Sudah Berjalan',
                          body:
                              '1. Matikan "Pengaruhi saldo dompet?" saat membuat catatan.\n2. Simpan, lalu buka halaman detail utang dan tekan "Tandai Lunas" pada bulan yang sudah terbayar (saldo dompet tidak ikut terpotong).',
                        ),
                        SizedBox(height: 10),
                        _HelpCard(
                          icon: LucideIcons.users,
                          title: 'Utang / Piutang Santai ke Teman',
                          body:
                              'Cukup isi Nama catatan, pihak terkait, dan Nominal pokok. Lewati bagian "Detail Cicilan & Biaya" karena tidak ada bunga atau tenor.',
                        ),
                      ],
                    ),
                  _HelpSection.glossary => const Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _HelpCard(
                          icon: LucideIcons.banknote,
                          title: 'Nominal Pokok',
                          body:
                              'Jumlah uang asli yang dipinjam atau dipinjamkan sebelum ditambah bunga atau biaya admin.',
                        ),
                        SizedBox(height: 10),
                        _HelpCard(
                          icon: LucideIcons.scissors,
                          title: 'Potong dari pencairan vs Tambah ke tagihan',
                          body:
                              'Potong dari pencairan: biaya admin langsung dikurangi dari uang yang kamu terima (tagihan tetap). Tambah ke tagihan: biaya admin ikut ditagihkan di total cicilan.',
                        ),
                        SizedBox(height: 10),
                        _HelpCard(
                          icon: LucideIcons.percent,
                          title: 'Bunga Persen vs Nominal Flat',
                          body:
                              'Pakai Persen jika aplikasi menampilkan bunga dalam %/bln atau %/thn. Pakai Nominal Flat jika aplikasi langsung menyebut total biaya cicilan dalam Rupiah.',
                        ),
                        SizedBox(height: 10),
                        _HelpCard(
                          icon: LucideIcons.alertCircle,
                          title: 'Denda',
                          body:
                              'Biaya tambahan karena telat bayar pada bulan tertentu. Denda hanya menempel di bulan itu dan tidak mengubah nominal cicilan bulan lain.',
                        ),
                        SizedBox(height: 10),
                        _HelpCard(
                          icon: LucideIcons.snowflake,
                          title: 'Snowball',
                          body:
                              'Melunasi utang dengan sisa nominal terkecil dulu biar cepat selesai dan bikin lebih termotivasi.',
                        ),
                        SizedBox(height: 10),
                        _HelpCard(
                          icon: LucideIcons.trendingDown,
                          title: 'Avalanche',
                          body:
                              'Melunasi utang dengan bunga tertinggi dulu biar total bunga yang kamu bayar paling hemat.',
                        ),
                      ],
                    ),
                  _HelpSection.wallet => const Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _HelpCard(
                          icon: LucideIcons.plusCircle,
                          title: 'Saat Mencatat Utang Baru',
                          body:
                              'Jika toggle ON: saldo dompet bertambah sebesar uang yang cair (Utang) atau berkurang sebesar uang yang kamu pinjamkan (Piutang). Jika OFF: hanya mencatat riwayat tanpa mengubah saldo.',
                        ),
                        SizedBox(height: 10),
                        _HelpCard(
                          icon: LucideIcons.checkCircle2,
                          title: 'Saat Membayar Cicilan',
                          body:
                              'Jika toggle ON: membayar cicilan Utang otomatis mengurangi saldo dompet, menerima Piutang otomatis menambah saldo. Matikan jika kamu hanya ingin menandai histori lama.',
                        ),
                      ],
                    ),
                },
              ),
            ),
            const SizedBox(height: 16),
            MihuuButton(
              label: 'Tutup Panduan',
              expand: true,
              variant: MihuuButtonVariant.soft,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuidePoint extends StatelessWidget {
  const _GuidePoint({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: cs.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 18, color: cs.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(ds.buttonRadius),
        border: Border.all(
          color: ds.cardBorder.withValues(alpha: 0.65),
          width: ds.borderWidth,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: cs.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: cs.onSurfaceVariant,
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
