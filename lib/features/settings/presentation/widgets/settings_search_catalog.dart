import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class SettingsSearchEntry {
  const SettingsSearchEntry({
    required this.title,
    required this.category,
    required this.route,
    required this.icon,
    required this.keywords,
  });

  final String title;
  final String category;
  final String route;
  final IconData icon;
  final List<String> keywords;
}

/// Search index for quick jump from the main Settings screen without cluttering
/// the root list with dozens of tiles.
const List<SettingsSearchEntry> kSettingsSearchIndex = [
  // Profil & Umum
  SettingsSearchEntry(
    title: 'Nama Panggilan',
    category: 'Profil & Umum',
    route: '/pengaturan/umum',
    icon: LucideIcons.user,
    keywords: ['nama', 'panggilan', 'sapaan', 'profil', 'nickname'],
  ),
  SettingsSearchEntry(
    title: 'Mode Tenang (Zen Mode)',
    category: 'Profil & Umum',
    route: '/pengaturan/umum',
    icon: LucideIcons.feather,
    keywords: ['zen', 'tenang', 'fokus', 'minimal'],
  ),
  SettingsSearchEntry(
    title: 'Hari Awal Minggu',
    category: 'Profil & Umum',
    route: '/pengaturan/umum',
    icon: LucideIcons.calendarDays,
    keywords: ['senin', 'minggu', 'kalender', 'awal minggu'],
  ),
  SettingsSearchEntry(
    title: 'Mode Pamer / Latihan',
    category: 'Profil & Umum',
    route: '/pengaturan/umum',
    icon: LucideIcons.flaskConical,
    keywords: ['demo', 'pamer', 'latihan', 'contoh'],
  ),
  SettingsSearchEntry(
    title: 'Reality Check (Nilai Barang)',
    category: 'Profil & Umum',
    route: '/pengaturan/umum',
    icon: LucideIcons.coffee,
    keywords: ['reality', 'kopi', 'konverter', 'nilai barang'],
  ),
  SettingsSearchEntry(
    title: 'Efek Suara & Haptic',
    category: 'Profil & Umum',
    route: '/pengaturan/umum',
    icon: LucideIcons.volume2,
    keywords: ['suara', 'audio', 'mute', 'haptic', 'getar', 'cling'],
  ),
  SettingsSearchEntry(
    title: 'Goyang HP untuk Sensor Saldo',
    category: 'Profil & Umum',
    route: '/pengaturan/umum',
    icon: LucideIcons.smartphone,
    keywords: ['goyang', 'shake', 'sensor', 'sembunyikan', 'saldo'],
  ),

  // Tampilan & Tata Letak
  SettingsSearchEntry(
    title: 'Studio Tema',
    category: 'Tampilan & Tata Letak',
    route: '/pengaturan/tema',
    icon: LucideIcons.palette,
    keywords: ['tema', 'warna', 'font', 'dark', 'gelap', 'pastel'],
  ),
  SettingsSearchEntry(
    title: 'Ikon Aplikasi (Dynamic Icon)',
    category: 'Tampilan & Tata Letak',
    route: '/pengaturan/ikon',
    icon: LucideIcons.cat,
    keywords: ['ikon', 'icon', 'kucing', 'launcher'],
  ),
  SettingsSearchEntry(
    title: 'Tata Letak Beranda Modular',
    category: 'Tampilan & Tata Letak',
    route: '/pengaturan/beranda',
    icon: LucideIcons.layoutDashboard,
    keywords: ['beranda', 'modular', 'urutkan', 'kartu', 'pin'],
  ),
  SettingsSearchEntry(
    title: 'Kustomisasi Navbar Bawah',
    category: 'Tampilan & Tata Letak',
    route: '/pengaturan/navbar',
    icon: LucideIcons.panelBottom,
    keywords: ['navbar', 'menu bawah', 'tab', 'navigasi'],
  ),
  SettingsSearchEntry(
    title: 'Kepadatan Daftar Transaksi',
    category: 'Tampilan & Tata Letak',
    route: '/pengaturan/tampilan',
    icon: LucideIcons.layoutList,
    keywords: ['compact', 'cozy', 'kepadatan', 'rapat', 'lega'],
  ),

  // Aksesibilitas & Kenyamanan
  SettingsSearchEntry(
    title: 'Skala Ukuran Huruf Nominal',
    category: 'Aksesibilitas & Kenyamanan',
    route: '/pengaturan/kenyamanan',
    icon: LucideIcons.type,
    keywords: ['huruf', 'font', 'besar', 'skala', 'nominal'],
  ),
  SettingsSearchEntry(
    title: 'Gaya Penulisan Nominal',
    category: 'Aksesibilitas & Kenyamanan',
    route: '/pengaturan/kenyamanan',
    icon: LucideIcons.hash,
    keywords: ['rupiah', 'gaya', 'penulisan', 'format', 'nominal'],
  ),
  SettingsSearchEntry(
    title: 'Kurangi Animasi (Hemat Baterai)',
    category: 'Aksesibilitas & Kenyamanan',
    route: '/pengaturan/kenyamanan',
    icon: LucideIcons.batteryCharging,
    keywords: ['animasi', 'baterai', 'hemat', 'reduce motion'],
  ),
  SettingsSearchEntry(
    title: 'Mode Kontras Luar Ruangan',
    category: 'Aksesibilitas & Kenyamanan',
    route: '/pengaturan/kenyamanan',
    icon: LucideIcons.sun,
    keywords: ['kontras', 'outdoor', 'silau', 'luar ruangan'],
  ),

  // Pengingat & Notifikasi
  SettingsSearchEntry(
    title: 'Pengingat Harian Lucu',
    category: 'Pengingat & Notifikasi',
    route: '/pengaturan/pengingat',
    icon: LucideIcons.bellRing,
    keywords: ['pengingat', 'notifikasi', 'jam', 'reminder'],
  ),
  SettingsSearchEntry(
    title: 'Cek Izin & Notifikasi',
    category: 'Pengingat & Notifikasi',
    route: '/pengaturan/cek-izin',
    icon: LucideIcons.shieldCheck,
    keywords: ['izin', 'permission', 'baterai', 'kamera', 'notifikasi'],
  ),

  // Kategori & Data
  SettingsSearchEntry(
    title: 'Kelola Kategori',
    category: 'Kategori & Data Transaksi',
    route: '/kategori',
    icon: LucideIcons.tags,
    keywords: ['kategori', 'tambah', 'ikon', 'warna'],
  ),
  SettingsSearchEntry(
    title: 'Gabung Kategori Aman',
    category: 'Kategori & Data Transaksi',
    route: '/pengaturan/kategori-data',
    icon: LucideIcons.merge,
    keywords: ['gabung', 'merge', 'kategori'],
  ),
  SettingsSearchEntry(
    title: 'Urutan Kategori Adaptif',
    category: 'Kategori & Data Transaksi',
    route: '/pengaturan/kategori-data',
    icon: LucideIcons.arrowUpDown,
    keywords: ['urutan', 'adaptif', 'otomatis', 'kategori'],
  ),
  SettingsSearchEntry(
    title: 'Impor Mutasi CSV / PDF',
    category: 'Kategori & Data Transaksi',
    route: '/impor-mutasi',
    icon: LucideIcons.fileInput,
    keywords: ['impor', 'mutasi', 'csv', 'pdf', 'bank'],
  ),
  SettingsSearchEntry(
    title: 'Tong Sampah 30 Hari',
    category: 'Kategori & Data Transaksi',
    route: '/sampah',
    icon: LucideIcons.trash2,
    keywords: ['sampah', 'trash', 'hapus', 'pulihkan'],
  ),

  // Keamanan, Backup & Sistem
  SettingsSearchEntry(
    title: 'Kunci Privasi (PIN / Sidik Jari)',
    category: 'Keamanan & Sistem',
    route: '/pengaturan/privasi',
    icon: LucideIcons.lock,
    keywords: ['pin', 'privasi', 'sidik jari', 'biometrik', 'kunci'],
  ),
  SettingsSearchEntry(
    title: 'Backup & Restore Lokal',
    category: 'Keamanan & Sistem',
    route: '/pengaturan/backup',
    icon: LucideIcons.database,
    keywords: ['backup', 'restore', 'json', 'csv', 'cadangan'],
  ),
  SettingsSearchEntry(
    title: 'Manajer Penyimpanan Lokal',
    category: 'Keamanan & Sistem',
    route: '/penyimpanan',
    icon: LucideIcons.hardDrive,
    keywords: ['penyimpanan', 'storage', 'foto', 'struk', 'bersihkan'],
  ),
  SettingsSearchEntry(
    title: 'Log Error & Diagnostik',
    category: 'Keamanan & Sistem',
    route: '/pengaturan/log-error',
    icon: LucideIcons.bug,
    keywords: ['log', 'error', 'bug', 'diagnostik'],
  ),

  // Bantuan & Tentang
  SettingsSearchEntry(
    title: 'Contekan Gestur',
    category: 'Bantuan & Tentang',
    route: '/pengaturan/gestur',
    icon: LucideIcons.hand,
    keywords: ['gestur', 'pintasan', 'swipe', 'tahan'],
  ),
  SettingsSearchEntry(
    title: 'Cerita Sambutan Mihuu',
    category: 'Bantuan & Tentang',
    route: '/welcome-story',
    icon: LucideIcons.sparkles,
    keywords: ['sambutan', 'intro', 'onboarding', 'gajian'],
  ),
  SettingsSearchEntry(
    title: 'Tentang Mihuu',
    category: 'Bantuan & Tentang',
    route: '/pengaturan/tentang',
    icon: LucideIcons.info,
    keywords: ['tentang', 'versi', 'about', 'easter egg'],
  ),
  SettingsSearchEntry(
    title: 'Semua Fitur & Alat Mihuu',
    category: 'Hub Fitur',
    route: '/fitur',
    icon: LucideIcons.layoutGrid,
    keywords: [
      'fitur',
      'alat',
      'kartu',
      'celengan',
      'tabungan',
      'arisan',
      'brankas',
      'promo',
      'harga',
      'belanja',
      'langganan',
      'wrapped',
      'lencana',
      'kupon',
      'coin flip',
      'date jar',
      'garansi',
      'kapsul',
      'worth it',
      'merchant',
      'antrean',
    ],
  ),
];
