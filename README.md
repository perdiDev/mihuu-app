<div align="center">

<a id="top"></a>

# Mihuu

**Aplikasi pencatat keuangan harian 100% offline dengan pemindai struk OCR & asisten keputusan belanja.**

![Version](https://img.shields.io/badge/version-1.0.0-F4A261?style=flat-square)
![Flutter](https://img.shields.io/badge/Flutter-SDK-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.14.3-0175C2?style=flat-square&logo=dart&logoColor=white)
![Storage](https://img.shields.io/badge/Database-Drift%20SQLite-2A9D8F?style=flat-square)
![Offline](https://img.shields.io/badge/Network-100%25%20Offline-264653?style=flat-square)
![State](https://img.shields.io/badge/State-Riverpod-457B9D?style=flat-square)

<br />

[Tujuan](#-tujuan--filosofi-aplikasi) •
[Fitur](#-eksplorasi-fitur-lengkap) •
[Arsitektur](#-arsitektur--alur-kerja) •
[Tech Stack](#-tech-stack) •
[Struktur Proyek](#-struktur-proyek) •
[Memulai](#-panduan-memulai)

</div>

---

## Tujuan & Filosofi Aplikasi

**Mihuu** dirancang untuk membantu kamu mengelola keuangan harian dengan tenang, cepat, dan sepenuhnya privat. Bukan sekadar buku kas digital yang mencatat masa lalu, Mihuu juga membantu kamu mengambil keputusan belanja yang lebih sadar sebelum uang keluar.

> **Kenapa Mihuu berbeda?**
> - **100% Offline & Privacy-First** — Tidak ada server, tidak ada akun cloud, tidak ada pelacak. Semua data transaksi, foto struk, font, dan pemrosesan OCR berjalan langsung di perangkatmu.
> - **Integer Rupiah Safety** — Seluruh nominal Rupiah (IDR) disimpan sebagai bilangan bulat (`int`), sehingga bebas dari kesalahan pembulatan angka desimal (`double`).
> - **Ramah & Hangat** — Antarmuka minimalis dengan Bahasa Indonesia yang ringkas, didukung tema, tipografi, dan ikon aplikasi yang bisa disesuaikan.
> - **Sadar Sebelum Belanja** — Dilengkapi fitur refleksi seperti *cooling off*, *decision helper*, *worth it*, dan deteksi kebocoran kecil (*micro leak*).

---

## Eksplorasi Fitur Lengkap

Klik setiap kategori di bawah ini untuk melihat daftar lengkap fitur di dalam Mihuu (total **38 modul fitur**).

<details open>
<summary><strong>1. Pencatatan & Transaksi Inti (9 fitur)</strong></summary>

| Modul | Fungsi |
| :--- | :--- |
| `dashboard` | Ringkasan saldo, arus kas, dan pintasan cepat keuangan harian. |
| `transactions` | Tambah, edit, hapus, filter, dan telusuri seluruh pemasukan/pengeluaran. |
| `quick_inbox` | Kotak masuk cepat untuk menangkap catatan pengeluaran sebelum dirapikan. |
| `templates` | Template transaksi berulang agar pencatatan rutin cukup sekali ketuk. |
| `recurring` | Jadwal transaksi otomatis/berulang (gaji, cicilan, tagihan rutin). |
| `categories` | Pengelolaan kategori pemasukan dan pengeluaran yang fleksibel. |
| `tags` | Penandaan transaksi dengan tag bebas dan ringkasan pengeluaran per tag. |
| `merchants` | Pengelompokan dan riwayat belanja berdasarkan toko/merchant. |
| `cards` | Pencatatan kartu, dompet, atau sumber dana pembayaran. |

</details>

<details>
<summary><strong>2. Scan Struk & Impor Offline (3 fitur)</strong></summary>

| Modul | Fungsi |
| :--- | :--- |
| `receipt_scanner` | Pemindai dokumen & OCR offline (`google_mlkit_text_recognition` + `cunning_document_scanner`) untuk membaca nominal dan item struk langsung di perangkat. |
| `statement_import` | Parser offline untuk mengimpor mutasi rekening bank ke dalam catatan transaksi. |
| `reconcile` | Alat rekonsiliasi untuk mencocokkan saldo catatan dengan saldo aktual di dompet/rekening. |

</details>

<details>
<summary><strong>3. Perencanaan, Anggaran & Tabungan (6 fitur)</strong></summary>

| Modul | Fungsi |
| :--- | :--- |
| `budget` | Pengaturan anggaran per periode dan per kategori lengkap dengan pantauan pemakaian. |
| `savings` | Target tabungan untuk memantau progres impian finansial. |
| `subscriptions` | Pelacak langganan berkala agar tidak ada tagihan yang terlewat atau terlupakan. |
| `arisan` | Pencatatan kelompok arisan, jadwal, dan status iuran/pemenang. |
| `shopping_list` | Daftar belanja terstruktur sebelum berangkat ke toko/minimarket. |
| `special_dates` | Pengingat tanggal penting (ulang tahun, perayaan, jatuh tempo khusus) untuk persiapan anggaran. |

</details>

<details>
<summary><strong>4. Pengambilan Keputusan & Kebiasaan Sehat (13 fitur)</strong></summary>

| Modul | Fungsi |
| :--- | :--- |
| `cooling_off` | Daftar tunggu *cooling off* untuk menahan belanja impulsif selama periode tertentu. |
| `decision_helper` | Asisten evaluasi sebelum membeli barang agar sesuai kebutuhan dan anggaran. |
| `worth_it` | Perhitungan sederhana apakah suatu barang sepadan dengan nilai dan jam kerja/pemakaiannya. |
| `post_purchase` | Refleksi pasca-pembelian untuk mengevaluasi kepuasan atas pengeluaran. |
| `micro_leak` | Deteksi "kebocoran kecil" — pengeluaran receh yang menumpuk diam-diam. |
| `price_book` | Buku catatan perbandingan harga barang antar toko/waktu. |
| `promo_calculator` | Kalkulator diskon dan promo untuk menghitung harga asli setelah potongan/cashback. |
| `cash_counter` | Penghitung uang tunai fisik per pecahan Rupiah. |
| `time_capsule` | Kapsul waktu finansial untuk menyimpan pesan atau target bagi diri sendiri di masa depan. |
| `warranty` | Pencatatan masa garansi barang yang pernah dibeli. |
| `tips` | Kumpulan tips keuangan praktis yang tersedia secara offline. |
| `gamification` | Elemen motivasi untuk membangun konsistensi mencatat keuangan harian. |
| `weekly_report` | Laporan ringkas mingguan untuk memantau pola pengeluaran dan pemasukan. |

</details>

<details>
<summary><strong>5. Keamanan, Utilitas & Personalisasi (7 fitur)</strong></summary>

| Modul | Fungsi |
| :--- | :--- |
| `security` | Proteksi akses aplikasi dengan biometrik/autentikasi perangkat (`local_auth`). |
| `account_vault` | Brankas lokal untuk menyimpan daftar akun/nomor rekening favorit. |
| `backup` | Cadangkan dan pulihkan data secara lokal menggunakan pemilihan file (`file_picker`). |
| `storage_cleaner` | Utilitas pembersih cache/file gambar lokal untuk menghemat ruang penyimpanan. |
| `home_widget` | Layanan dukungan widget layar utama untuk akses cepat informasi saldo. |
| `onboarding` | Pengalaman pengenalan awal saat pertama kali membuka aplikasi. |
| `settings` | Pengaturan bahasa, tema & warna kustom, **14 pilihan font offline**, serta **6 varian ikon aplikasi**. |

</details>

---

## Arsitektur & Alur Kerja

Mihuu menerapkan **Clean Architecture (Feature-First)** dengan arah dependensi yang ketat:

```mermaid
flowchart LR
    P["Presentation Layer<br/>(Screens, Widgets, Riverpod)"] --> D["Domain Layer<br/>(Pure Dart: Entities, Repos, UseCases)"]
    DA["Data Layer<br/>(Drift DAOs, ML Kit, Mappers)"] --> D
    C["Core Infrastructure<br/>(Database, Router, Theme, Services)"] -.-> P
    C -.-> DA
```

### Alur Pemindaian Struk Offline

```mermaid
flowchart TD
    A["Kamera / Document Scanner"] --> B["ML Kit Text Recognition (On-Device)"]
    B --> C["Parsing Nominal Rupiah (int)"]
    C --> D["Review & Konfirmasi Pengguna"]
    D --> E["Drift SQLite (Penyimpanan Lokal)"]
```

---

## Tech Stack

Semua dependensi dipilih untuk mendukung performa tinggi dan **zero network dependency** (berdasarkan [pubspec.yaml](file:///home/perdidev/dev/project/mihuu/pubspec.yaml)):

| Kategori | Teknologi |
| :--- | :--- |
| **Framework & SDK** | Flutter SDK, Dart `^3.14.3` |
| **State Management** | `flutter_riverpod ^3.5.0`, `riverpod_annotation ^4.0.8` |
| **Model & Immutability** | `freezed_annotation ^3.1.0`, `freezed ^4.0.3` |
| **Database Lokal** | `drift ^2.36.0`, `drift_flutter ^0.3.1`, `shared_preferences ^2.5.6`, `path_provider ^2.1.7` |
| **Navigasi** | `go_router ^18.2.1` |
| **OCR & Kamera** | `google_mlkit_text_recognition ^1.0.3`, `cunning_document_scanner ^3.1.0`, `camera ^0.11.1` |
| **Keamanan & Utilitas** | `local_auth ^3.0.4`, `crypto ^3.0.8`, `flutter_local_notifications ^23.2.0`, `timezone ^0.11.2`, `file_picker ^13.6.3` |
| **UI & Ikon** | `material_ui ^1.1.0`, `lucide_icons_flutter ^4.0.5`, `cupertino_icons ^1.0.8`, `flex_color_picker ^4.0.0`, `intl ^0.20.3` |
| **Codegen & Testing** | `build_runner ^2.17.2`, `drift_dev ^2.36.0`, `riverpod_generator ^4.0.10`, `flutter_lints ^6.0.0`, `flutter_test` |

<details>
<summary><strong>Aset Offline (14 Font Lokal & 6 Ikon Aplikasi)</strong></summary>

- **Font bundled di `assets/fonts/`:** PlusJakartaSans, Inter, DMSans, Poppins, Nunito, Quicksand, Outfit, Manrope, Lora, PlayfairDisplay, Merriweather, Caveat, SpaceGrotesk, JetBrainsMono.
- **Ikon aplikasi di `assets/images/`:** `app_icon.jpg`, `icon_pastel.jpg`, `icon_night.jpg`, `icon_comic.jpg`, `icon_cloud.jpg`, `icon_journal.jpg`.

</details>

---

## Struktur Proyek

```text
lib/
├── main.dart
├── core/
│   ├── constants/        # Konstanta bersama
│   ├── database/         # Drift AppDatabase, tabel, seeder demo mode
│   ├── error/            # Penanganan error terpusat
│   ├── l10n/             # Lokalisasi & string antarmuka
│   ├── router/           # Konfigurasi GoRouter & navigasi bawah
│   ├── services/         # Notifikasi, ikon aplikasi, widget, error log, feedback
│   ├── theme/            # Desain sistem Mihuu, preset tema, formatter Rupiah
│   ├── utils/            # Formatter input Rupiah, pencarian ikon, helper teks
│   └── widgets/          # Primitif UI kustom minimalis (mihuu_ui.dart, dll.)
└── features/
    └── <feature_name>/   # 38 modul fitur
        ├── domain/       # Pure Dart (tanpa import Flutter/Drift/Riverpod)
        ├── data/         # Implementasi repositori, DAO, dan mapper
        └── presentation/ # Provider (@riverpod), layar, dan widget
```

---

## Panduan Memulai

### 1. Prasyarat
- Flutter SDK yang mendukung Dart `^3.14.3`
- Perangkat fisik atau emulator Android/iOS (disarankan perangkat fisik untuk fitur kamera & OCR)

### 2. Instalasi & Code Generation

```bash
# Unduh dependensi
flutter pub get

# Generate kode Drift, Riverpod, dan Freezed
dart run build_runner build --delete-conflicting-outputs
```

### 3. Menjalankan Aplikasi

```bash
flutter run
```

### 4. Verifikasi Kode & Tes

```bash
dart analyze
flutter test
```

---

<div align="center">

Dibangun untuk ketenangan finansial harian — **cepat, hangat, dan 100% milikmu.**

[Kembali ke atas ↑](#top)

</div>
