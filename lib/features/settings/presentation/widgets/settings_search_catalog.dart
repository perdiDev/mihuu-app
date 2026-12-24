import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class SettingsSearchEntry {
  const SettingsSearchEntry({
    required this.title,
    required this.category,
    this.titleEn,
    this.categoryEn,
    required this.route,
    required this.icon,
    required this.keywords,
  });

  final String title;
  final String category;
  final String? titleEn;
  final String? categoryEn;
  final String route;
  final IconData icon;
  final List<String> keywords;

  String displayTitle(bool isEn) => isEn ? (titleEn ?? title) : title;
  String displayCategory(bool isEn) =>
      isEn ? (categoryEn ?? category) : category;
}

/// Search index for quick jump from the main Settings screen without cluttering
/// the root list with dozens of tiles.
const List<SettingsSearchEntry> kSettingsSearchIndex = [
  // Profil & Umum
  SettingsSearchEntry(
    title: 'Nama Panggilan',
    category: 'Profil & Umum',
    titleEn: 'Nickname',
    categoryEn: 'Profile & General',
    route: '/pengaturan/umum',
    icon: LucideIcons.user,
    keywords: ['nama', 'panggilan', 'sapaan', 'profil', 'nickname'],
  ),
  SettingsSearchEntry(
    title: 'Bahasa / Language',
    category: 'Profil & Umum',
    titleEn: 'Language',
    categoryEn: 'Profile & General',
    route: '/pengaturan/umum',
    icon: LucideIcons.languages,
    keywords: ['bahasa', 'language', 'indonesia', 'inggris', 'english', 'locale'],
  ),
  SettingsSearchEntry(
    title: 'Mode Tenang (Zen Mode)',
    category: 'Profil & Umum',
    titleEn: 'Zen Mode',
    categoryEn: 'Profile & General',
    route: '/pengaturan/umum',
    icon: LucideIcons.feather,
    keywords: ['zen', 'tenang', 'fokus', 'minimal'],
  ),
  SettingsSearchEntry(
    title: 'Hari Awal Minggu',
    category: 'Profil & Umum',
    titleEn: 'First Day of Week',
    categoryEn: 'Profile & General',
    route: '/pengaturan/umum',
    icon: LucideIcons.calendarDays,
    keywords: ['senin', 'minggu', 'kalender', 'awal minggu', 'week'],
  ),
  SettingsSearchEntry(
    title: 'Mode Pamer / Latihan',
    category: 'Profil & Umum',
    titleEn: 'Demo / Practice Mode',
    categoryEn: 'Profile & General',
    route: '/pengaturan/umum',
    icon: LucideIcons.flaskConical,
    keywords: ['demo', 'pamer', 'latihan', 'contoh'],
  ),
  SettingsSearchEntry(
    title: 'Reality Check (Nilai Barang)',
    category: 'Profil & Umum',
    titleEn: 'Reality Check (Item Value)',
    categoryEn: 'Profile & General',
    route: '/pengaturan/umum',
    icon: LucideIcons.coffee,
    keywords: ['reality', 'kopi', 'konverter', 'nilai barang', 'coffee'],
  ),
  SettingsSearchEntry(
    title: 'Efek Suara & Haptic',
    category: 'Profil & Umum',
    titleEn: 'Sound Effects & Haptics',
    categoryEn: 'Profile & General',
    route: '/pengaturan/umum',
    icon: LucideIcons.volume2,
    keywords: ['suara', 'audio', 'mute', 'haptic', 'getar', 'sound'],
  ),
  SettingsSearchEntry(
    title: 'Goyang HP untuk Sensor Saldo',
    category: 'Profil & Umum',
    titleEn: 'Shake Phone to Hide Balance',
    categoryEn: 'Profile & General',
    route: '/pengaturan/umum',
    icon: LucideIcons.smartphone,
    keywords: ['goyang', 'shake', 'sensor', 'sembunyikan', 'saldo', 'privacy'],
  ),

  // Tampilan & Tata Letak
  SettingsSearchEntry(
    title: 'Studio Tema',
    category: 'Tampilan & Tata Letak',
    titleEn: 'Theme Studio',
    categoryEn: 'Appearance & Layout',
    route: '/pengaturan/tema',
    icon: LucideIcons.palette,
    keywords: ['tema', 'warna', 'font', 'dark', 'gelap', 'pastel', 'theme'],
  ),
  SettingsSearchEntry(
    title: 'Ikon Aplikasi (Dynamic Icon)',
    category: 'Tampilan & Tata Letak',
    titleEn: 'App Icon (Dynamic Icon)',
    categoryEn: 'Appearance & Layout',
    route: '/pengaturan/ikon',
    icon: LucideIcons.cat,
    keywords: ['ikon', 'icon', 'kucing', 'launcher'],
  ),
  SettingsSearchEntry(
    title: 'Tata Letak Beranda Modular',
    category: 'Tampilan & Tata Letak',
    titleEn: 'Modular Home Layout',
    categoryEn: 'Appearance & Layout',
    route: '/pengaturan/beranda',
    icon: LucideIcons.layoutDashboard,
    keywords: ['beranda', 'modular', 'urutkan', 'kartu', 'pin', 'layout'],
  ),
  SettingsSearchEntry(
    title: 'Kustomisasi Navbar Bawah',
    category: 'Tampilan & Tata Letak',
    titleEn: 'Customize Bottom Navbar',
    categoryEn: 'Appearance & Layout',
    route: '/pengaturan/navbar',
    icon: LucideIcons.panelBottom,
    keywords: ['navbar', 'menu bawah', 'tab', 'navigasi'],
  ),
  SettingsSearchEntry(
    title: 'Kepadatan Daftar Transaksi',
    category: 'Tampilan & Tata Letak',
    titleEn: 'Transaction List Density',
    categoryEn: 'Appearance & Layout',
    route: '/pengaturan/tampilan',
    icon: LucideIcons.layoutList,
    keywords: ['compact', 'cozy', 'kepadatan', 'rapat', 'lega', 'density'],
  ),

  // Aksesibilitas & Kenyamanan
  SettingsSearchEntry(
    title: 'Skala Ukuran Huruf Nominal',
    category: 'Aksesibilitas & Kenyamanan',
    titleEn: 'Amount Font Scale',
    categoryEn: 'Accessibility & Comfort',
    route: '/pengaturan/kenyamanan',
    icon: LucideIcons.type,
    keywords: ['huruf', 'font', 'besar', 'skala', 'nominal', 'scale'],
  ),
  SettingsSearchEntry(
    title: 'Gaya Penulisan Nominal',
    category: 'Aksesibilitas & Kenyamanan',
    titleEn: 'Amount Display Style',
    categoryEn: 'Accessibility & Comfort',
    route: '/pengaturan/kenyamanan',
    icon: LucideIcons.hash,
    keywords: ['rupiah', 'gaya', 'penulisan', 'format', 'nominal'],
  ),
  SettingsSearchEntry(
    title: 'Kurangi Animasi (Hemat Baterai)',
    category: 'Aksesibilitas & Kenyamanan',
    titleEn: 'Reduce Motion (Battery Saver)',
    categoryEn: 'Accessibility & Comfort',
    route: '/pengaturan/kenyamanan',
    icon: LucideIcons.batteryCharging,
    keywords: ['animasi', 'baterai', 'hemat', 'reduce motion'],
  ),
  SettingsSearchEntry(
    title: 'Mode Kontras Luar Ruangan',
    category: 'Aksesibilitas & Kenyamanan',
    titleEn: 'Outdoor Contrast Mode',
    categoryEn: 'Accessibility & Comfort',
    route: '/pengaturan/kenyamanan',
    icon: LucideIcons.sun,
    keywords: ['kontras', 'outdoor', 'silau', 'luar ruangan', 'contrast'],
  ),

  // Pengingat & Notifikasi
  SettingsSearchEntry(
    title: 'Pengingat Harian Lucu',
    category: 'Pengingat & Notifikasi',
    titleEn: 'Cute Daily Reminders',
    categoryEn: 'Reminders & Notifications',
    route: '/pengaturan/pengingat',
    icon: LucideIcons.bellRing,
    keywords: ['pengingat', 'notifikasi', 'jam', 'reminder'],
  ),
  SettingsSearchEntry(
    title: 'Cek Izin & Notifikasi',
    category: 'Pengingat & Notifikasi',
    titleEn: 'Permissions & Notifications',
    categoryEn: 'Reminders & Notifications',
    route: '/pengaturan/cek-izin',
    icon: LucideIcons.shieldCheck,
    keywords: ['izin', 'permission', 'baterai', 'kamera', 'notifikasi'],
  ),

  // Kategori & Data
  SettingsSearchEntry(
    title: 'Kelola Kategori',
    category: 'Kategori & Data Transaksi',
    titleEn: 'Manage Categories',
    categoryEn: 'Categories & Data',
    route: '/kategori',
    icon: LucideIcons.tags,
    keywords: ['kategori', 'tambah', 'ikon', 'warna', 'categories'],
  ),
  SettingsSearchEntry(
    title: 'Gabung Kategori Aman',
    category: 'Kategori & Data Transaksi',
    titleEn: 'Safe Merge Categories',
    categoryEn: 'Categories & Data',
    route: '/pengaturan/kategori-data',
    icon: LucideIcons.merge,
    keywords: ['gabung', 'merge', 'kategori'],
  ),
  SettingsSearchEntry(
    title: 'Urutan Kategori Adaptif',
    category: 'Kategori & Data Transaksi',
    titleEn: 'Adaptive Category Order',
    categoryEn: 'Categories & Data',
    route: '/pengaturan/kategori-data',
    icon: LucideIcons.arrowUpDown,
    keywords: ['urutan', 'adaptif', 'otomatis', 'kategori', 'order'],
  ),
  SettingsSearchEntry(
    title: 'Impor Mutasi CSV / PDF',
    category: 'Kategori & Data Transaksi',
    titleEn: 'Import Statement CSV / PDF',
    categoryEn: 'Categories & Data',
    route: '/impor-mutasi',
    icon: LucideIcons.fileInput,
    keywords: ['impor', 'mutasi', 'csv', 'pdf', 'bank', 'import'],
  ),
  SettingsSearchEntry(
    title: 'Tong Sampah 30 Hari',
    category: 'Kategori & Data Transaksi',
    titleEn: '30-Day Trash',
    categoryEn: 'Categories & Data',
    route: '/sampah',
    icon: LucideIcons.trash2,
    keywords: ['sampah', 'trash', 'hapus', 'pulihkan', 'restore'],
  ),

  // Keamanan, Backup & Sistem
  SettingsSearchEntry(
    title: 'Kunci Privasi (PIN / Sidik Jari)',
    category: 'Keamanan & Sistem',
    titleEn: 'Privacy Lock (PIN / Biometrics)',
    categoryEn: 'Security & System',
    route: '/pengaturan/privasi',
    icon: LucideIcons.lock,
    keywords: ['pin', 'privasi', 'sidik jari', 'biometrik', 'kunci', 'lock'],
  ),
  SettingsSearchEntry(
    title: 'Backup & Restore Lokal',
    category: 'Keamanan & Sistem',
    titleEn: 'Local Backup & Restore',
    categoryEn: 'Security & System',
    route: '/pengaturan/backup',
    icon: LucideIcons.database,
    keywords: ['backup', 'restore', 'json', 'csv', 'cadangan'],
  ),
  SettingsSearchEntry(
    title: 'Manajer Penyimpanan Lokal',
    category: 'Keamanan & Sistem',
    titleEn: 'Local Storage Manager',
    categoryEn: 'Security & System',
    route: '/penyimpanan',
    icon: LucideIcons.hardDrive,
    keywords: ['penyimpanan', 'storage', 'foto', 'struk', 'bersihkan'],
  ),
  SettingsSearchEntry(
    title: 'Log Error & Diagnostik',
    category: 'Keamanan & Sistem',
    titleEn: 'Error Log & Diagnostics',
    categoryEn: 'Security & System',
    route: '/pengaturan/log-error',
    icon: LucideIcons.bug,
    keywords: ['log', 'error', 'bug', 'diagnostik'],
  ),

  // Bantuan & Tentang
  SettingsSearchEntry(
    title: 'Contekan Gestur',
    category: 'Bantuan & Tentang',
    titleEn: 'Gesture Cheat Sheet',
    categoryEn: 'Help & About',
    route: '/pengaturan/gestur',
    icon: LucideIcons.hand,
    keywords: ['gestur', 'pintasan', 'swipe', 'tahan', 'gesture'],
  ),
  SettingsSearchEntry(
    title: 'Cerita Sambutan Mihuu',
    category: 'Bantuan & Tentang',
    titleEn: 'Mihuu Welcome Story',
    categoryEn: 'Help & About',
    route: '/welcome-story',
    icon: LucideIcons.sparkles,
    keywords: ['sambutan', 'intro', 'onboarding', 'gajian', 'welcome'],
  ),
  SettingsSearchEntry(
    title: 'Tentang Mihuu',
    category: 'Bantuan & Tentang',
    titleEn: 'About Mihuu',
    categoryEn: 'Help & About',
    route: '/pengaturan/tentang',
    icon: LucideIcons.info,
    keywords: ['tentang', 'versi', 'about', 'easter egg'],
  ),
  SettingsSearchEntry(
    title: 'Semua Fitur & Alat Mihuu',
    category: 'Hub Fitur',
    titleEn: 'All Mihuu Features & Tools',
    categoryEn: 'Feature Hub',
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
