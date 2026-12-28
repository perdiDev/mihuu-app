import 'app_language.dart';

/// Strongly-typed bilingual string catalog for Mihuu (ID default, EN).
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  bool get _en => language == AppLanguage.en;

  static AppStrings of(AppLanguage language) => AppStrings(language);

  // Common actions
  String get save => _en ? 'Save' : 'Simpan';
  String get cancel => _en ? 'Cancel' : 'Batal';
  String get close => _en ? 'Close' : 'Tutup';
  String get active => _en ? 'On' : 'Aktif';
  String get inactive => _en ? 'Off' : 'Mati';
  String get muted => _en ? 'Mute' : 'Mute';
  String get back => _en ? 'Back' : 'Kembali';
  String get ok => 'OK';

  // Bottom navigation tabs
  String tabLabel(String id) {
    if (!_en) {
      return switch (id) {
        'beranda' => 'Beranda',
        'riwayat' => 'Transaksi',
        'budget' => 'Budget',
        'dashboard' => 'Analitik',
        'pengaturan' => 'Pengaturan',
        'kartu' => 'Kartu',
        'tabungan' => 'Tabungan',
        'langganan' => 'Langganan',
        'belanja' => 'Belanja',
        'antrean' => 'Antrean',
        _ => id,
      };
    }
    return switch (id) {
      'beranda' => 'Home',
      'riwayat' => 'Transactions',
      'budget' => 'Budget',
      'dashboard' => 'Analytics',
      'pengaturan' => 'Settings',
      'kartu' => 'Cards',
      'tabungan' => 'Savings',
      'langganan' => 'Subscriptions',
      'belanja' => 'Shopping',
      'antrean' => 'Inbox',
      _ => id,
    };
  }

  // Settings: General
  String get settingsTitle => _en ? 'Settings' : 'Pengaturan';
  String get settingsSubtitle => _en
      ? 'Customize your Mihuu experience neatly'
      : 'Sesuaikan pengalaman Mihuu dengan rapi';
  String get settingsSearchHint => _en
      ? 'Search settings or features...'
      : 'Cari pengaturan atau fitur...';
  String settingsSearchEmpty(String query) => _en
      ? 'No settings found for "$query".'
      : 'Tidak ditemukan pengaturan untuk "$query".';
  String settingsSearchResults(int count) =>
      _en ? 'Search Results ($count)' : 'Hasil Pencarian ($count)';
  String get settingsHubTitle =>
      _en ? 'All Mihuu Features & Tools' : 'Semua Fitur & Alat Mihuu';
  String get settingsHubSubtitle => _en
      ? 'Wallets, savings, arisan, promos, wrapped & 20+ tools'
      : 'Dompet, celengan, arisan, promo, wrapped & 20+ alat lain';
  String get settingsSectionPreferences =>
      _en ? 'Preferences' : 'Preferensi';
  String get settingsSectionDataSecurity =>
      _en ? 'Data, Security & Help' : 'Data, Keamanan & Bantuan';
  String settingsGeneralSubtitle(String status) => status.isEmpty
      ? (_en
          ? 'Greeting, language, zen mode & sounds'
          : 'Sapaan, bahasa, mode tenang & suara')
      : (_en
          ? '$status • Sounds, shake & habits'
          : '$status • Suara, goyang & kebiasaan');
  String get settingsAppearanceTitle =>
      _en ? 'Appearance & Layout' : 'Tampilan & Tata Letak';
  String settingsAppearanceSubtitle(String themeName, int tabCount) => _en
      ? '$themeName • Icon, home & $tabCount navbar tabs'
      : '$themeName • Ikon, beranda & $tabCount tab navbar';
  String get settingsAccessibilityTitle =>
      _en ? 'Accessibility & Comfort' : 'Aksesibilitas & Kenyamanan';
  String get settingsAccessibilitySubtitle => _en
      ? 'Amount size, format, contrast & battery saver'
      : 'Ukuran nominal, format, kontras & hemat baterai';
  String get settingsRemindersTitle =>
      _en ? 'Reminders & Notifications' : 'Pengingat & Notifikasi';
  String settingsRemindersSubtitle(bool enabled, String time) => enabled
      ? (_en
          ? 'On daily at $time • Check device permissions'
          : 'Aktif tiap $time • Cek izin perangkat')
      : (_en
          ? 'Off • Daily schedule & notification permission'
          : 'Nonaktif • Jadwal harian & izin notifikasi');
  String get settingsDataTitle =>
      _en ? 'Categories & Transaction Data' : 'Kategori & Data Transaksi';
  String get settingsDataSubtitle => _en
      ? 'Manage, merge categories, import statements & trash'
      : 'Kelola, gabung kategori, impor mutasi & tong sampah';
  String get settingsSystemTitle =>
      _en ? 'Security, Backup & System' : 'Keamanan, Backup & Sistem';
  String settingsSystemSubtitle(bool lockEnabled) => lockEnabled
      ? (_en
          ? 'Lock on • Backup, storage & error logs'
          : 'Kunci aktif • Backup, penyimpanan & log error')
      : (_en
          ? 'PIN/Biometrics, backup, storage & error logs'
          : 'PIN/Biometrik, backup, penyimpanan & log error');
  String get settingsAboutTitle =>
      _en ? 'Help & About' : 'Bantuan & Tentang';
  String get settingsAboutSubtitle => _en
      ? 'Gesture cheat sheet, welcome story & Mihuu info'
      : 'Contekan gestur, cerita sambutan & info Mihuu';
  String get generalTitle => _en ? 'Profile & General' : 'Profil & Umum';
  String get generalSubtitle => _en
      ? 'Language, greeting, habits & sounds'
      : 'Bahasa, sapaan, kebiasaan & suara';
  String get sectionProfileHabits =>
      _en ? 'Profile & Habits' : 'Profil & Kebiasaan';
  String get sectionAppMode => _en ? 'App Mode' : 'Mode Aplikasi';
  String get sectionFeedback =>
      _en ? 'Interaction & Feedback' : 'Interaksi & Umpan Balik';
  String get languageTitle => _en ? 'Language' : 'Bahasa';
  String get languageSheetTitle => _en ? 'Choose Language' : 'Pilih Bahasa';
  String get languageSubtitle => _en
      ? 'Choose app display language'
      : 'Pilih bahasa tampilan aplikasi';
  String languageChangedToast(AppLanguage next) => next.isEnglish
      ? 'Language changed to English.'
      : 'Bahasa diubah ke Bahasa Indonesia.';
  String get nicknameTitle => _en ? 'Nickname' : 'Nama Panggilan';
  String get nicknameFieldLabel => _en
      ? 'What should we call you on Home?'
      : 'Mau dipanggil apa di Beranda?';
  String get nicknameFieldHint => _en
      ? 'E.g. Alya, Bestie, Friend'
      : 'Mis. Sayang, Alya, Bestie';
  String get nicknameSave => _en ? 'Save Nickname' : 'Simpan Panggilan';
  String nicknameSubtitle(String nickname) => nickname.isEmpty
      ? (_en ? 'Set a warm greeting on Home' : 'Atur sapaan hangat di Beranda')
      : (_en ? 'Called "$nickname"' : 'Dipanggil "$nickname"');
  String get weekStartTitle =>
      _en ? 'First Day of Week' : 'Hari Awal Minggu';
  String weekStartSubtitle(bool startsOnMonday) => startsOnMonday
      ? (_en
          ? 'Calendar & reports start Monday'
          : 'Kalender & rapor mulai Senin')
      : (_en
          ? 'Calendar & reports start Sunday'
          : 'Kalender & rapor mulai Minggu');
  String weekStartValue(bool startsOnMonday) => startsOnMonday
      ? (_en ? 'Monday' : 'Senin')
      : (_en ? 'Sunday' : 'Minggu');
  String get realityCheckTitle =>
      _en ? 'Item Value Converter' : 'Konverter Nilai Barang';
  String get zenModeTitle =>
      _en ? 'Calm Mode (Zen Mode)' : 'Mode Tenang (Zen Mode)';
  String zenModeSubtitle(bool enabled) => enabled
      ? (_en
          ? 'Show only balance & add button on Home'
          : 'Hanya tampilkan saldo & tombol catat di Beranda')
      : (_en
          ? 'Show all modules & stats'
          : 'Tampilkan semua modul & statistik');
  String get demoModeTitle =>
      _en ? 'Showcase / Practice Mode' : 'Mode Pamer / Latihan';
  String demoModeSubtitle(bool enabled) => enabled
      ? (_en
          ? 'On • Showing safe sample data on Home'
          : 'Aktif • Menampilkan data contoh aman di Beranda')
      : (_en
          ? 'Try features or demo the app without real balance'
          : 'Coba fitur atau pamer app tanpa saldo asli');
  String demoModeToast(bool enabled) => enabled
      ? (_en
          ? 'Showcase Mode on! Your real balance is safely hidden.'
          : 'Mode Pamer aktif! Saldo aslimu aman tersembunyi.')
      : (_en
          ? 'Back to your real records.'
          : 'Kembali ke data catatan aslimu.');
  String get soundTitle =>
      _en ? 'Cute Sounds & Haptics' : 'Efek Suara Imut & Haptic';
  String soundSubtitle(bool enabled) => enabled
      ? (_en
          ? 'Coin cling, piggy meow & subtle vibrations on'
          : 'Cling koin, meong celengan & getaran halus aktif')
      : (_en ? 'Muted' : 'Senyap (Mute)');
  String get feedbackCustomizeTitle =>
      _en ? 'Customize Sound & Haptics' : 'Kustomisasi Suara & Haptic';
  String get feedbackCustomizeSubtitle => _en
      ? 'Set different vibrations & sounds per component'
      : 'Atur getaran & suara berbeda untuk tiap komponen';
  String get shakeToHideTitle =>
      _en ? 'Shake Phone to Hide Balance' : 'Goyang HP untuk Sensor Saldo';
  String shakeToHideSubtitle(bool enabled) => enabled
      ? (_en
          ? 'Gently shake your phone to hide all amounts'
          : 'Goyang HP sedikit untuk menyembunyikan semua nominal')
      : (_en ? 'Off' : 'Nonaktif');

  // Settings: Appearance
  String get appearanceSubtitle => _en
      ? 'Theme, app icon, home layout & bottom nav'
      : 'Tema, ikon aplikasi, beranda & navigasi bawah';
  String get sectionActiveTheme => _en ? 'Active Theme' : 'Tema Aktif';
  String get themeStudioTitle => _en ? 'Theme Studio' : 'Studio Tema';
  String themeStudioSubtitle(String name, bool customized, String font) {
    if (_en) {
      return customized
          ? '$name (Custom) • Font $font'
          : '$name • Font $font';
    }
    return customized
        ? '$name (Kustom) • Font $font'
        : '$name • Font $font';
  }
  String get appIconTitle => _en ? 'App Icon' : 'Ikon Aplikasi';
  String get appIconSubtitle => _en
      ? 'Choose Mihuu cat face on your home screen'
      : 'Pilih wajah kucing Mihuu di layar utama HP';
  String get sectionLayoutDensity =>
      _en ? 'Layout & Density' : 'Tata Letak & Kepadatan';
  String get modularHomeTitle =>
      _en ? 'Modular Home Layout' : 'Tata Letak Beranda Modular';
  String get modularHomeSubtitle => _en
      ? 'Reorder, hide cards & choose pinned shortcuts'
      : 'Urutkan, sembunyikan kartu & pilih pintasan sematan';
  String get navbarCustomizeTitle =>
      _en ? 'Customize Bottom Navbar' : 'Kustomisasi Navbar Bawah';
  String navbarCustomizeSubtitle(int count) => _en
      ? '$count active tabs • Pick 3–6 items & reorder'
      : '$count tab aktif • Pilih 3–6 menu & atur urutan';
  String get listDensityTitle =>
      _en ? 'Transaction List Density' : 'Kepadatan Daftar Transaksi';
  String listDensitySubtitle(bool compact) => compact
      ? (_en
          ? 'Compact — dense summary rows'
          : 'Compact — baris ringkas padat informasi')
      : (_en
          ? 'Cozy — roomy cards that are easy to read'
          : 'Cozy — kartu lega yang nyaman dibaca');

  // Settings: Accessibility
  String get accessibilitySubtitle => _en
      ? 'Amount size, outdoor contrast & battery saver'
      : 'Ukuran nominal, kontras luar ruangan & hemat daya';
  String get sectionAmountReadability =>
      _en ? 'Amount Readability' : 'Keterbacaan Nominal';
  String get amountScaleTitle =>
      _en ? 'Amount Font Scale' : 'Skala Ukuran Huruf Nominal';
  String get amountScaleSubtitle => _en
      ? 'Make balance numbers easier to read on Home'
      : 'Buat angka saldo makin jelas dibaca di Beranda';
  String get scaleNormal => _en ? 'Normal' : 'Normal';
  String get scaleLarge => _en ? 'Large' : 'Besar';
  String get scaleExtra => _en ? 'Extra' : 'Ekstra';
  String get amountStyleTitle =>
      _en ? 'Amount Display Style' : 'Gaya Penulisan Nominal';
  String get amountStyleSubtitle => _en
      ? 'Choose how numbers appear in dense transaction lists'
      : 'Pilih tampilan angka di daftar transaksi padat';
  String get sectionBatteryContrast =>
      _en ? 'Battery & Contrast' : 'Baterai & Kontras';
  String get reduceMotionTitle =>
      _en ? 'Reduce Animations (Battery Saver)' : 'Kurangi Animasi (Hemat Baterai)';
  String reduceMotionSubtitle(bool enabled) => enabled
      ? (_en
          ? 'On — lighter transitions & saves battery'
          : 'Aktif — transisi lebih ringan & hemat daya')
      : (_en ? 'Normal — full animations' : 'Normal — animasi penuh');
  String get outdoorContrastTitle =>
      _en ? 'Outdoor Contrast Mode' : 'Mode Kontras Luar Ruangan';
  String outdoorContrastSubtitle(bool enabled) => enabled
      ? (_en
          ? 'On — hatched patterns on charts & progress bars'
          : 'Aktif — pola arsiran pada grafik & progress bar')
      : (_en ? 'Normal — soft default look' : 'Normal — tampilan lembut standar');

  // Settings: Reminders
  String get remindersSubtitle => _en
      ? 'Set daily schedule & device permission health'
      : 'Atur jadwal harian & kesehatan izin perangkat';
  String get sectionReminderSchedule =>
      _en ? 'Reminder Schedule' : 'Jadwal Pengingat';
  String get sectionDevicePermissions =>
      _en ? 'Device Permissions' : 'Izin Perangkat';
  String get permissionCheckTitle =>
      _en ? 'Check Permissions & Notifications' : 'Cek Izin & Notifikasi';
  String get permissionCheckSubtitle => _en
      ? 'Make sure reminders, camera, biometrics & battery allow Mihuu'
      : 'Pastikan pengingat, kamera, biometrik & baterai tidak memblokir Mihuu';

  // Settings: Data
  String get dataSubtitle => _en
      ? 'Manage categories, import statements & trash'
      : 'Kelola kategori, impor mutasi & tong sampah';
  String get sectionCategories => _en ? 'Categories' : 'Kategori';
  String get manageCategoriesTitle =>
      _en ? 'Manage Categories' : 'Kelola Kategori';
  String get manageCategoriesSubtitle => _en
      ? 'Add, edit icon, color, and category description'
      : 'Tambah, ubah ikon, warna, dan deskripsi kategori';
  String get mergeCategoriesTitle =>
      _en ? 'Safely Merge Categories' : 'Gabung Kategori Aman';
  String get mergeCategoriesSubtitle => _en
      ? 'Combine similar categories without losing transaction history'
      : 'Satukan kategori mirip tanpa kehilangan riwayat transaksi';
  String get adaptiveSortTitle =>
      _en ? 'Adaptive Category Order' : 'Urutan Kategori Adaptif';
  String adaptiveSortSubtitle(bool enabled) => enabled
      ? (_en
          ? 'Most used in the last 30 days come first'
          : 'Paling sering dipakai 30 hari terakhir di depan')
      : (_en ? 'Fixed manual order' : 'Urutan manual tetap');
  String get adaptiveSortAuto => _en ? 'Auto' : 'Otomatis';
  String get adaptiveSortManual => _en ? 'Manual' : 'Manual';
  String get categoryViewTitle =>
      _en ? 'Category View' : 'Tampilan Kategori';
  String categoryViewSubtitle(bool asDrawer) => asDrawer
      ? (_en
          ? 'List drawer when adding a transaction'
          : 'List drawer saat catat transaksi')
      : (_en
          ? 'Horizontal scroll when adding a transaction'
          : 'Scroll horizontal saat catat transaksi');
  String get sectionDataMaintenance =>
      _en ? 'Data Maintenance' : 'Pemeliharaan Data';
  String get importStatementTitle => _en
      ? 'Import CSV / PDF Statements (Offline)'
      : 'Impor Mutasi CSV / PDF (Offline)';
  String get importStatementSubtitle => _en
      ? 'Scan bank & e-wallet exports into transaction drafts'
      : 'Pindai ekspor bank & e-wallet jadi draf transaksi';
  String get trashTitle =>
      _en ? '30-Day Trash' : 'Tong Sampah 30 Hari';
  String get trashSubtitle => _en
      ? 'Restore recently deleted transactions'
      : 'Pulihkan transaksi yang baru saja terhapus';

  // Settings: System
  String get systemSubtitle => _en
      ? 'Privacy, offline backup, storage & diagnostics'
      : 'Privasi, cadangan offline, penyimpanan & diagnostik';
  String get sectionSecurity => _en ? 'Security' : 'Keamanan';
  String get privacyLockTitle =>
      _en ? 'Privacy Lock (PIN / Fingerprint)' : 'Kunci Privasi (PIN / Sidik Jari)';
  String privacyLockSubtitle(bool enabled) => enabled
      ? (_en ? 'Actively protecting your records' : 'Aktif melindungi catatanmu')
      : (_en
          ? 'Off — tap to set up'
          : 'Belum aktif — ketuk untuk mengatur');
  String get sectionBackupStorage =>
      _en ? 'Backup & Storage' : 'Cadangan & Penyimpanan';
  String get localBackupTitle =>
      _en ? 'Local Backup & Restore' : 'Backup & Restore Lokal';
  String get localBackupSubtitle => _en
      ? 'Periodic JSON auto-backup, 3-version rotation & CSV export'
      : 'Auto-backup JSON berkala, rotasi 3 versi & ekspor CSV';
  String get storageManagerTitle =>
      _en ? 'Local Storage Manager' : 'Manajer Penyimpanan Lokal';
  String get storageManagerSubtitle => _en
      ? 'Check database size & clean old receipt photos'
      : 'Cek ukuran database & bersihkan foto struk lama';
  String get sectionDiagnostics => _en ? 'Diagnostics' : 'Diagnostik';
  String get errorLogTitle =>
      _en ? 'Error Logs & Diagnostics' : 'Log Error & Diagnostik';
  String get errorLogSubtitle => _en
      ? 'Share technical notes when something goes wrong'
      : 'Bagikan catatan teknis saat ada kendala';

  // Settings: About
  String get aboutSubtitle => _en
      ? 'Quick shortcuts, welcome story & app info'
      : 'Pintasan cepat, cerita sambutan & info aplikasi';
  String get sectionGuide => _en ? 'Guide' : 'Panduan';
  String get gestureCheatSheetTitle =>
      _en ? 'Gesture Cheat Sheet' : 'Contekan Gestur';
  String get gestureCheatSheetSubtitle => _en
      ? 'Hold +, swipe cards, shake phone & pet Mihuu cat'
      : 'Tahan +, swipe kartu, goyang HP & elus kucing Mihuu';
  String get welcomeStoryTitle =>
      _en ? 'Mihuu Welcome Story' : 'Cerita Sambutan Mihuu';
  String get welcomeStorySubtitle => _en
      ? 'Replay intro & reset your payday date'
      : 'Putar ulang intro & atur ulang tanggal gajian';
  String get sectionAboutApp => _en ? 'About App' : 'Tentang Aplikasi';

  // Budget
  String get budgetTitle => _en ? 'Budget' : 'Budget';
  String get budgetSubtitle => _en
      ? 'Set monthly limits neatly without stress'
      : 'Atur batas belanja bulanan dengan tenang';
  String get budgetAdd => _en ? 'Add Budget' : 'Tambah Budget';
  String get budgetEmptyTitle =>
      _en ? 'No budgets yet' : 'Belum ada budget';
  String get budgetEmptySubtitle => _en
      ? 'Create a monthly spending limit for your key categories.'
      : 'Buat batas pengeluaran bulanan untuk kategori pentingmu.';
  String get budgetOverview => _en ? 'Monthly Overview' : 'Ringkasan Bulan Ini';
  String get budgetSpent => _en ? 'Spent' : 'Terpakai';
  String get budgetRemaining => _en ? 'Remaining' : 'Sisa';
  String get budgetOver => _en ? 'Over budget' : 'Melebihi batas';
  String get budgetExceededTitle =>
      _en ? 'Budget Exceeded' : 'Budget Terlewati';
  String get budgetRemainingTitle =>
      _en ? 'Remaining Budget' : 'Sisa Budget';
  String budgetUsedOf(String spent, String limit) => _en
      ? 'Used $spent of $limit'
      : 'Terpakai $spent dari $limit';
  String budgetOverCountNotice(int count) => _en
      ? '$count categories exceeded limit this month'
      : '$count kategori melebihi batas bulan ini';
  String budgetOverBy(String amount) => _en ? 'Over $amount' : 'Lewat $amount';
  String budgetLeft(String amount) => _en ? 'Left $amount' : 'Sisa $amount';
  String budgetLimit(String amount) => _en ? 'Limit $amount' : 'Batas $amount';

  String monthName(int month) {
    final index = (month - 1).clamp(0, 11);
    if (_en) {
      const en = [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ];
      return en[index];
    }
    const id = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return id[index];
  }

  // Home / Analytics
  String get dashboardTitle => _en ? 'Analytics' : 'Analitik';
  String get dashboardSubtitle => _en
      ? 'Cashflow summary & spending patterns'
      : 'Ringkasan arus kas & pola pengeluaran';
  String get homeQuickAdd => _en ? 'Add' : 'Catat';
  String get homeQuickScan => _en ? 'Scan' : 'Pindai';
  String get homeIncome => _en ? 'Income' : 'Pemasukan';
  String get homeExpense => _en ? 'Expense' : 'Pengeluaran';
  String get homeBalance => _en ? 'Total Balance' : 'Total Saldo';
  String get homeRecentTransactions =>
      _en ? 'Recent Transactions' : 'Transaksi Terbaru';
  String get homeSeeAll => _en ? 'See All' : 'Lihat Semua';
  String get homeEmptyTitle =>
      _en ? 'Nothing here this month yet~' : 'Bulan ini masih kosong nih~';
  String get homeEmptySubtitle => _en
      ? 'Record your first income or expense to keep your wallet on track.'
      : 'Catat pemasukan atau pengeluaran pertamamu biar dompet makin terpantau.';
  String get homeRecordNow => _en ? 'Record Now' : 'Catat Sekarang';
  String get today => _en ? 'Today' : 'Hari ini';
  String get yesterday => _en ? 'Yesterday' : 'Kemarin';
  String get pressBackAgainToExit =>
      _en ? 'Tap back again to exit' : 'Ketuk sekali lagi untuk keluar';

  // Analytics / Dashboard
  String get analyticsMonthGestureTip => _en
      ? 'Tip: Tap the period pill to choose month, week, quarter, year, or a custom date range.'
      : 'Tip: Ketuk label periode untuk pilih bulan, minggu, kuartal, tahun, atau rentang tanggal bebas.';
  String get analyticsLoadError => _en
      ? 'Sorry, analytics data could not be loaded.'
      : 'Maaf, data analitik belum bisa dimuat.';
  String get analyticsTabOverview => _en ? 'Overview' : 'Ringkasan';
  String get analyticsTabTrends => _en ? 'Trends' : 'Tren';
  String get analyticsTabHabits => _en ? 'Habits' : 'Pola';
  String get analyticsAdvancedToggle =>
      _en ? 'More Insights' : 'Eksplorasi Lanjutan';
  String get analyticsAdvancedSubtitle => _en
      ? 'Mood, worth-it, tags & spending clock'
      : 'Suasana hati, worth-it, tag & jam belanja';
  String get analyticsEmptyTitle => _en
      ? 'No records in this period yet'
      : 'Belum ada catatan di periode ini';
  String get analyticsEmptySubtitle => _en
      ? 'Add an income or expense to unlock charts and insights.'
      : 'Catat pemasukan atau pengeluaran supaya grafik dan analisis mulai muncul.';
  String get analyticsActionRecord =>
      _en ? 'Record Transaction' : 'Catat Transaksi';
  String get previousMonth => _en ? 'Previous period' : 'Periode sebelumnya';
  String get nextMonth => _en ? 'Next period' : 'Periode berikutnya';
  String get analyticsAllCards => _en ? 'All Cards' : 'Semua Kartu';
  String get analyticsPeriodTitle => _en ? 'Choose Period' : 'Pilih Periode';
  String get analyticsPeriodMonth => _en ? 'Month' : 'Bulan';
  String get analyticsPeriodWeek => _en ? 'Week' : 'Minggu';
  String get analyticsPeriod7Days => _en ? '7 Days' : '7 Hari';
  String get analyticsPeriod30Days => _en ? '30 Days' : '30 Hari';
  String get analyticsPeriodQuarter => _en ? 'Quarter' : 'Kuartal';
  String get analyticsPeriodYear => _en ? 'Year' : 'Tahun';
  String get analyticsPeriodAllTime => _en ? 'All Time' : 'Semua';
  String get analyticsPeriodCustom => _en ? 'Custom' : 'Rentang';
  String get analyticsPickMonth => _en ? 'Jump to Month' : 'Pilih Bulan';
  String get analyticsPickRange =>
      _en ? 'Pick Date Range' : 'Pilih Rentang Tanggal';
  String get analyticsResetToday => _en ? 'This Month' : 'Bulan Ini';
  String get totalRecords => _en ? 'Total Records' : 'Total Catatan';
  String transactionCount(int count) =>
      _en ? '$count transactions' : '$count transaksi';
  String get topCategory => _en ? 'Top Category' : 'Kategori Terbesar';
  String get budgetStatus => _en ? 'Budget Status' : 'Status Budget';
  String budgetStatusUsed(int percent, String spent, String limit) => _en
      ? 'Used $percent% ($spent / $limit)'
      : 'Terpakai $percent% ($spent / $limit)';
  String get budgetStatusEmpty => _en
      ? 'No budget yet. Tap to start setting one.'
      : 'Belum ada budget. Ketuk untuk mulai mengatur.';
  String wrappedShortcutSubtitle(String monthLabel) => _en
      ? 'Open pastel card recap for $monthLabel'
      : 'Buka rekap kartu pastel $monthLabel';
  String get historyShortcutTitle =>
      _en ? 'Transaction History' : 'Riwayat Transaksi';
  String historyShortcutSubtitle(int count) => _en
      ? 'View all records ($count this month)'
      : 'Lihat semua catatan ($count transaksi bulan ini)';

  // Budget Detail & Form
  String get budgetDetailTitle => _en ? 'Budget Detail' : 'Detail Budget';
  String get budgetDetailLoadError => _en
      ? 'Sorry, budget details could not be loaded. Please try again later.'
      : 'Maaf, detail budget belum bisa dimuat. Coba lagi nanti ya.';
  String get budgetDetailNotFound => _en
      ? 'Budget for this category was not found.'
      : 'Budget untuk kategori ini tidak ditemukan.';
  String get budgetCategoryTransactions =>
      _en ? 'Category Transactions' : 'Transaksi Kategori';
  String budgetTxCountBadge(int count) => _en
      ? '$count ${count == 1 ? 'transaction' : 'transactions'}'
      : '$count transaksi';
  String get budgetTxNoMatchFilter => _en
      ? 'No transactions match this filter.'
      : 'Tidak ada transaksi yang cocok dengan filter.';
  String get budgetDeleteConfirmTitle =>
      _en ? 'Delete budget?' : 'Hapus budget?';
  String budgetDeleteConfirmMessage(String categoryName) => _en
      ? 'The budget limit for "$categoryName" will be deleted.'
      : 'Batas budget untuk "$categoryName" akan dihapus.';
  String budgetDeletedToast(String categoryName) => _en
      ? 'Budget "$categoryName" deleted.'
      : 'Budget "$categoryName" dihapus.';
  String get budgetDeleteTooltip => _en ? 'Delete Budget' : 'Hapus Budget';
  String get budgetEditShort => _en ? 'Edit' : 'Edit';
  String get budgetUsage => _en ? 'Budget Usage' : 'Pemakaian Budget';
  String get budgetLimitLabel => _en ? 'Limit' : 'Batas';
  String get budgetLimitFullLabel => _en ? 'Budget Limit' : 'Batas Budget';
  String get budgetOverLabel => _en ? 'Over' : 'Lewat';
  String get budgetExceededLabel => _en ? 'Exceeded' : 'Melebihi';
  String get budgetLeftLabel => _en ? 'Left' : 'Sisa';
  String get budgetRemainingLabel => _en ? 'Remaining' : 'Sisa Budget';
  String get budgetLargest => _en ? 'Highest' : 'Terbesar';
  String get budgetSmallest => _en ? 'Lowest' : 'Terkecil';
  String get budgetSortLabel => _en ? 'Sort by' : 'Urutkan';
  String get budgetSortNewest => _en ? 'Newest' : 'Terbaru';
  String get budgetSortOldest => _en ? 'Oldest' : 'Terlama';
  String get budgetTxLoadError => _en
      ? 'Category transactions could not be loaded.'
      : 'Riwayat transaksi kategori belum bisa dimuat.';
  String get budgetTxCount => _en ? 'Transactions' : 'Jumlah Transaksi';
  String get budgetTxAverage => _en ? 'Average' : 'Rata-rata';
  String get budgetTxThisMonth =>
      _en ? 'Transactions This Month' : 'Transaksi Bulan Ini';
  String get budgetTxEmpty => _en
      ? 'No expenses in this category this month.'
      : 'Belum ada pengeluaran di kategori ini bulan ini.';
  String get editBudget => _en ? 'Edit Budget' : 'Edit Budget';
  String get updateBudget => _en ? 'Update Budget' : 'Ubah Budget';
  String get newBudget => _en ? 'Set New Budget' : 'Atur Budget Baru';
  String get saveBudget => _en ? 'Save Budget' : 'Simpan Budget';
  String get saving => _en ? 'Saving...' : 'Menyimpan...';

  // Trash
  String get trashHeaderTitle => _en ? 'Recently Deleted' : 'Baru Dihapus';
  String get trashHeaderSubtitle => _en
      ? 'Automatically removed after 30 days'
      : 'Otomatis hilang setelah 30 hari';
  String get trashLoadError => _en
      ? 'Trash could not be loaded. Please try again shortly.'
      : 'Tong sampah belum bisa dimuat. Coba lagi sebentar ya.';
  String get trashEmptyTitle => _en ? 'Trash is empty' : 'Tong sampah kosong';
  String get trashEmptySubtitle => _en
      ? 'Deleted transactions stay here for 30 days so you can restore them if removed by mistake.'
      : 'Transaksi yang dihapus akan disimpan di sini selama 30 hari agar bisa dipulihkan kalau salah pencet.';
  String trashCountNotice(int count) => _en
      ? '$count records stored in Trash. Tap Restore to move them back to History.'
      : '$count catatan tersimpan di Tong Sampah. Ketuk Pulihkan untuk mengembalikan ke Riwayat.';
  String trashDeletedMeta(String date, int daysLeft) => _en
      ? 'Deleted $date • $daysLeft days left'
      : 'Dihapus $date • sisa $daysLeft hari';
  String get restore => _en ? 'Restore' : 'Pulihkan';
  String get deletePermanently =>
      _en ? 'Delete Permanently' : 'Hapus Permanen';
  String restoredToast(String title) => _en
      ? '"$title" has been restored!'
      : '"$title" berhasil dipulihkan!';
  String get deletePermanentlyTitle =>
      _en ? 'Delete permanently?' : 'Hapus permanen?';
  String deletePermanentlyMessage(String title) => _en
      ? '"$title" will be deleted forever and cannot be restored.'
      : 'Catatan "$title" akan dihapus selamanya dan tidak bisa dipulihkan lagi.';
  String deletedPermanentlyToast(String title) => _en
      ? '"$title" permanently deleted.'
      : '"$title" dihapus permanen.';

  // Transactions History
  String get txHistoryTitle => _en ? 'Transactions' : 'Transaksi';
  String get txHistorySubtitle =>
      _en ? 'All your transaction records' : 'Semua catatan transaksimu';
  String get txRecordTooltip => _en ? 'Record' : 'Catat';
  String txSelectedCount(int count) =>
      _en ? '$count selected' : '$count dipilih';
  String txSelectionSummaryInOut(String income, String expense) =>
      _en ? 'In $income · Out $expense' : 'Masuk $income · Keluar $expense';
  String get txBatchCategory => _en ? 'Category' : 'Kategori';
  String get txBatchWallet => _en ? 'Wallet' : 'Dompet';
  String get txBatchTag => 'Tag';
  String get txBatchPin => _en ? 'Pin' : 'Sematkan';
  String get txBatchUnpin => _en ? 'Unpin' : 'Lepas';
  String get txBatchDelete => _en ? 'Delete' : 'Hapus';
  String txPinnedToast(String title) => _en
      ? '"$title" pinned to top of Transactions.'
      : '"$title" disematkan di atas Transaksi.';
  String txUnpinnedToast(String title) =>
      _en ? 'Unpinned "$title".' : 'Sematkan "$title" dilepas.';
  String txBatchDeleteTitle(int count) =>
      _en ? 'Delete $count transactions?' : 'Hapus $count transaksi?';
  String get txBatchDeleteMessage => _en
      ? 'All selected records will be moved to Trash for 30 days.'
      : 'Semua catatan terpilih akan dipindahkan ke Tong Sampah 30 hari.';
  String get txMove => _en ? 'Move' : 'Pindahkan';
  String txBatchMovedToast(int count) => _en
      ? '$count transactions moved to Trash.'
      : '$count transaksi dipindahkan ke Tong Sampah.';
  String get txUndo => _en ? 'Undo' : 'Batalkan';
  String txBatchCategoryTitle(int count) => _en
      ? 'Change Category ($count transactions)'
      : 'Ubah Kategori ($count transaksi)';
  String txBatchCategoryToast(int count, String name) => _en
      ? '$count transactions changed to "$name".'
      : '$count transaksi diubah ke "$name".';
  String txBatchWalletTitle(int count) => _en
      ? 'Move Wallet ($count transactions)'
      : 'Pindah Dompet ($count transaksi)';
  String txBatchWalletToast(int count) => _en
      ? '$count transactions moved to another wallet.'
      : '$count transaksi dipindahkan dompetnya.';
  String txBatchTagTitle(int count) =>
      _en ? 'Set Tag ($count transactions)' : 'Pasang Tag ($count transaksi)';
  String get txTagHint => _en ? 'E.g. #vacation' : 'Mis. #liburan';
  String get txApplyTag => _en ? 'Apply Tag' : 'Terapkan Tag';
  String txBatchTagToast(String tag, int count) => _en
      ? 'Tag "$tag" added to $count transactions.'
      : 'Tag "$tag" dipasang ke $count transaksi.';
  String get txSearchTooltip =>
      _en ? 'Search transactions' : 'Cari transaksi';
  String get txSearchHint =>
      _en ? 'Search title, note, tag...' : 'Cari judul, catatan, tag...';
  String get txFilterTooltip => _en ? 'Advanced filter' : 'Filter lanjutan';
  String get txCoachMark => _en
      ? 'Tip: Long-press a transaction for bulk edit, swipe to duplicate, or tap the month to jump quickly!'
      : 'Tip: Tekan lama transaksi untuk edit massal, geser untuk duplikasi, atau ketuk bulan untuk lompat cepat!';
  String get txResetAll => _en ? 'Reset all' : 'Reset semua';
  String get txAmountChip => _en ? 'Amount ×' : 'Nominal ×';
  String get txWalletFallback => _en ? 'Wallet' : 'Dompet';
  String txCategoriesChip(int count) => _en
      ? (count == 1 ? '1 category ×' : '$count categories ×')
      : (count == 1 ? '1 kategori ×' : '$count kategori ×');
  String get txLoadError => _en
      ? 'Oops, data could not be loaded.'
      : 'Wah, data belum bisa dimuat.';
  String get txEmptyMonthTitle =>
      _en ? 'No records this month' : 'Belum ada catatan bulan ini';
  String get txEmptyMonthSubtitle => _en
      ? 'Tap Record to start adding transactions.'
      : 'Tekan tombol Catat untuk mulai mencatat ya.';
  String get txRecordAction => _en ? 'Record Transaction' : 'Catat Transaksi';
  String get txEmptyFilterTitle =>
      _en ? 'No matching results' : 'Tidak ada hasil yang cocok';
  String get txEmptyFilterSubtitle => _en
      ? 'Try changing the keyword or selected filters.'
      : 'Coba ubah kata kunci atau filter yang dipilih ya.';
  String get txResetFilter => _en ? 'Reset Filter' : 'Reset Filter';
  String txPinnedHeader(int count) =>
      _en ? 'Pinned ($count/3)' : 'Disematkan ($count/3)';
  String get txUnpinTooltip => _en ? 'Unpin' : 'Lepas sematan';
  String txDuplicateToast(String title) =>
      _en ? '"$title" duplicated to today!' : '"$title" diduplikasi ke hari ini!';
  String get txMoveToTrashTitle =>
      _en ? 'Move to Trash?' : 'Pindahkan ke Tong Sampah?';
  String txMoveToTrashMessage(String title) => _en
      ? '"$title" will stay in Recently Deleted for 30 days and can be restored anytime.'
      : 'Catatan "$title" akan disimpan di Baru Dihapus selama 30 hari dan bisa dipulihkan kapan saja.';
  String txMovedToTrashToast(String title) => _en
      ? '"$title" moved to Trash.'
      : '"$title" dipindahkan ke Tong Sampah.';
  String get txPrevMonthTooltip =>
      _en ? 'Previous month' : 'Bulan sebelumnya';
  String get txNextMonthTooltip => _en ? 'Next month' : 'Bulan berikutnya';
  String txSummaryTitle(int count) => _en
      ? 'Summary of $count transactions'
      : 'Ringkasan $count transaksi';
  String get txSummaryIn => _en ? 'In' : 'Masuk';
  String get txSummaryOut => _en ? 'Out' : 'Keluar';
  String get txSummaryNet => _en ? 'Net' : 'Selisih';

  // Transaction Filter Sheet
  String get filterTitle => _en ? 'Filter Transactions' : 'Filter Transaksi';
  String get filterReset => 'Reset';
  String get filterSort => _en ? 'Sort by' : 'Urutkan';
  String get filterSortNewest => _en ? 'Newest' : 'Terbaru';
  String get filterSortOldest => _en ? 'Oldest' : 'Terlama';
  String get filterSortHighest => _en ? 'Highest amount' : 'Nominal terbesar';
  String get filterSortLowest => _en ? 'Lowest amount' : 'Nominal terkecil';
  String get filterType => _en ? 'Transaction Type' : 'Jenis Transaksi';
  String get filterAll => _en ? 'All' : 'Semua';
  String get filterExpense => _en ? 'Expense' : 'Pengeluaran';
  String get filterIncome => _en ? 'Income' : 'Pemasukan';
  String get filterWallet => _en ? 'Wallet' : 'Dompet';
  String get filterCategory => _en ? 'Category' : 'Kategori';
  String get filterShowLess => _en ? 'Show less' : 'Ringkas';
  String filterShowAll(int count) =>
      _en ? 'Show all (+$count)' : 'Lihat semua (+$count)';
  String get filterDateRange => _en ? 'Date Range' : 'Rentang Tanggal';
  String get filterLast7Days => _en ? 'Last 7 Days' : '7 Hari Terakhir';
  String get filterLast30Days => _en ? 'Last 30 Days' : '30 Hari Terakhir';
  String get filterLastMonth => _en ? 'Last Month' : 'Bulan Lalu';
  String get filterPickDateRange =>
      _en ? 'Pick date range' : 'Pilih rentang tanggal';
  String get filterUse => _en ? 'Use' : 'Pakai';
  String get filterClearDate => _en ? 'Clear date' : 'Hapus tanggal';
  String get filterAmountRange =>
      _en ? 'Amount Range (Rupiah)' : 'Batas Nominal (Rupiah)';
  String get filterMin => _en ? 'Minimum' : 'Minimal';
  String get filterMax => _en ? 'Maximum' : 'Maksimal';
  String get filterMinHint => _en ? 'E.g. 10,000' : 'Contoh: 10.000';
  String get filterMaxHint => _en ? 'E.g. 100,000' : 'Contoh: 100.000';
  String get filterApply => _en ? 'Apply Filter' : 'Terapkan Filter';

  // Transaction List Tile & Peek Dialog
  String get txOutlierTooltip => _en
      ? 'Higher than category average'
      : 'Nilai lebih tinggi dari rata-rata kategori';
  String get txDuplicateAction => _en ? 'Duplicate' : 'Duplikasi';
  String get txOtherCategory => _en ? 'Other' : 'Lainnya';
  String get txZoomIn => _en ? 'Zoom in' : 'Perbesar';
  String get txEditAction => _en ? 'Edit Transaction' : 'Ubah Transaksi';

  // Transaction Detail Sheet
  String get txDetailAmount => _en ? 'Amount' : 'Nominal';
  String get txDetailDate => _en ? 'Date' : 'Tanggal';
  String get txDetailStatus => _en ? 'Status' : 'Status';
  String get txDetailPinned => _en ? 'Pinned' : 'Disematkan';
  String get txDetailNote => _en ? 'Note' : 'Catatan';
  String get txDetailSplitBreakdown =>
      _en ? 'Split Breakdown' : 'Rincian Split';
  String get txDetailEdit => _en ? 'Edit' : 'Edit';

  // Split Transaction Section
  String get splitTitle => _en
      ? 'Split across multiple categories'
      : 'Pecah transaksi multi-kategori';
  String get splitSubtitle => _en
      ? 'Divide one receipt across several categories at once'
      : 'Bagi satu struk ke beberapa kategori sekaligus';
  String get splitMatched =>
      _en ? 'Split total matches!' : 'Total pecahan cocok!';
  String splitRemaining(String amount) =>
      _en ? 'Remaining $amount' : 'Sisa $amount';
  String splitOver(String amount) => _en ? 'Over $amount' : 'Lebih $amount';
  String get splitAdd => _en ? 'Add' : 'Tambah';
  String splitPart(int number) => _en ? 'Part $number' : 'Bagian $number';
  String get splitRemovePart => _en ? 'Remove part' : 'Hapus bagian';
  String get splitAmountHint => _en ? 'Split amount' : 'Nominal pecahan';

  // Transaction Image Picker Field
  String get imgPickerOpening =>
      _en ? 'Opening photo...' : 'Membuka foto...';
  String get imgPickerAdd =>
      _en ? 'Add receipt (optional)' : 'Tambah struk (opsional)';
  String get imgPickerReceiptTitle => _en ? 'Receipt Photo' : 'Foto Struk';
  String get imgPickerAttached =>
      _en ? 'Image attached' : 'Gambar terlampir';
  String get imgPickerOffline =>
      _en ? 'Saved offline on device' : 'Tersimpan offline di perangkat';
  String get imgPickerReplace => _en ? 'Replace image' : 'Ganti gambar';
  String get imgPickerRemove => _en ? 'Remove image' : 'Hapus gambar';

  // Category Merge Sheet
  String get catMergeSameError => _en
      ? 'Please choose two different categories.'
      : 'Pilih dua kategori yang berbeda ya.';
  String catMergeConfirmTitle(String source, String target) =>
      _en ? 'Merge "$source" → "$target"?' : 'Gabung "$source" → "$target"?';
  String catMergeConfirmMessage(String source, String target) => _en
      ? 'All transactions, splits, budgets, templates, and recurring rules from "$source" will be moved to "$target" without losing history. Category "$source" will then be deleted.'
      : 'Semua transaksi, split, budget, template, dan aturan berulang dari "$source" akan dipindahkan ke "$target" tanpa kehilangan riwayat. Kategori "$source" lalu dihapus.';
  String get catMergeConfirmLabel => _en ? 'Safe Merge' : 'Gabung Aman';
  String catMergeSuccess(int moved, String source, String target) => _en
      ? 'Done! $moved transactions from "$source" moved to "$target".'
      : 'Berhasil! $moved transaksi dari "$source" pindah ke "$target".';
  String get catMergeTitle =>
      _en ? 'Safe Category Merge' : 'Gabung Kategori Aman';
  String get catMergeSubtitle => _en
      ? 'Combine two similar categories without losing any transaction history.'
      : 'Satukan dua kategori yang mirip tanpa kehilangan satu pun riwayat transaksi.';
  String get catMergeLoadError =>
      _en ? 'Failed to load categories.' : 'Gagal memuat daftar kategori.';
  String get catMergeNeedTwo => _en
      ? 'At least 2 categories are required to merge.'
      : 'Butuh minimal 2 kategori untuk bisa digabung.';
  String get catMergeSourceLabel => _en
      ? '1. Category to move (source):'
      : '1. Kategori yang akan dipindah (asal):';
  String get catMergeTargetLabel => _en
      ? '2. Merge into category (target):'
      : '2. Gabungkan ke kategori (tujuan):';
  String get catMergeMerging => _en ? 'Merging...' : 'Menggabungkan...';
  String get catMergeNow => _en ? 'Merge Now' : 'Gabung Sekarang';

  // Amount Calculator Keypad
  String get keypadDelete => _en ? 'Delete' : 'Hapus';
  String get keypadDone => _en ? 'Done' : 'Selesai';
  String get keypadQuick1k => _en ? '+1k' : '+1rb';
  String get keypadQuick2k => _en ? '+2k' : '+2rb';
  String get keypadQuick5k => _en ? '+5k' : '+5rb';
  String get keypadQuick10k => _en ? '+10k' : '+10rb';
  String get keypadQuick50k => _en ? '+50k' : '+50rb';

  // Transaction Form Sheet
  String get txFormEditTitle => _en ? 'Edit transaction' : 'Edit transaksi';
  String get txFormNewTitle => _en ? 'Add transaction' : 'Catat transaksi';
  String get txFormDraftRestored => _en
      ? 'Last draft automatically restored'
      : 'Draf terakhir otomatis dipulihkan';
  String get txFormDiscard => _en ? 'Discard' : 'Buang';
  String get txFormCategoryLoadError =>
      _en ? 'Failed to load categories.' : 'Gagal memuat kategori.';
  String get txFormSelectCategory =>
      _en ? 'Select category' : 'Pilih kategori';
  String get txFormSuggestedNow =>
      _en ? 'Suggested right now' : 'Rekomendasi jam ini';
  String get txFormCardLoadError =>
      _en ? 'Failed to load cards.' : 'Gagal memuat kartu.';
  String get txFormTitleLabel =>
      _en ? 'Title (optional)' : 'Judul (opsional)';
  String get txFormTitleHint => _en
      ? 'E.g. Iced coffee, Monthly salary'
      : 'Mis. Kopi susu, Gaji bulanan';
  String get txFormMoodLabel =>
      _en ? 'Mood (optional)' : 'Suasana hati (opsional)';
  String get txFormTagLabel =>
      _en ? 'Hashtag (optional)' : 'Hashtag (opsional)';
  String get txFormTagHint =>
      _en ? 'Add hashtag' : 'Tambah hashtag';
  String get txFormTrackWarranty => _en
      ? 'Track warranty / item lifespan'
      : 'Simpan garansi / masa pakai barang';
  String get txFormWarranty => _en ? 'Warranty' : 'Garansi';
  String get txFormRestock => _en ? 'Restock' : 'Restock';
  String get txFormDuration30d => _en ? '30 d' : '30 hr';
  String get txFormDuration60d => _en ? '60 d' : '60 hr';
  String get txFormDuration6m => _en ? '6 mo' : '6 bln';
  String get txFormDuration1y => _en ? '1 yr' : '1 thn';
  String get txFormNoteLabel => _en ? 'Note (optional)' : 'Catatan (opsional)';
  String get txFormNoteHint =>
      _en ? 'Add details if needed' : 'Tambahkan detail kalau perlu';
  String get txFormSaveChanges => _en ? 'Save changes' : 'Simpan perubahan';
  String get txFormSaveAndMore => _en ? 'Save + More' : 'Simpan + Lagi';
  String get txFormSave => _en ? 'Save transaction' : 'Simpan transaksi';
  String get txFormToday => _en ? 'Today' : 'Hari Ini';
  String get txFormYesterday => _en ? 'Yesterday' : 'Kemarin';
  String get txFormTwoDaysAgo => _en ? '2 Days Ago' : '2 Hari Lalu';
  String get txFormHideKeypad => _en ? 'Hide keypad' : 'Tutup tombol';
  String get txFormShowKeypad => _en ? 'Calculate / enter' : 'Hitung / isi';
  String txFormSavedContinue(String label) => _en
      ? 'Saved: $label. Ready for the next one!'
      : 'Tersimpan: $label. Yuk catat lagi!';

  // Balance Summary Card
  String get dashBalanceThisMonth =>
      _en ? 'This Month Cashflow' : 'Arus Kas Bulan Ini';
  String get dashShowBalance => _en ? 'Show balance' : 'Tampilkan saldo';
  String get dashHideBalance => _en ? 'Hide balance' : 'Sembunyikan saldo';
  String get dashIncome => _en ? 'Income' : 'Pemasukan';
  String get dashExpense => _en ? 'Expense' : 'Pengeluaran';
  String get dashMoneyIn => _en ? 'Money In' : 'Uang Masuk';
  String get dashMoneyOut => _en ? 'Money Out' : 'Uang Keluar';
  String get dashPaylaterPeriodBadge =>
      _en ? 'Remaining Balance' : 'Sisa Tagihan';
  String get dashPaylaterUsage => _en ? 'Usage' : 'Pemakaian';
  String get dashPaylaterPaid => _en ? 'Paid' : 'Sudah Dibayar';

  // Calendar Heatmap Card
  String get calHeatmapTitle =>
      _en ? 'No-Spend Day Calendar' : 'Kalender No-Spend Day';
  String calHeatmapGreenDays(int count) =>
      _en ? '$count green days' : '$count hari hijau';
  List<String> get calWeekdaysMon => _en
      ? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
      : const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  List<String> get calWeekdaysSun => _en
      ? const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
      : const ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
  String get calLegendNoSpend => 'No-Spend';
  String get calLegendNormal => 'Normal';
  String get calLegendHigh => _en ? 'High' : 'Besar';
  String calDayFuture(int day) =>
      _en ? 'Day $day: not yet reached.' : 'Tanggal $day: belum tiba.';
  String calDayNoSpend(int day) => _en
      ? 'Day $day: Yay, a no-spend day!'
      : 'Tanggal $day: Yeay, hari tanpa jajan! (No-Spend Day)';
  String calDayExpense(int day, String formatted) => _en
      ? 'Day $day: Spent $formatted'
      : 'Tanggal $day: Pengeluaran $formatted';

  // Cashflow Runway Card
  String get runwayTitle => _en ? 'Balance Runway' : 'Prediksi Umur Saldo';
  String get runwayPerDay => _en ? '/d' : '/hr';
  String get runwayHiddenMessage => _en
      ? 'Balance is hidden. Shake your phone or tap the eye icon to view the forecast.'
      : 'Saldo sedang disensor. Goyang HP atau ketuk mata untuk melihat prediksi.';

  // Category Breakdown Card
  String get catBreakdownTitle =>
      _en ? 'Spending by Category' : 'Pengeluaran per Kategori';
  String get catBreakdownAllChip => _en ? 'All ×' : 'Semua ×';
  String get catBreakdownHint => _en
      ? 'Tap a chart slice or category to filter transactions.'
      : 'Ketuk irisan grafik atau kategori untuk menyaring transaksi.';
  String get catBreakdownEmpty =>
      _en ? 'No expenses this month yet.' : 'Belum ada pengeluaran di bulan ini.';
  String catBreakdownFilterSummary(String name, int percent, int count) => _en
      ? '$name • $percent% ($count entries)'
      : '$name • $percent% ($count catatan)';
  String get catBreakdownNoDetail => _en
      ? 'No transaction details for this category.'
      : 'Tidak ada detail transaksi untuk kategori ini.';
  String catBreakdownTxCount(int count) =>
      _en ? '$count transactions' : '$count transaksi';

  // Command Palette Sheet
  String get cmdSearchHint => _en
      ? 'Search transactions or features (theme, vault, capsule)...'
      : 'Cari transaksi atau fitur (tema, brankas, kapsul)...';
  String get cmdPopularShortcuts =>
      _en ? 'Popular Shortcuts' : 'Pintasan Populer';
  String get cmdFeaturesAndSettings =>
      _en ? 'Features & Settings' : 'Fitur & Pengaturan';
  String get cmdTransactions => _en ? 'Transactions' : 'Riwayat Transaksi';
  String get cmdNoCategory => _en ? 'Uncategorized' : 'Tanpa kategori';
  String cmdNoResults(String query) => _en
      ? 'No results for "$query".'
      : 'Tidak ada hasil untuk "$query".';

  // Daily Quest Card
  String get dailyQuestToast => _en
      ? 'Awesome! Daily quest completed today.'
      : 'Mantap! Misi harian selesai hari ini.';
  String get dailyQuestDone =>
      _en ? 'Daily Quest Completed' : 'Misi Harian Selesai';
  String get dailyQuestPending =>
      _en ? 'Light Daily Quest' : 'Misi Harian Ringan';

  // Daily Trend Scrub Chart
  String get dailyTrendTitle =>
      _en ? 'Daily Spending Trend' : 'Tren Pengeluaran Harian';
  String get dailyTrendHint => _en
      ? 'Drag across the chart to inspect each day'
      : 'Geser jari pada grafik untuk cek tiap hari';
  String get dailyTrendAvgHidden => _en
      ? 'Average line Rp ••••/day'
      : 'Garis rata-rata Rp ••••/hari';
  String dailyTrendAvg(String formatted) => _en
      ? 'Average $formatted/day'
      : 'Rata-rata $formatted/hari';
  String get dailyTrendToday => _en ? 'Today' : 'Hari ini';

  // Financial Health Score Card
  String get healthScoreTitle =>
      _en ? 'Financial Health Score' : 'Skor Kesehatan Finansial';
  String get healthScoreSavings => _en ? 'Savings Ratio' : 'Rasio Tabungan';
  String get healthScoreBudget => _en ? 'Budget Adherence' : 'Kepatuhan Budget';
  String get healthScoreStability =>
      _en ? 'Daily Stability' : 'Kestabilan Harian';

  // Low Balance Encouragement Card
  String lowBalanceDaysLeft(int days, int paydayDay) => _en
      ? 'About $days days left until payday ($paydayDay).'
      : 'Kurang lebih $days hari lagi menuju tanggal gajian ($paydayDay).';

  // Month Compare Card
  String get monthCompareTitle =>
      _en ? 'Compare Two Months' : 'Bandingkan Dua Bulan';
  String get monthCompareBase => _en ? 'Base Month' : 'Bulan Acuan';
  String get monthCompareTarget => _en ? 'Compare With' : 'Pembanding';
  String get monthCompareEmpty => _en
      ? 'No expenses to compare between these two months yet.'
      : 'Belum ada pengeluaran untuk dibandingkan di kedua bulan ini.';
  String get monthCompareHidden => _en
      ? 'Spending difference hidden'
      : 'Selisih pengeluaran disembunyikan';
  String get monthCompareEqual => _en
      ? 'Both months have the exact same spending'
      : 'Pengeluaran kedua bulan sama persis';
  String monthCompareDiff(bool isMore, String formatted) => _en
      ? '${isMore ? 'Up' : 'Down'} $formatted'
      : '${isMore ? 'Naik' : 'Turun'} $formatted';

  // Mood Breakdown Card
  String get moodBreakdownTitle =>
      _en ? 'Spending Mood' : 'Suasana Hati Pengeluaran';
  String get moodBreakdownEmpty => _en
      ? 'Pick a mood when logging expenses to see your impulse spending share this month.'
      : 'Pilih mood saat mencatat pengeluaran untuk lihat porsi "Lapar Mata" bulan ini.';

  // Spending Clock Card
  String get spendingClockTitle =>
      _en ? 'Peak Spending Hours' : 'Peta Jam Rawan Jajan';

  // Mihuu Wrapped Screen
  String wrappedSavedPng(String fileName) => _en
      ? 'Recap card saved: $fileName'
      : 'Kartu rekap disimpan: $fileName';
  String get wrappedSaveFailed => _en
      ? 'Failed to save card image. Please try again.'
      : 'Gagal menyimpan gambar kartu. Coba lagi ya.';
  String get wrappedCopied => _en
      ? 'Summary copied to clipboard!'
      : 'Ringkasan disalin ke clipboard!';
  String wrappedSubtitle(String monthLabel) =>
      _en ? 'Sweet recap for $monthLabel' : 'Rekap manis $monthLabel';
  String get wrappedLoadError => _en
      ? 'Recap could not be loaded. Please try again later.'
      : 'Rekap belum bisa dimuat. Coba lagi nanti ya.';
  String get wrappedTabSavings =>
      _en ? 'This Month Balance' : 'Selisih Bulan Ini';
  String get wrappedSavingsNegTitle =>
      _en ? 'Slightly Over' : 'Tekor tipis';
  String wrappedSavingsPosSub(String income, String expense) => _en
      ? 'Income $income minus expenses $expense.'
      : 'Pemasukan $income dikurangi pengeluaran $expense.';
  String get wrappedSavingsNegSub => _en
      ? 'Expenses were slightly higher than income this month. Keep going next month!'
      : 'Pengeluaran sedikit lebih besar dari pemasukan bulan ini. Semangat bulan depan!';
  String get wrappedTopCatEyebrow => _en ? 'Top Category' : 'Kategori Juara';
  String wrappedTopCatSub(String amount, String monthLabel) => _en
      ? 'A total of $amount spent in this category during $monthLabel.'
      : 'Total $amount dihabiskan di kategori ini sepanjang $monthLabel.';
  String wrappedTopCatShare(int percent) =>
      _en ? '$percent% of total expenses' : '$percent% dari total pengeluaran';
  String get wrappedTopCatEmpty => _en
      ? 'No expenses recorded this month yet.'
      : 'Belum ada pengeluaran tercatat di bulan ini.';
  String get wrappedImpulsiveEyebrow =>
      _en ? 'Impulse Moments' : 'Lapar Mata';
  String wrappedImpulsiveValue(int count) =>
      _en ? '${count}x entries' : '${count}x jajan';
  String get wrappedImpulsiveZeroTitle =>
      _en ? 'Zero impulse buys!' : 'Bebas lapar mata!';
  String wrappedImpulsiveSub(String amount) => _en
      ? 'Total $amount from impulse buys. That is okay once in a while!'
      : 'Total $amount dari jajan impulsif. Nggak apa-apa, sesekali boleh kok!';
  String get wrappedImpulsiveEmpty => _en
      ? 'So clean! No impulse-tagged transactions this month.'
      : 'Wih bersih banget! Belum ada transaksi bertanda "Lapar Mata" bulan ini.';
  String get wrappedNoteEyebrow => _en ? 'Note for You' : 'Pesan untukmu';
  String wrappedNoteValue(int count) =>
      _en ? '$count neat entries' : '$count catatan rapi';
  String wrappedLetterSalutation(String name) =>
      _en ? 'Dear $name,' : 'Hai $name,';
  String get wrappedLetterSignOff =>
      _en ? 'With purrs, Mihuu' : 'Peluk hangat, Mihuu';
  String wrappedRecapHeader(String monthLabel) => _en
      ? 'MIHUU RECAP • ${monthLabel.toUpperCase()}'
      : 'MIHUU REKAP • ${monthLabel.toUpperCase()}';
  String get wrappedStatStreak => _en ? 'Logging Streak' : 'Streak Mencatat';
  String wrappedDays(int days) => _en ? '$days days' : '$days hari';
  String get wrappedStatNoSpend => 'No-Spend Day';
  String get wrappedStatTopCat => _en ? 'Top Category' : 'Kategori Juara';
  String get wrappedStatNetSaved => _en ? 'Net Savings' : 'Selisih Bersih';
  String get wrappedHidden => 'Rp••••••';
  String get wrappedFooter => _en
      ? 'Tracked neatly 100% offline with Mihuu'
      : 'Dicatat rapi 100% offline dengan Mihuu';
  String get wrappedHideAmounts =>
      _en ? 'Hide amounts' : 'Sembunyikan nominal';
  String get wrappedShowAmounts => _en ? 'Show amounts' : 'Tampilkan nominal';
  String get wrappedSaving => _en ? 'Saving...' : 'Menyimpan...';
  String get wrappedSavePng => _en ? 'Save PNG' : 'Simpan';
  String get wrappedShare => _en ? 'Share' : 'Bagikan';
  String wrappedShareText({
    required String monthLabel,
    required int streakDays,
    required int noSpendDays,
    required String topCategoryName,
    required bool hideAmounts,
    required String formattedNetSaved,
  }) {
    final amountLine = hideAmounts
        ? (_en
            ? 'Amounts hidden (Privacy Mode)'
            : 'Nominal disembunyikan (Mode Privasi)')
        : (_en
            ? 'Net savings $formattedNetSaved'
            : 'Tabungan bersih $formattedNetSaved');
    return _en
        ? 'Mihuu Recap $monthLabel\n'
            '• Logging streak: $streakDays days\n'
            '• No-Spend Day: $noSpendDays days\n'
            '• Top category: $topCategoryName\n'
            '• $amountLine'
        : 'Rekap Mihuu $monthLabel\n'
            '• Streak mencatat: $streakDays hari\n'
            '• No-Spend Day: $noSpendDays hari\n'
            '• Kategori juara: $topCategoryName\n'
            '• $amountLine';
  }

  // Backup freshness pill
  String get backupFreshnessNever => _en
      ? 'Never backed up • Tap to secure data'
      : 'Belum pernah backup • Ketuk untuk amankan data';
  String get backupFreshnessToday => _en
      ? 'Data safe • Backed up today'
      : 'Data aman • Backup hari ini';
  String backupFreshnessStale(int daysAgo) => _en
      ? '$daysAgo days without backup • Export now'
      : 'Sudah $daysAgo hari belum backup • Yuk ekspor';
  String backupFreshnessSafe(int daysAgo) => _en
      ? 'Data safe • Backed up $daysAgo days ago'
      : 'Data aman • Backup $daysAgo hari lalu';

  // Dashboard balance deck
  String get dashboardBalanceThisMonth =>
      _en ? 'Summary This Month' : 'Ringkasan Bulan Ini';

  // Low balance encouragement messages
  String lowBalanceEncouragementMessage(int day) {
    final messages = _en
        ? const [
            'End of the month is tough, but you are doing great making it this far!',
            'A low balance is not failure—you are just in pro-level saving mode.',
            'Take a deep breath. Slowly until payday, you got this!',
            'Mihuu cat is proud of you for staying tidy tracking even when the balance is calm.',
          ]
        : const [
            'Akhir bulan memang menantang, tapi kamu hebat udah bertahan sejauh ini!',
            'Saldo tipis bukan gagal—kamu cuma lagi melewati fase hemat level pro.',
            'Tarik napas dulu ya. Pelan-pelan sampai tanggal gajian, kamu pasti bisa!',
            'Kucing Mihuu bangga sama kamu yang tetap rapi mencatat meski saldo lagi kalem.',
          ];
    return messages[day % messages.length];
  }

  // Cashflow runway messages
  String runwayNoDataMessage(int windowDays) => _en
      ? 'Not enough expenses in the last $windowDays days to estimate balance runway.'
      : 'Belum ada cukup pengeluaran $windowDays hari terakhir untuk hitung umur saldo.';
  String get runwayEmptyBalanceMessage => _en
      ? 'Your balance is empty or negative. Time to slow down spending.'
      : 'Saldo sudah habis atau minus nih. Saatnya rem jajan dulu ya.';
  String get runwayTinyExpenseMessage => _en
      ? 'Spending is still very small, your balance is super safe!'
      : 'Pengeluaran masih sangat kecil, saldo aman banget!';
  String get runwayZeroDaysMessage => _en
      ? 'At your current spending pace, your balance may run out today.'
      : 'Dengan ritme jajan sekarang, saldo kemungkinan habis hari ini.';
  String get runwayMoreThanYearMessage => _en
      ? 'At your current spending pace, your balance can last more than 1 year.'
      : 'Dengan ritme jajan sekarang, saldo cukup untuk lebih dari 1 tahun lagi.';
  String runwayDaysLeftMessage(int daysLeft, String dateLabel) => _en
      ? 'At your current spending pace, your balance lasts $daysLeft more days (until $dateLabel).'
      : 'Dengan ritme jajan sekarang, saldo cukup untuk $daysLeft hari lagi (sampai $dateLabel).';

  // Daily micro quest catalog
  ({String title, String subtitle}) dailyQuestItem(String id) {
    return switch (id) {
      'tumbler' => _en
          ? (
              title: 'Bring your own tumbler today',
              subtitle: 'Save on bottled water and help the planet.',
            )
          : (
              title: 'Bawa tumbler minum sendiri hari ini',
              subtitle: 'Hemat beli air kemasan sekaligus ramah bumi.',
            ),
      'log_before_9' => _en
          ? (
              title: 'Log expenses before 9 PM',
              subtitle: 'So no small snacks slip past your records.',
            )
          : (
              title: 'Catat pengeluaran sebelum jam 9 malam',
              subtitle: 'Biar nggak ada jajan kecil yang terlewat.',
            ),
      'check_coins' => _en
          ? (
              title: 'Check loose coins in your bag',
              subtitle: 'Who knows, there might be treasure for parking!',
            )
          : (
              title: 'Cek uang receh terselip di tas',
              subtitle: 'Siapa tahu ada harta karun buat bayar parkir!',
            ),
      'pack_lunch' => _en
          ? (
              title: 'Pack lunch or cook something simple today',
              subtitle: 'Happy wallet, comfy stomach.',
            )
          : (
              title: 'Bawa bekal atau masak simpel sekali hari ini',
              subtitle: 'Dompet senang, perut juga tetap nyaman.',
            ),
      'no_delivery_fee' => _en
          ? (
              title: 'Skip food delivery fees today',
              subtitle: 'A short walk to grab food is healthy too.',
            )
          : (
              title: 'Skip ongkir ojol hari ini',
              subtitle: 'Jalan sebentar beli makan sendiri juga sehat.',
            ),
      'review_subs' => _en
          ? (
              title: 'Review 1 rarely used subscription',
              subtitle: 'No need to cancel right away, just be aware.',
            )
          : (
              title: 'Cek 1 langganan yang jarang dipakai',
              subtitle: 'Tidak perlu langsung batal, cukup sadar dulu.',
            ),
      'save_small' => _en
          ? (
              title: 'Set aside at least Rp5,000 for savings',
              subtitle: 'Small consistent coins eventually become a hill.',
            )
          : (
              title: 'Sisihkan minimal Rp5.000 ke tabungan',
              subtitle: 'Receh kecil yang konsisten lama-lama jadi bukit.',
            ),
      'pause_cart' => _en
          ? (
              title: 'Pause online cart checkout for 24 hours',
              subtitle: 'Check again tomorrow if you really need it.',
            )
          : (
              title: 'Tunda checkout keranjang online 24 jam',
              subtitle: 'Besok cek lagi apakah masih benar-benar butuh.',
            ),
      'home_coffee' => _en
          ? (
              title: 'Brew your own coffee or tea today',
              subtitle: 'Nice way to save Rp20,000–Rp35,000 a day.',
            )
          : (
              title: 'Seduh kopi atau teh sendiri hari ini',
              subtitle: 'Lumayan hemat Rp20.000–Rp35.000 sehari.',
            ),
      'clean_wallet' => _en
          ? (
              title: 'Tidy up old receipts in your wallet',
              subtitle: 'Scan any that have not been logged yet.',
            )
          : (
              title: 'Rapikan struk lama di dalam dompet',
              subtitle: 'Sekalian scan kalau ada yang belum tercatat.',
            ),
      'compare_price' => _en
          ? (
              title: 'Check unit prices before buying daily needs',
              subtitle: 'Bigger is not always cheaper per gram.',
            )
          : (
              title: 'Cek harga satuan sebelum beli kebutuhan harian',
              subtitle: 'Lebih besar belum tentu lebih murah per gram.',
            ),
      'walk_short' => _en
          ? (
              title: 'Walk for short distances today',
              subtitle: 'Save fuel and feel fresher.',
            )
          : (
              title: 'Jalan kaki untuk jarak dekat hari ini',
              subtitle: 'Hemat bensin & bikin badan lebih segar.',
            ),
      'thank_yourself' => _en
          ? (
              title: 'Appreciate 1 smart saving choice this week',
              subtitle: 'Managing finances is a marathon, not a sprint.',
            )
          : (
              title: 'Apresiasi 1 keputusan hematmu minggu ini',
              subtitle: 'Menjaga keuangan itu maraton, bukan sprint.',
            ),
      'top_merchant_check' => _en
          ? (
              title: 'Peek at your Top Merchant list this month',
              subtitle: 'Spot the places calling your wallet the most.',
            )
          : (
              title: 'Intip daftar Top Merchant bulan ini',
              subtitle: 'Kenali tempat yang paling sering manggil dompetmu.',
            ),
      _ => (title: id, subtitle: ''),
    };
  }

  // Backup & Restore screen
  String get backupTitle => _en ? 'Backup & Restore' : 'Backup & Restore';
  String get backupSubtitle =>
      _en ? 'Safely back up local data' : 'Cadangkan data lokal dengan aman';
  String get backupPickFolderTitle => _en
      ? 'Choose Mihuu Auto-Backup Folder'
      : 'Pilih Folder Auto-Backup Mihuu';
  String get backupFolderUpdatedToast => _en
      ? 'Backup folder updated successfully.'
      : 'Folder backup berhasil diperbarui.';
  String backupIntervalLabel(int days) {
    return switch (days) {
      1 => _en ? 'Daily' : 'Harian',
      3 => _en ? 'Every 3 days' : 'Tiap 3 hari',
      7 => _en ? 'Weekly' : 'Mingguan',
      14 => _en ? '2 Weeks' : '2 Minggu',
      30 => _en ? 'Monthly' : 'Bulanan',
      _ => _en ? 'Every $days days' : 'Tiap $days hari',
    };
  }

  String get backupAutoTitle =>
      _en ? 'Scheduled Local Auto-Backup' : 'Auto-Backup Lokal Berkala';
  String get backupActive => _en ? 'On' : 'Aktif';
  String get backupOff => _en ? 'Off' : 'Mati';
  String get backupAutoDesc => _en
      ? 'Automatically saves JSON backup copies with a rotation of up to 3 latest versions to save storage.'
      : 'Menyimpan salinan cadangan JSON secara otomatis dengan rotasi maksimal 3 versi terakhir agar hemat penyimpanan.';
  String get backupScheduleLabel => _en ? 'Backup schedule' : 'Jadwal backup';
  String get backupLocationLabel =>
      _en ? 'Storage location' : 'Lokasi penyimpanan';
  String get backupDefaultLocation => _en
      ? 'App internal folder (default)'
      : 'Folder internal aplikasi (default)';
  String get backupPickFolderButton => _en ? 'Choose Folder' : 'Pilih Folder';
  String get backupDefaultButton => _en ? 'Default' : 'Default';
  String backupLastAutoLabel(String formatted) => _en
      ? 'Last auto-backup: $formatted'
      : 'Backup otomatis terakhir: $formatted';
  String get backupRunAutoNow =>
      _en ? 'Create Auto-Backup Now' : 'Buat Auto-Backup Sekarang';
  String backupSavedVersions(int count) =>
      _en ? 'Saved Versions ($count/3)' : 'Versi Tersimpan ($count/3)';
  String get backupRestoreButton => _en ? 'Restore' : 'Pulihkan';
  String get backupRestoreVersionTitle =>
      _en ? 'Restore this version?' : 'Pulihkan versi ini?';
  String backupRestoreVersionMessage(String fileName) => _en
      ? 'Current data will be replaced with $fileName.'
      : 'Data saat ini akan diganti dengan $fileName.';
  String get backupManualTitle =>
      _en ? 'Manual Backup (JSON)' : 'Cadangan Manual (JSON)';
  String get backupManualDesc => _en
      ? 'Saves all categories, cards, transactions, budgets, savings goals, recurring schedules, and templates into one local JSON file.'
      : 'Menyimpan seluruh kategori, kartu, transaksi, budget, celengan, jadwal rutin, dan template ke satu file JSON lokal.';
  String get backupExportJsonButton =>
      _en ? 'Export JSON Backup' : 'Ekspor Backup JSON';
  String get backupRestoreFileButton =>
      _en ? 'Restore from JSON File' : 'Pulihkan dari File JSON';
  String get backupRestoreConfirmTitle =>
      _en ? 'Restore data from backup?' : 'Pulihkan data dari backup?';
  String get backupRestoreConfirmMessage => _en
      ? 'Current data will be replaced with the selected JSON backup file.'
      : 'Data saat ini akan diganti dengan isi file backup JSON yang dipilih.';
  String get backupImportTitle =>
      _en ? 'Import Bank / E-Wallet Statement' : 'Impor Mutasi Bank / E-Wallet';
  String get backupImportDesc => _en
      ? 'Scan exported CSV or PDF statements offline to turn them into ready-to-save transaction drafts.'
      : 'Pindai file ekspor mutasi CSV atau PDF secara offline untuk dijadikan draf transaksi siap simpan.';
  String get backupOpenImportButton =>
      _en ? 'Open Statement Import' : 'Buka Impor Mutasi';
  String get backupCsvTitle =>
      _en ? 'Monthly Report (CSV / Excel)' : 'Laporan Bulanan (CSV / Excel)';
  String backupCsvDesc(int month, int year) => _en
      ? 'Export transactions for $month/$year into a clean CSV format for Excel or Google Sheets.'
      : 'Ekspor transaksi bulan $month/$year ke format CSV yang rapi dibuka di Excel atau Google Sheets.';
  String get backupExportCsvButton =>
      _en ? 'Export This Month CSV' : 'Ekspor CSV Bulan Ini';

  // --- Budget Form (Add & Edit) ---
  String get budgetPeriodDaily => _en ? 'Daily' : 'Harian';
  String get budgetPeriodMonthly => _en ? 'Monthly' : 'Bulanan';
  String get budgetPeriodYearly => _en ? 'Yearly' : 'Tahunan';
  String get budgetPeriodCustom => _en ? 'Custom' : 'Custom';
  String get budgetTitleLabel => _en ? 'Budget Title *' : 'Judul Budget *';
  String get budgetTitleHint =>
      _en ? 'e.g. Monthly Food & Snacks' : 'Contoh: Makan & Jajan Bulanan';
  String get budgetNoteLabel => _en ? 'Note (optional)' : 'Catatan (opsional)';
  String get budgetNoteHint => _en
      ? 'Write a reminder or small goal...'
      : 'Tulis pengingat atau target kecil...';
  String get budgetIconLabel => _en ? 'Budget Icon' : 'Ikon Budget';
  String get budgetColorLabel => _en ? 'Budget Color' : 'Warna Budget';
  String get budgetColorCustom => _en ? 'Custom' : 'Kustom';
  String get budgetCustomColorTitle =>
      _en ? 'Pick Custom Color' : 'Pilih Warna Kustom';
  String get budgetCustomColorHeading =>
      _en ? 'Color Wheel & Hex Code' : 'Roda Warna & Kode Hex';
  String get budgetCustomColorSubheading =>
      _en ? 'Slide to pick a shade' : 'Geser untuk memilih gradasi';
  String get budgetUseColor => _en ? 'Use Color' : 'Pakai Warna';
  String get budgetPickCategoriesLabel =>
      _en ? 'Categories *' : 'Kategori *';
  String get budgetPickCategoriesHint =>
      _en ? 'Select one or more' : 'Bisa pilih beberapa';
  String get budgetExpenseCategoriesLabel =>
      _en ? 'Expense Category' : 'Kategori Pengeluaran';
  String get budgetCategoriesLoadError =>
      _en ? 'Failed to load categories.' : 'Kategori belum bisa dimuat.';
  String get budgetNoExpenseCategories =>
      _en ? 'No expense categories yet.' : 'Belum ada kategori pengeluaran.';
  String get budgetAddCategory => _en ? 'Add category' : 'Tambah kategori';
  String get budgetLimitAmountLabel =>
      _en ? 'Limit Amount (Rp) *' : 'Batas Nominal (Rp) *';
  String get budgetPeriodLabel => _en ? 'Budget Period' : 'Periode Budget';
  String get budgetDateRangeLabel => _en ? 'Date Range' : 'Rentang Tanggal';
  String get budgetCustomDaysLabel => _en ? 'Number of Days' : 'Jumlah Hari';
  String get budgetRepeatDaysLabel =>
      _en ? 'Repeat every how many days?' : 'Ulang setiap berapa hari?';
  String get budgetRepeatDaysHint => _en ? 'e.g. 7 or 14' : 'Mis. 7 atau 14';
  String get budgetActivePeriodLabel =>
      _en ? 'Active Period (optional)' : 'Masa Aktif (opsional)';
  String budgetMonthOf(String monthLabel) =>
      _en ? 'Month of $monthLabel' : 'Bulan $monthLabel';
  String get budgetSetRange => _en ? 'Set range' : 'Atur rentang';
  String get budgetStartLabel => _en ? 'Start' : 'Mulai';
  String get budgetEndLabel => _en ? 'End' : 'Selesai';
  String get budgetStartDateTitle => _en ? 'Start date' : 'Tanggal mulai';
  String get budgetEndDateTitle => _en ? 'End date' : 'Tanggal selesai';
  String get budgetSaveChanges => _en ? 'Save Changes' : 'Simpan Perubahan';
  String get budgetDailyLimitLabel => _en ? 'Daily Limit (Rp)' : 'Batas Harian (Rp)';
  String get budgetMonthlyLimitLabel =>
      _en ? 'Monthly Limit (Rp)' : 'Batas Bulanan (Rp)';
  String get budgetYearlyLimitLabel =>
      _en ? 'Yearly Limit (Rp)' : 'Batas Tahunan (Rp)';
  String budgetCustomDaysLimitLabel(int days) =>
      _en ? 'Limit per $days Days (Rp)' : 'Batas per $days Hari (Rp)';
  String budgetMonthlyEquivalent(String amount) =>
      _en ? 'Equals $amount / month' : 'Setara $amount / bulan';
  String get budgetErrorTitleEmpty =>
      _en ? 'Budget title is required.' : 'Judul budget wajib diisi ya.';
  String get budgetErrorNoCategory =>
      _en ? 'Pick at least 1 category first.' : 'Pilih minimal 1 kategori dulu ya.';
  String get budgetErrorNoSingleCategory =>
      _en ? 'Pick a category first.' : 'Pilih kategori dulu ya.';
  String get budgetErrorInvalidAmount => _en
      ? 'Budget amount must be greater than 0.'
      : 'Nominal budget harus lebih dari 0.';
  String get budgetErrorInvalidAmountRp => _en
      ? 'Enter a budget amount greater than Rp0.'
      : 'Masukkan nominal budget lebih dari Rp0.';
  String get budgetErrorInvalidDays =>
      _en ? 'Custom days must be at least 1.' : 'Jumlah hari custom minimal 1.';
  String get budgetErrorInvalidRange => _en
      ? 'Pick start and end dates first.'
      : 'Pilih tanggal mulai dan selesai dulu ya.';
  String get budgetSaveFailed => _en
      ? 'Sorry, could not save budget. Please try again.'
      : 'Maaf, budget belum bisa disimpan. Coba lagi ya.';
  String get budgetUpdatedToast =>
      _en ? 'Budget updated!' : 'Budget diperbarui!';
  String get budgetCreatedToast =>
      _en ? 'New budget saved!' : 'Budget baru disimpan!';
  String budgetPeriodSavedToast(String periodLabel) => _en
      ? '$periodLabel budget saved.'
      : 'Budget ${periodLabel.toLowerCase()} tersimpan.';
  String budgetCopyFromPrevious(String prevMonthLabel) => _en
      ? 'Copy from $prevMonthLabel'
      : 'Salin dari $prevMonthLabel';
  String budgetCopiedToast(int count) => _en
      ? '$count budgets copied from last month.'
      : '$count budget disalin dari bulan lalu.';
  String budgetSplitPortionOf(String total) => _en
      ? 'Split portion of $total'
      : 'Porsi split dari $total';

  // Financial Health Score (labels & insights)
  String healthScoreLabel(int total) {
    if (total >= 80) return _en ? 'Very Healthy' : 'Sangat Sehat';
    if (total >= 65) return _en ? 'Healthy' : 'Sehat';
    if (total >= 45) return _en ? 'Fairly Stable' : 'Cukup Stabil';
    return _en ? 'Needs a Hug' : 'Butuh Pelukan';
  }

  String healthScoreInsight(int total) {
    if (total >= 80) {
      return _en
          ? 'Your financial rhythm is steady & frugal. Keep it up!'
          : 'Ritme keuanganmu stabil & hemat. Pertahankan ya!';
    }
    if (total >= 65) {
      return _en
          ? 'Doing great! A little more and month-end will feel lighter.'
          : 'Sudah bagus! Sedikit lagi bisa makin lega di akhir bulan.';
    }
    if (total >= 45) {
      return _en
          ? 'Fairly steady. Check your biggest category to ease things up.'
          : 'Lumayan terjaga. Cek kategori terbesar biar makin ringan.';
    }
    return _en
        ? 'This month feels tight. Slowly tidy up your budget next week.'
        : 'Bulan ini agak padat ya. Pelan-pelan rapikan budget minggu depan.';
  }

  // Spending Clock (bucket labels & insights)
  String spendingClockBucketLabel(String rawLabel) {
    switch (rawLabel) {
      case 'Pagi':
        return _en ? 'Morning' : 'Pagi';
      case 'Siang':
        return _en ? 'Noon' : 'Siang';
      case 'Sore':
        return _en ? 'Afternoon' : 'Sore';
      case 'Malam':
        return _en ? 'Evening' : 'Malam';
      case 'Larut':
        return _en ? 'Late Night' : 'Larut';
      default:
        return rawLabel;
    }
  }

  String spendingClockInsight({
    required int totalTransactions,
    String? peakBucketRawLabel,
    String? peakRangeLabel,
    int? peakHour,
  }) {
    if (totalTransactions == 0 || peakBucketRawLabel == null) {
      return _en
          ? 'Record a few expenses first to see your peak spending hours.'
          : 'Catat beberapa pengeluaran dulu untuk melihat jam rawan jajanmu.';
    }
    if (peakBucketRawLabel == 'Larut') {
      return _en
          ? 'Watch out for late-night spending after 10 PM ($peakRangeLabel).'
          : 'Rawan belanja lewat jam 10 malam nih ($peakRangeLabel).';
    }
    if (peakBucketRawLabel == 'Sore') {
      return _en
          ? 'Most snacks happen between 15.00–17.59. Try packing a budget-friendly snack.'
          : 'Paling sering jajan pukul 15.00–17.59. Coba siapkan camilan hemat ya.';
    }
    final hh = (peakHour ?? 0).toString().padLeft(2, '0');
    final localizedBucket = spendingClockBucketLabel(peakBucketRawLabel);
    return _en
        ? 'Your spending peaks in the $localizedBucket (around $hh:00).'
        : 'Puncak pengeluaranmu di waktu $localizedBucket (sekitar pukul $hh.00).';
  }

  // Feature Hub
  String get featureHubTitle =>
      _en ? 'All Features & Tools' : 'Semua Fitur & Alat';
  String get featureHubSubtitle => _en
      ? 'Daily helpers, shopping, goals & insights'
      : 'Alat bantu harian, belanja, target & wawasan';
  String get featureHubSearchHint => _en
      ? 'Search features (arisan, promo, vault...)'
      : 'Cari fitur (arisan, promo, brankas...)';
  String featureHubNotFound(String query) => _en
      ? 'Feature "$query" not found.'
      : 'Fitur "$query" belum ketemu.';

  // Security & Privacy Lock
  String get privacyLockScreenTitle => _en ? 'Privacy Lock' : 'Kunci Privasi';
  String get privacyLockScreenSubtitle => _en
      ? 'Protect your balance and notes when someone borrows your phone'
      : 'Lindungi saldo dan catatanmu saat HP dipinjam';
  String get privacyPinActiveTitle =>
      _en ? 'PIN Lock Active' : 'Kunci PIN Aktif';
  String get privacyPinSetupTitle => _en ? 'Set New PIN' : 'Atur PIN Baru';
  String get privacyPinChangeLabel =>
      _en ? 'Change PIN (4 or 6 digits)' : 'Ganti PIN (4 atau 6 digit)';
  String get privacyPinLabel =>
      _en ? 'PIN (4 or 6 digits)' : 'PIN (4 atau 6 digit)';
  String get privacyPinHint => _en ? 'e.g. 1234' : 'Mis. 1234';
  String get privacyPinInvalidError => _en
      ? 'PIN must be 4 or 6 digits.'
      : 'PIN harus 4 atau 6 digit angka ya.';
  String get privacyPinSavedToast =>
      _en ? 'PIN lock enabled!' : 'Kunci PIN berhasil diaktifkan!';
  String get privacyPinSaveNewButton =>
      _en ? 'Save New PIN' : 'Simpan PIN Baru';
  String get privacyPinEnableButton =>
      _en ? 'Enable PIN Lock' : 'Aktifkan Kunci PIN';
  String get privacyLockDisableButton =>
      _en ? 'Disable Privacy Lock' : 'Matikan Kunci Privasi';
  String get privacyLockDisabledToast =>
      _en ? 'Privacy lock disabled.' : 'Kunci privasi dimatikan.';
  String get privacyBiometricTitle =>
      _en ? 'Fingerprint / Biometrics' : 'Sidik Jari / Biometrik';
  String get privacyBiometricDesc => _en
      ? 'Unlock Mihuu faster using device biometrics.'
      : 'Buka Mihuu lebih cepat pakai biometrik perangkat.';
  String get privacyStatusOn => _en ? 'On' : 'Aktif';
  String get privacyStatusOff => _en ? 'Off' : 'Mati';
  String get privacyGracePeriodTitle =>
      _en ? 'Smart PIN Grace Period' : 'Jeda Kunci PIN Pintar';
  String get privacyGracePeriodDesc => _en
      ? 'When to ask for PIN again after briefly switching apps (e.g. copying from mobile banking).'
      : 'Kapan PIN diminta ulang saat pindah aplikasi sementara (mis. salin dari m-banking).';
  String get privacyShieldTitle =>
      _en ? 'Auto-Blur in Recent Apps' : 'Sensor Otomatis di Recent Apps';
  String get privacyShieldDesc => _en
      ? 'Hide Mihuu preview when switching apps.'
      : 'Tutup pratinjau Mihuu saat berpindah aplikasi.';
  String get privacyAuditLogTitle =>
      _en ? 'Local PIN Access Log' : 'Log Akses PIN Lokal';
  String get privacyAuditLogClear => _en ? 'Clear' : 'Bersihkan';
  String get privacyAuditLogClearedToast =>
      _en ? 'Access log cleared.' : 'Log akses dibersihkan.';
  String get privacyAuditLogEmpty => _en
      ? 'No PIN access history yet. All logs are stored 100% locally on your device.'
      : 'Belum ada riwayat akses PIN. Semua log disimpan 100% lokal di perangkatmu.';
  String privacyGracePeriodLabel(String key) => switch (key) {
        'immediate' => _en ? 'Immediately' : 'Langsung',
        'sec30' => _en ? '30 seconds' : '30 detik',
        'min1' => _en ? '1 minute' : '1 menit',
        'min5' => _en ? '5 minutes' : '5 menit',
        _ => key,
      };
  String privacyAuditEventLabel(String key) => switch (key) {
        'unlocked_pin' => _en ? 'Unlocked with PIN' : 'Terbuka dengan PIN',
        'unlocked_biometric' =>
          _en ? 'Unlocked with Biometrics' : 'Terbuka dengan Biometrik',
        'failed_pin' => _en ? 'Failed PIN attempt' : 'Percobaan PIN gagal',
        'app_locked' => _en ? 'App locked' : 'Aplikasi dikunci',
        _ => key,
      };
  String get appLockTitle => _en ? 'Mihuu Locked' : 'Mihuu Terkunci';
  String get appLockSubtitle => _en
      ? 'Enter your PIN to view your notes'
      : 'Masukkan PIN untuk melihat catatanmu';
  String get appLockWrongPin =>
      _en ? 'Wrong PIN, please try again.' : 'PIN salah, coba lagi ya.';
  String get appLockShieldSubtitle => _en
      ? 'Your notes are safe & stored locally'
      : 'Catatanmu aman & tersimpan lokal';
  String get appLockBiometricReason => _en
      ? 'Unlock Mihuu to view your financial notes'
      : 'Buka kunci Mihuu untuk melihat catatan keuanganmu';

  // Categories
  String get categoriesScreenTitle =>
      _en ? 'Manage Categories' : 'Kelola Kategori';
  String get categoriesScreenSubtitle => _en
      ? 'Add, edit icons, colors, and category descriptions'
      : 'Tambah, ubah ikon, warna, dan deskripsi kategori';
  String get categoriesAddTooltip =>
      _en ? 'Add category' : 'Tambah kategori';
  String get categoriesDeleteTooltip =>
      _en ? 'Delete category' : 'Hapus kategori';
  String categoriesDeleteTitle(String name) =>
      _en ? 'Delete "$name"?' : 'Hapus "$name"?';
  String get categoriesDeleteMessage => _en
      ? 'This custom category will be deleted if not used in any transaction, budget, or template.'
      : 'Kategori kustom ini akan dihapus jika belum dipakai di transaksi, budget, atau template.';
  String get categoriesDeleteConfirm => _en ? 'Delete' : 'Hapus';
  String categoriesDeletedToast(String name) =>
      _en ? 'Category "$name" deleted.' : 'Kategori "$name" dihapus.';
  String get categoriesExpenseTab => _en ? 'Expense' : 'Pengeluaran';
  String get categoriesIncomeTab => _en ? 'Income' : 'Pemasukan';
  String get categoriesLoadError => _en
      ? 'Failed to load categories. Please try reopening.'
      : 'Gagal memuat daftar kategori. Coba buka ulang ya.';
  String get categoriesEmpty => _en
      ? 'No categories in this tab yet.'
      : 'Belum ada kategori di tab ini.';
  String get categoriesAddButton =>
      _en ? 'Add Category' : 'Tambah Kategori';
  String get categoriesDefaultBadge => _en ? 'Default' : 'Bawaan';
  String get categoriesTapToAddDesc => _en
      ? 'Tap to add a description'
      : 'Ketuk untuk menambahkan deskripsi';
  String get categoryFormEditTitle =>
      _en ? 'Edit Category' : 'Ubah Kategori';
  String get categoryFormAddTitle =>
      _en ? 'Add Category' : 'Tambah Kategori';
  String get categoryFormSubtitle => _en
      ? 'Set the name, description, icon, and color.'
      : 'Atur nama, deskripsi, ikon, dan warna kategori.';
  String get categoryFormCloseTooltip => _en ? 'Close' : 'Tutup';
  String get categoryFormNameRequired =>
      _en ? 'Please enter a category name first.' : 'Isi nama kategori dulu ya.';
  String get categoryFormNameLabel =>
      _en ? 'Category Name' : 'Nama Kategori';
  String get categoryFormNameHint => _en
      ? 'e.g. Skincare, Coffee, Pets'
      : 'Contoh: Skincare, Kopi, Hewan Peliharaan';
  String get categoryFormDescLabel =>
      _en ? 'Description (Optional)' : 'Deskripsi (Opsional)';
  String get categoryFormDescHint => _en
      ? 'e.g. Spending for skin & body care'
      : 'Contoh: Pengeluaran untuk perawatan kulit & tubuh';
  String get categoryFormPickIcon => _en ? 'Choose Icon' : 'Pilih Ikon';
  String get categoryFormPickColor => _en ? 'Choose Color' : 'Pilih Warna';
  String get categoryFormSaving => _en ? 'Saving...' : 'Menyimpan...';
  String get categoryFormSaveEdit =>
      _en ? 'Save Changes' : 'Simpan Perubahan';
  String get categoryFormSaveNew =>
      _en ? 'Save Category' : 'Simpan Kategori';
  String get categoryFormUpdatedToast =>
      _en ? 'Category updated.' : 'Kategori diperbarui.';
  String get categoryFormAddedToast =>
      _en ? 'New category added!' : 'Kategori baru ditambahkan!';

  // Wallet Transfer
  String get transferSheetTitle =>
      _en ? 'Wallet Transfer' : 'Transfer Antar Dompet';
  String get transferCashWithdrawalTitle =>
      _en ? 'Cash Withdrawal' : 'Tarik Tunai';
  String get transferFrom => _en ? 'From' : 'Dari';
  String get transferTo => _en ? 'To' : 'Ke';
  String get transferChooseSource =>
      _en ? 'Choose Source Wallet' : 'Pilih Dompet Asal';
  String get transferChooseDestination =>
      _en ? 'Choose Destination Wallet' : 'Pilih Dompet Tujuan';
  String get transferSwapTooltip =>
      _en ? 'Swap source and destination' : 'Tukar dompet asal dan tujuan';
  String get transferNeedsTwoWalletsTitle =>
      _en ? 'Needs at least 2 wallets' : 'Butuh minimal 2 dompet';
  String get transferNeedsTwoWalletsDesc => _en
      ? 'Add one more card or wallet so you can move balances easily.'
      : 'Tambahkan satu kartu atau dompet lagi supaya bisa pindah saldo dengan mudah.';
  String get transferLoadError => _en
      ? 'Could not load wallet list yet.'
      : 'Daftar dompet belum bisa dimuat.';
  String get transferGotIt => _en ? 'Got it' : 'Mengerti';
  String get transferAllChip => _en ? 'All' : 'Semua';
  String get transferAdminFeeLabel =>
      _en ? 'Admin Fee (optional)' : 'Biaya Admin (opsional)';
  String get transferAdminFeeFree => _en ? 'Free' : 'Gratis';
  String get transferAdminFeeHint => _en ? 'Custom fee' : 'Nominal lain';
  String get transferAdminFeeNoteHint => _en
      ? 'Recorded as an expense on the source wallet'
      : 'Dicatat sebagai pengeluaran di dompet asal';
  String get transferDateLabel => _en ? 'Date' : 'Tanggal';
  String get transferTimeLabel => _en ? 'Time' : 'Jam';
  String get transferNoteLabel =>
      _en ? 'Note (optional)' : 'Catatan (opsional)';
  String get transferNoteHint =>
      _en ? 'e.g. Top up e-wallet' : 'Mis. Top up e-wallet';
  String get transferCashWithdrawalNoteHint =>
      _en ? 'e.g. ATM withdrawal' : 'Mis. Tarik tunai ATM';
  String get transferBalancePreviewLabel =>
      _en ? 'Balance Preview' : 'Pratinjau Saldo';
  String get transferTotalDebitLabel =>
      _en ? 'Total debited' : 'Total terpotong';
  String get transferInsufficientBalanceWarning => _en
      ? 'Source wallet balance will go below Rp0.'
      : 'Saldo dompet asal akan menjadi kurang dari Rp0.';
  String get transferFavoritesTitle =>
      _en ? 'Favorite Routes' : 'Rute Favorit';
  String get transferSaveRouteTooltip => _en
      ? 'Save or remove favorite route'
      : 'Simpan atau hapus rute favorit';
  String get transferRouteSavedToast => _en
      ? 'Favorite route saved!'
      : 'Rute favorit disimpan!';
  String get transferRouteRemovedToast => _en
      ? 'Favorite route removed.'
      : 'Rute favorit dihapus.';
  String get transferScanProofButton =>
      _en ? 'Scan Proof' : 'Scan Bukti';
  String get transferScanProofReading => _en
      ? 'Reading transfer proof...'
      : 'Membaca bukti transfer...';
  String get transferScanProofSuccess => _en
      ? 'Amount detected from transfer proof!'
      : 'Nominal berhasil terdeteksi dari bukti!';
  String get transferScanProofFailed => _en
      ? 'Could not detect amount clearly. Please fill it manually.'
      : 'Nominal belum terbaca jelas, silakan isi manual ya.';
  String get transferSubmitButton =>
      _en ? 'Record Transfer' : 'Catat Transfer';
  String get transferSubmitCashWithdrawalButton =>
      _en ? 'Record Withdrawal' : 'Catat Tarik Tunai';
  String get transferSavingButton => _en ? 'Saving...' : 'Menyimpan...';
  String transferSuccessToast(String amount) => _en
      ? 'Transfer of $amount recorded!'
      : 'Transfer $amount berhasil dicatat!';
  String transferSuccessWithFeeToast(String amount, String fee) => _en
      ? 'Transfer of $amount + $fee fee recorded!'
      : 'Transfer $amount + biaya admin $fee berhasil dicatat!';
  String get transferErrorSelectBoth => _en
      ? 'Choose both source and destination wallets first.'
      : 'Pilih dompet asal dan tujuan dulu ya.';
  String get transferErrorSameWallet => _en
      ? 'Source and destination wallets cannot be the same.'
      : 'Dompet asal dan tujuan tidak boleh sama.';
  String get transferErrorInvalidAmount => _en
      ? 'Enter a transfer amount greater than Rp0.'
      : 'Masukkan nominal transfer lebih dari Rp0.';
  String get transferErrorCategoriesNotReady => _en
      ? 'Transaction categories are not ready yet.'
      : 'Kategori transaksi belum siap.';
  String get transferErrorSaveFailed => _en
      ? 'Transfer could not be saved yet. Try again.'
      : 'Transfer belum berhasil disimpan. Coba lagi ya.';
  String get transferBadgeLabel => _en ? 'Transfer' : 'Transfer';
  String get paylaterPaymentBadgeLabel =>
      _en ? 'PayLater Payment' : 'Bayar PayLater';
  String get txDetailSyncLabel => _en ? 'Sync' : 'Sinkron';
  String get paylaterPaymentSyncNote =>
      _en ? 'Via PayLater' : 'Via PayLater';
  String get paylaterManageButton => _en ? 'Open PayLater' : 'Buka PayLater';
  String get paylaterInstallmentEditNotice => _en
      ? 'Changing amount, date, card, or tenure will recalculate the PayLater installment schedule.'
      : 'Mengubah nominal, tanggal, kartu, atau tenor akan menghitung ulang jadwal cicilan di PayLater.';
  String get paylaterPaymentEditBlocked => _en
      ? 'PayLater bill payments cannot be edited from the regular transaction form. Open PayLater Detail to manage it.'
      : 'Pembayaran tagihan PayLater tidak bisa diedit dari form transaksi biasa. Buka Detail PayLater untuk mengelolanya.';
  String get transferLinkedSyncNote => _en
      ? 'Editing amount, date, or deleting syncs both wallets.'
      : 'Ubah nominal, tanggal, atau hapus akan sinkron ke kedua dompet.';
  String transferOutgoingTitle(String toName) =>
      _en ? 'Transfer to $toName' : 'Transfer ke $toName';
  String transferIncomingTitle(String fromName) =>
      _en ? 'Transfer from $fromName' : 'Transfer dari $fromName';
  String transferCashWithdrawalOutgoingTitle(String toName) =>
      _en ? 'Cash withdrawal to $toName' : 'Tarik tunai ke $toName';
  String transferCashWithdrawalIncomingTitle(String fromName) =>
      _en ? 'Cash withdrawal from $fromName' : 'Tarik tunai dari $fromName';
  String transferAdminFeeTxTitle(String fromName, String toName) => _en
      ? 'Admin fee ($fromName → $toName)'
      : 'Biaya admin ($fromName → $toName)';
  String transferDefaultOutgoingNote(String fromName, String toName) => _en
      ? 'Moved balance from $fromName to $toName'
      : 'Pindah saldo dari $fromName ke $toName';
  String transferDefaultIncomingNote(String fromName) =>
      _en ? 'Balance received from $fromName' : 'Saldo masuk dari $fromName';
}
