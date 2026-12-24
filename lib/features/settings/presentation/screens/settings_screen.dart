import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/notification_service.dart';
import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/utils/reality_check.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../security/presentation/providers/app_lock_provider.dart';
import '../../../transactions/presentation/widgets/category_merge_sheet.dart';
import '../providers/demo_mode_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/about_mihuu_easter_egg_card.dart';
import '../widgets/backup_freshness_pill.dart';
import '../widgets/theme_preview_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(appThemeProvider);
    final profile = ref.watch(userProfileProvider);
    final lockState = ref.watch(appLockProvider);
    final demoMode = ref.watch(demoModeProvider);
    final activePreset = themeState.activePreset;
    final customization = themeState.customizationFor(activePreset);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return MihuuThemedScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
        children: [
          const MihuuHeader(
            title: 'Pengaturan',
            subtitle: 'Sesuaikan pengalaman Mihuu',
            padding: EdgeInsets.fromLTRB(4, 14, 4, 14),
          ),
          BackupFreshnessPill(
            lastBackupAt: profile.lastAutoBackupAt,
            onTap: () => context.push('/pengaturan/backup'),
          ),
          const SizedBox(height: 16),
          _SectionLabel('Personalisasi & Pengingat'),
          const SizedBox(height: 10),
          MihuuSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    LucideIcons.feather,
                    color: colorScheme.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mode Tenang (Zen Mode)',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        profile.zenModeEnabled
                            ? 'Hanya tampilkan saldo & tombol catat di Beranda'
                            : 'Tampilkan semua modul & statistik',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                MihuuChip(
                  label: profile.zenModeEnabled ? 'Aktif' : 'Mati',
                  selected: profile.zenModeEnabled,
                  onTap: () => ref
                      .read(userProfileProvider.notifier)
                      .setZenModeEnabled(!profile.zenModeEnabled),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          MihuuSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    LucideIcons.calendarDays,
                    color: colorScheme.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hari Awal Minggu',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        profile.weekStartsOnMonday
                            ? 'Kalender & rapor mulai Senin'
                            : 'Kalender & rapor mulai Minggu',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                MihuuChip(
                  label: profile.weekStartsOnMonday ? 'Senin' : 'Minggu',
                  selected: profile.weekStartsOnMonday,
                  onTap: () => ref
                      .read(userProfileProvider.notifier)
                      .setWeekStartsOnMonday(!profile.weekStartsOnMonday),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          MihuuSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    LucideIcons.flaskConical,
                    color: colorScheme.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mode Pamer / Latihan',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        demoMode
                            ? 'Aktif • Menampilkan data contoh aman di Beranda'
                            : 'Coba fitur atau pamer app tanpa saldo asli',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                MihuuChip(
                  label: demoMode ? 'Aktif' : 'Mati',
                  selected: demoMode,
                  onTap: () {
                    final next = !demoMode;
                    ref.read(demoModeProvider.notifier).setEnabled(next);
                    showMihuuToast(
                      context,
                      next
                          ? 'Mode Pamer aktif! Saldo aslimu aman tersembunyi.'
                          : 'Kembali ke data catatan aslimu.',
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.layoutDashboard,
            title: 'Tata Letak Beranda Modular',
            subtitle: 'Urutkan, sembunyikan kartu & pilih pintasan sematan',
            onTap: () => context.push('/pengaturan/beranda'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.panelBottom,
            title: 'Kustomisasi Navbar Bawah',
            subtitle:
                '${profile.bottomNavItemIds.length} tab aktif • Pilih 3–6 menu & atur urutan',
            onTap: () => context.push('/pengaturan/navbar'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.hand,
            title: 'Contekan Gestur',
            subtitle: 'Daftar pintasan cepat: tahan +, swipe, goyang HP & elus kucing',
            onTap: () => context.push('/pengaturan/gestur'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.tags,
            title: 'Kelola Kategori',
            subtitle: 'Tambah, ubah ikon, warna, dan deskripsi kategori',
            onTap: () => context.push('/kategori'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.merge,
            title: 'Gabung Kategori Aman',
            subtitle: 'Satukan kategori mirip tanpa kehilangan riwayat transaksi',
            onTap: () => showCategoryMergeSheet(context),
          ),
          const SizedBox(height: 8),
          MihuuSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    LucideIcons.arrowUpDown,
                    color: colorScheme.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Urutan Kategori Adaptif',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        profile.adaptiveCategorySort
                            ? 'Paling sering dipakai 30 hari terakhir di depan'
                            : 'Urutan manual tetap',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                MihuuChip(
                  label: profile.adaptiveCategorySort ? 'Otomatis' : 'Manual',
                  selected: profile.adaptiveCategorySort,
                  onTap: () => ref
                      .read(userProfileProvider.notifier)
                      .setAdaptiveCategorySort(!profile.adaptiveCategorySort),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.inbox,
            title: 'Antrean Draf Cepat (Quick Inbox)',
            subtitle: 'Catat kilat di kasir & rapikan sekaligus nanti',
            onTap: () => context.push('/antrean'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.user,
            title: 'Nama Panggilan',
            subtitle: profile.nickname.isEmpty
                ? 'Atur sapaan hangat di Beranda'
                : 'Dipanggil "${profile.nickname}"',
            onTap: () => _showNicknameDialog(context, ref, profile.nickname),
          ),
          const SizedBox(height: 8),
          _ReminderCard(profile: profile),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.shieldCheck,
            title: 'Cek Izin & Notifikasi',
            subtitle:
                'Pastikan pengingat, kamera, biometrik & baterai tidak memblokir Mihuu',
            onTap: () => context.push('/pengaturan/cek-izin'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.coffee,
            title: 'Konverter Nilai Barang (Reality Check)',
            subtitle: profile.realityCheckEnabled
                ? '1 ${profile.realityCheckLabel} = ${CurrencyFormatter.format(profile.realityCheckUnitPrice)}'
                : 'Nonaktif — ketuk untuk mengatur',
            onTap: () => _showRealityCheckSheet(context, ref, profile),
          ),
          const SizedBox(height: 8),
          MihuuSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    profile.soundEffectsEnabled
                        ? LucideIcons.volume2
                        : LucideIcons.volumeX,
                    color: colorScheme.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Efek Suara Imut & Haptic',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        profile.soundEffectsEnabled
                            ? 'Cling koin, meong celengan & getaran halus aktif'
                            : 'Senyap (Mute)',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                MihuuChip(
                  label: profile.soundEffectsEnabled ? 'Aktif' : 'Mute',
                  selected: profile.soundEffectsEnabled,
                  onTap: () async {
                    final next = !profile.soundEffectsEnabled;
                    await ref
                        .read(userProfileProvider.notifier)
                        .setSoundEffectsEnabled(next);
                    if (next) {
                      await ref
                          .read(soundEffectsServiceProvider)
                          .playCoinCling(enabled: true);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          MihuuSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    LucideIcons.smartphone,
                    color: colorScheme.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Goyang HP untuk Sensor Saldo',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        profile.shakeToHideEnabled
                            ? 'Goyang HP sedikit untuk menyembunyikan semua nominal'
                            : 'Nonaktif',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                MihuuChip(
                  label: profile.shakeToHideEnabled ? 'Aktif' : 'Mati',
                  selected: profile.shakeToHideEnabled,
                  onTap: () => ref
                      .read(userProfileProvider.notifier)
                      .setShakeToHideEnabled(!profile.shakeToHideEnabled),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          MihuuSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    profile.compactDensity
                        ? LucideIcons.alignJustify
                        : LucideIcons.layoutList,
                    color: colorScheme.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kepadatan Daftar Transaksi',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        profile.compactDensity
                            ? 'Compact — baris ringkas padat informasi'
                            : 'Cozy — kartu lega yang imut',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                MihuuChip(
                  label: profile.compactDensity ? 'Compact' : 'Cozy',
                  selected: profile.compactDensity,
                  onTap: () => ref
                      .read(userProfileProvider.notifier)
                      .setCompactDensity(!profile.compactDensity),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel('Tampilan & Tema'),
          const SizedBox(height: 10),
          ThemePreviewCard(
            preset: activePreset,
            customization: customization,
            isActive: true,
            isSelected: true,
            isLarge: true,
            onTap: () => context.push('/pengaturan/tema'),
          ),
          const SizedBox(height: 12),
          MihuuSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activePreset.displayName,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        customization.isEmpty
                            ? 'Font ${themeState.fontFamily.displayName} • ${themeState.showNavLabels ? 'Label navbar aktif' : 'Navbar ikon saja'}'
                            : 'Warna kustom • Font ${themeState.fontFamily.displayName}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                MihuuButton(
                  label: 'Atur Tema',
                  icon: LucideIcons.palette,
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  onPressed: () => context.push('/pengaturan/tema'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.cat,
            title: 'Ikon Aplikasi (Dynamic Icon)',
            subtitle: 'Pilih wajah kucing Mihuu di layar utama HP',
            onTap: () => context.push('/pengaturan/ikon'),
          ),
          const SizedBox(height: 20),
          _SectionLabel('Fitur Pintar'),
          const SizedBox(height: 10),
          _SettingsActionTile(
            icon: LucideIcons.creditCard,
            title: 'Kartu & Dompet',
            subtitle: 'Atur Cash, Tabungan, Bank, dan E-Wallet',
            onTap: () => context.push('/kartu'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.piggyBank,
            title: 'Celengan Target',
            subtitle: 'Wishlist tabungan dengan progres persentase',
            onTap: () => context.push('/tabungan'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.repeat,
            title: 'Transaksi Berulang',
            subtitle: 'Gaji, kos, kuota, dan langganan rutin',
            onTap: () => context.push('/berulang'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.zap,
            title: 'Template Favorit (1 Ketuk)',
            subtitle: 'Pintasan Parkir 2rb, Kopi 20rb, Bensin 30rb',
            onTap: () => context.push('/template'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.trophy,
            title: 'Streak & Lencana Hemat',
            subtitle: 'Lihat konsistensi & koleksi badge imutmu',
            onTap: () => context.push('/lencana'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.gift,
            title: 'Kupon Hadiah',
            subtitle: 'Klaim kupon spesial dari streak & target hemat',
            onTap: () => context.push('/kupon'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.hourglass,
            title: 'Tahan Beli Dulu',
            subtitle: 'Timer 24/72 jam untuk rem belanja impulsif',
            onTap: () => context.push('/tahan-beli'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.sparkles,
            title: 'Mihuu Wrapped & Kartu Rekap',
            subtitle: 'Rekap pastel yang bisa disimpan PNG / dibagikan',
            onTap: () => context.push('/wrapped'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.heart,
            title: 'Mode Tabungan Kencan (Date Jar)',
            subtitle: 'Celengan kegiatan bersama & hitung mundur hari spesial',
            onTap: () => context.push('/date-jar'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.shieldCheck,
            title: 'Garansi & Masa Pakai Barang',
            subtitle: 'Simpan struk garansi & pengingat restock otomatis',
            onTap: () => context.push('/garansi'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.coins,
            title: 'Mihuu Coin Flip & Roda Jajan',
            subtitle: 'Bantu putuskan beli atau tahan sesuai Safe-to-Spend',
            onTap: () => context.push('/coin-flip'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.partyPopper,
            title: 'Banner Tanggal Spesial',
            subtitle: 'Ulang tahun, anniversary, wisuda & pesan khusus',
            onTap: () => context.push('/tanggal-spesial'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.lock,
            title: 'Kapsul Waktu Keuangan',
            subtitle: 'Pesan & target terkunci 3, 6, atau 12 bulan',
            onTap: () => context.push('/kapsul-waktu'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.star,
            title: 'Pembelian Paling Worth It',
            subtitle: 'Beri bintang pada 1–3 transaksi terbaik bulan ini',
            onTap: () => context.push('/worth-it'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.radar,
            title: 'Radar Free Trial & Langganan',
            subtitle: 'Total biaya tahunan & pengingat H-2 free trial',
            onTap: () => context.push('/langganan'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.scale,
            title: 'Rekonsiliasi Saldo Cepat',
            subtitle: 'Cek selisih dompet asli & catat penyesuaian 1 ketuk',
            onTap: () => context.push('/cek-selisih'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.calculator,
            title: 'Kalkulator Cek Promo & Harga Satuan',
            subtitle: 'Bandingkan diskon bertumpuk & harga per gram/ml',
            onTap: () => context.push('/kalkulator-promo'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.tag,
            title: 'Buku Catatan Harga',
            subtitle: 'Riwayat harga barang rutin & toko termurah',
            onTap: () => context.push('/buku-harga'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.shoppingCart,
            title: 'Daftar Belanja Otomatis',
            subtitle: 'Checklist belanja yang langsung jadi 1 transaksi',
            onTap: () => context.push('/daftar-belanja'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.banknote,
            title: 'Penghitung Uang Fisik',
            subtitle: 'Hitung per pecahan & sinkronkan ke dompet Tunai',
            onTap: () => context.push('/hitung-uang'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.users,
            title: 'Pelacak Arisan & Iuran Grup',
            subtitle: 'Pantau progres setoran bulanan & status giliran',
            onTap: () => context.push('/arisan'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.vault,
            title: 'Brankas Rekening & VA Favorit',
            subtitle: 'Simpan nomor penting offline dengan salin 1 ketuk',
            onTap: () => context.push('/brankas'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.sparkles,
            title: 'Cerita Sambutan Mihuu',
            subtitle: 'Putar ulang intro & atur ulang tanggal gajian',
            onTap: () => context.push('/welcome-story'),
          ),
          const SizedBox(height: 20),
          _SectionLabel('Kenyamanan & Hemat Baterai'),
          const SizedBox(height: 10),
          MihuuSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Skala Ukuran Huruf Nominal',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Buat angka saldo makin jelas dibaca di Beranda',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    MihuuChip(
                      label: 'Normal',
                      selected: profile.amountFontScale < 1.1,
                      onTap: () => ref
                          .read(userProfileProvider.notifier)
                          .setAmountFontScale(1.0),
                    ),
                    MihuuChip(
                      label: 'Besar',
                      selected: profile.amountFontScale >= 1.1 &&
                          profile.amountFontScale < 1.25,
                      onTap: () => ref
                          .read(userProfileProvider.notifier)
                          .setAmountFontScale(1.15),
                    ),
                    MihuuChip(
                      label: 'Ekstra',
                      selected: profile.amountFontScale >= 1.25,
                      onTap: () => ref
                          .read(userProfileProvider.notifier)
                          .setAmountFontScale(1.3),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          MihuuSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gaya Penulisan Nominal',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Pilih tampilan angka di daftar transaksi padat',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final style in AmountDisplayStyle.values)
                      MihuuChip(
                        label: '${style.label} (${style.example})',
                        selected: profile.amountDisplayStyle == style,
                        onTap: () => ref
                            .read(userProfileProvider.notifier)
                            .setAmountDisplayStyle(style),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          MihuuSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    LucideIcons.batteryCharging,
                    color: colorScheme.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kurangi Animasi (Hemat Baterai)',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        profile.reduceMotion
                            ? 'Aktif — transisi lebih ringan & hemat daya'
                            : 'Normal — animasi penuh',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                MihuuChip(
                  label: profile.reduceMotion ? 'Aktif' : 'Normal',
                  selected: profile.reduceMotion,
                  onTap: () => ref
                      .read(userProfileProvider.notifier)
                      .setReduceMotion(reduceMotion: !profile.reduceMotion),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          MihuuSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  LucideIcons.sun,
                  size: 18,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mode Kontras Luar Ruangan',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        profile.outdoorContrastMode
                            ? 'Aktif — pola arsiran pada grafik & progress bar'
                            : 'Normal — tampilan lembut standar',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                MihuuChip(
                  label: profile.outdoorContrastMode ? 'Aktif' : 'Mati',
                  selected: profile.outdoorContrastMode,
                  onTap: () => ref
                      .read(userProfileProvider.notifier)
                      .setOutdoorContrastMode(!profile.outdoorContrastMode),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel('Keamanan & Data'),
          const SizedBox(height: 10),
          _SettingsActionTile(
            icon: lockState.isEnabled
                ? LucideIcons.shieldCheck
                : LucideIcons.lock,
            title: 'Kunci Privasi (PIN / Sidik Jari)',
            subtitle: lockState.isEnabled
                ? 'Aktif melindungi catatanmu'
                : 'Belum aktif — ketuk untuk mengatur',
            onTap: () => context.push('/pengaturan/privasi'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.database,
            title: 'Backup & Restore Lokal',
            subtitle: 'Auto-backup JSON berkala, rotasi 3 versi & ekspor CSV',
            onTap: () => context.push('/pengaturan/backup'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.hardDrive,
            title: 'Manajer Penyimpanan Lokal',
            subtitle: 'Cek ukuran database & bersihkan foto struk lama',
            onTap: () => context.push('/penyimpanan'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.fileInput,
            title: 'Impor Mutasi CSV / PDF (Offline)',
            subtitle: 'Pindai ekspor bank & e-wallet jadi draf transaksi',
            onTap: () => context.push('/impor-mutasi'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.store,
            title: 'Top Merchant (Leaderboard)',
            subtitle: 'Tempat paling sering jajan bulan & tahun ini',
            onTap: () => context.push('/top-merchant'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.trash2,
            title: 'Tong Sampah 30 Hari',
            subtitle: 'Pulihkan transaksi yang baru saja terhapus',
            onTap: () => context.push('/sampah'),
          ),
          const SizedBox(height: 8),
          _SettingsActionTile(
            icon: LucideIcons.bug,
            title: 'Log Error & Diagnostik',
            subtitle: 'Bagikan catatan teknis saat ada kendala',
            onTap: () => context.push('/pengaturan/log-error'),
          ),
          const SizedBox(height: 20),
          _SectionLabel('Tentang Mihuu'),
          const SizedBox(height: 10),
          AboutMihuuEasterEggCard(nickname: profile.nickname),
        ],
      ),
    );
  }

  Future<void> _showRealityCheckSheet(
    BuildContext context,
    WidgetRef ref,
    UserProfileState profile,
  ) {
    final labelCtrl = TextEditingController(text: profile.realityCheckLabel);
    final priceCtrl =
        TextEditingController(text: profile.realityCheckUnitPrice.toString());
    var enabled = profile.realityCheckEnabled;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final ds = MihuuDesignSystem.of(sheetContext);
            final bottom = MediaQuery.viewInsetsOf(sheetContext).bottom;
            return Container(
              decoration: BoxDecoration(
                color: ds.cardBackground,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Reality Check',
                            style: Theme.of(sheetContext)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        MihuuChip(
                          label: enabled ? 'Aktif' : 'Mati',
                          selected: enabled,
                          onTap: () => setSheetState(() => enabled = !enabled),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: RealityCheckHelper.presets.map((p) {
                        return MihuuChip(
                          label: p.label,
                          selected: labelCtrl.text == p.label,
                          onTap: () => setSheetState(() {
                            labelCtrl.text = p.label;
                            priceCtrl.text = p.price.toString();
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    MihuuTextField(
                      controller: labelCtrl,
                      label: 'Satuan favorit',
                      hint: 'Mis. gelas es kopi',
                    ),
                    const SizedBox(height: 10),
                    MihuuTextField(
                      controller: priceCtrl,
                      label: 'Harga 1 satuan (Rp)',
                      hint: '20000',
                      textCapitalization: TextCapitalization.none,
                    ),
                    const SizedBox(height: 16),
                    MihuuButton(
                      label: 'Simpan Pengaturan',
                      icon: LucideIcons.check,
                      expand: true,
                      onPressed: () async {
                        final price = int.tryParse(
                          priceCtrl.text.replaceAll(RegExp(r'\D'), ''),
                        );
                        await ref
                            .read(userProfileProvider.notifier)
                            .setRealityCheck(
                              enabled: enabled,
                              label: labelCtrl.text,
                              unitPrice: price,
                            );
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showNicknameDialog(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) {
    final controller = TextEditingController(text: current);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final ds = MihuuDesignSystem.of(sheetContext);
        final bottom = MediaQuery.viewInsetsOf(sheetContext).bottom;
        return Container(
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Nama Panggilan',
                style: Theme.of(sheetContext)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              MihuuTextField(
                controller: controller,
                label: 'Mau dipanggil apa di Beranda?',
                hint: 'Mis. Sayang, Alya, Bestie',
              ),
              const SizedBox(height: 16),
              MihuuButton(
                label: 'Simpan Panggilan',
                icon: LucideIcons.check,
                expand: true,
                onPressed: () async {
                  await ref
                      .read(userProfileProvider.notifier)
                      .setNickname(controller.text);
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}

class _SettingsActionTile extends StatelessWidget {
  const _SettingsActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.985,
      child: MihuuSurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(ds.buttonRadius * 0.8),
              ),
              child: Icon(icon, color: colorScheme.primary, size: 19),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderCard extends ConsumerWidget {
  const _ReminderCard({required this.profile});
  final UserProfileState profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final timeStr =
        '${profile.reminderHour.toString().padLeft(2, '0')}:${profile.reminderMinute.toString().padLeft(2, '0')}';

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  profile.reminderEnabled
                      ? LucideIcons.bellRing
                      : LucideIcons.bell,
                  color: theme.colorScheme.primary,
                  size: 19,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pengingat Harian Lucu',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      profile.reminderEnabled
                          ? 'Aktif setiap jam $timeStr'
                          : 'Nonaktif — biar nggak lupa catat jajan',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              MihuuChip(
                label: profile.reminderEnabled ? 'Aktif' : 'Mati',
                selected: profile.reminderEnabled,
                onTap: () async {
                  final next = !profile.reminderEnabled;
                  await ref
                      .read(userProfileProvider.notifier)
                      .setReminder(enabled: next);
                  final notif = ref.read(notificationServiceProvider);
                  if (next) {
                    await notif.scheduleDailyReminder(
                      hour: profile.reminderHour,
                      minute: profile.reminderMinute,
                      nickname: profile.nickname,
                    );
                  } else {
                    await notif.cancelDailyReminder();
                  }
                },
              ),
            ],
          ),
          if (profile.reminderEnabled) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                MihuuChip(
                  label: '20:00',
                  selected: profile.reminderHour == 20,
                  onTap: () async {
                    await ref
                        .read(userProfileProvider.notifier)
                        .setReminder(enabled: true, hour: 20, minute: 0);
                    await ref
                        .read(notificationServiceProvider)
                        .scheduleDailyReminder(
                          hour: 20,
                          minute: 0,
                          nickname: profile.nickname,
                        );
                  },
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: '21:00',
                  selected: profile.reminderHour == 21,
                  onTap: () async {
                    await ref
                        .read(userProfileProvider.notifier)
                        .setReminder(enabled: true, hour: 21, minute: 0);
                    await ref
                        .read(notificationServiceProvider)
                        .scheduleDailyReminder(
                          hour: 21,
                          minute: 0,
                          nickname: profile.nickname,
                        );
                  },
                ),
                const Spacer(),
                MihuuButton(
                  label: 'Tes',
                  variant: MihuuButtonVariant.soft,
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  onPressed: () async {
                    await ref
                        .read(notificationServiceProvider)
                        .showTestNotification(nickname: profile.nickname);
                    if (context.mounted) {
                      showMihuuToast(context, 'Notifikasi tes dikirim!');
                    }
                  },
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
