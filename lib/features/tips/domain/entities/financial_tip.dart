class FinancialTip {
  const FinancialTip({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.catQuote,
  });

  final String id;
  final String category;
  final String title;
  final String body;
  final String catQuote;
}

const List<FinancialTip> offlineFinancialTips = [
  FinancialTip(
    id: 'midnight_checkout',
    category: 'Anti Impulsif',
    title: 'Trik Anti Checkout Tengah Malam',
    body:
        'Lewat jam 21.00, otak lagi lelah dan gampang tergoda diskon kilat. Masukkan barang ke keranjang dulu, baru cek lagi besok pagi setelah sarapan.',
    catQuote: 'Meow~ Kucing aja tidur malam, bukan checkout promo!',
  ),
  FinancialTip(
    id: 'split_gaji',
    category: 'Atur Gaji',
    title: 'Bagi Gaji 50 / 30 / 20 Sederhana',
    body:
        '50% untuk kebutuhan wajib (makan, kos, transport), 30% untuk keinginan (jajan, hiburan), dan 20% langsung amankan ke dompet tersembunyi.',
    catQuote: 'Amankan tabungan dulu, baru jajan tenang.',
  ),
  FinancialTip(
    id: 'bocor_halus',
    category: 'Kebiasaan',
    title: 'Waspada Bocor Halus Harian',
    body:
        'Pengeluaran Rp18.000 per hari terlihat kecil, tapi dalam sebulan jadi Rp540.000. Coba catat pakai numpad cepat supaya langsung kelihatan polanya.',
    catQuote: ' receh kecil-kecil lama-lama jadi bukit ikan asin!',
  ),
  FinancialTip(
    id: 'hidden_stash',
    category: 'Tabungan',
    title: 'Sembunyikan Dana Daruratmu',
    body:
        'Kalau nominal tabungan selalu kelihatan di Total Saldo utama, jari suka gatal memakainya. Tandai celenganmu sebagai Dompet Tersembunyi di menu Kartu.',
    catQuote: 'Tak terlihat = tak terpakai. Purrfect!',
  ),
  FinancialTip(
    id: 'hashtag_tracking',
    category: 'Catatan Pintar',
    title: 'Pakai Hashtag Lintas Kategori',
    body:
        'Sering jajan bareng teman atau titip beli? Tambahkan #barengteman atau #jastip di transaksi apa pun supaya totalnya terkumpul otomatis.',
    catQuote: 'Satu hashtag, semua jejak belanja rapi.',
  ),
  FinancialTip(
    id: 'split_receipt',
    category: 'Belanja',
    title: 'Pecah Struk Minimarket',
    body:
        'Satu struk belanja sering campur antara makan, kebutuhan rumah, dan skincare. Gunakan fitur Pecah Transaksi agar laporan kategorimu tetap jujur.',
    catQuote: 'Jangan biarkan skincare sembunyi di kategori makan!',
  ),
  FinancialTip(
    id: 'coffee_math',
    category: 'Perspektif',
    title: 'Bandingkan dengan Jam Kerjamu',
    body:
        'Sebelum beli barang non-wajib, coba hitung berapa jam kamu harus bekerja untuk membayarnya. Kalau terasa sepadan, silakan dinikmati.',
    catQuote: 'Uang adalah waktu yang dikemas rapi.',
  ),
  FinancialTip(
    id: 'weekly_check',
    category: 'Evaluasi',
    title: 'Cek Rapor Tiap Minggu Malam',
    body:
        'Cukup 2 menit setiap Minggu malam untuk lihat 7 hari terakhir. Lebih gampang memperbaiki kebiasaan mingguan daripada kaget di akhir bulan.',
    catQuote: 'Meow! Siap-siap dapat stempel Ratu Hemat?',
  ),
  FinancialTip(
    id: 'delay_48h',
    category: 'Anti Impulsif',
    title: 'Aturan Tunggu 48 Jam',
    body:
        'Untuk barang di atas Rp150.000 yang bukan kebutuhan wajib, beri jeda 48 jam. Kalau dua hari kemudian masih terasa penting, baru pertimbangkan beli.',
    catQuote: 'Kalau masih teringat setelah 2 hari, mungkin memang butuh.',
  ),
  FinancialTip(
    id: 'unsubscribe_unused',
    category: 'Digital',
    title: 'Audit Langganan Bulanan',
    body:
        'Cek aplikasi musik, video, cloud, atau membership yang jarang dipakai. Satu langganan Rp59.000 yang tidak terpakai sama dengan Rp708.000 setahun.',
    catQuote: 'Jangan bayar kursi kosong setiap bulan, ya.',
  ),
  FinancialTip(
    id: 'bring_bottle',
    category: 'Kebiasaan',
    title: 'Bawa Botol Minum Sendiri',
    body:
        'Membeli air mineral Rp6.000–Rp10.000 di luar terasa ringan, tapi rutin 20 kali sebulan bisa tembus Rp150.000+. Botol minum sendiri jauh lebih hemat.',
    catQuote: 'Hemat uang sekaligus kurangi sampah plastik!',
  ),
  FinancialTip(
    id: 'meal_prep_simple',
    category: 'Makan',
    title: 'Siapkan Bekal 2–3 Kali Seminggu',
    body:
        'Tidak perlu setiap hari. Cukup bawa bekal 2–3 hari kerja saja untuk memangkas biaya makan siang dan ongkir pesan antar secara signifikan.',
    catQuote: 'Mulai kecil yang penting konsisten.',
  ),
  FinancialTip(
    id: 'no_spend_day',
    category: 'Kebiasaan',
    title: 'Tantangan 1 Hari Tanpa Jajan',
    body:
        'Pilih satu hari setiap minggu sebagai No-Spend Day. Selain menghemat uang, ini melatihmu membedakan lapar sungguhan dan sekadar bosan.',
    catQuote: 'Satu hari tenang tanpa gesek, dompet ikut senang.',
  ),
  FinancialTip(
    id: 'auto_save_payday',
    category: 'Atur Gaji',
    title: 'Sisihkan di Hari Gajian',
    body:
        'Jangan menabung dari "sisa bulan". Begitu pemasukan masuk, langsung pisahkan nominal tabungan di hari yang sama sebelum dipakai belanja.',
    catQuote: 'Bayar dirimu yang masa depan paling dulu!',
  ),
  FinancialTip(
    id: 'round_up_saving',
    category: 'Tabungan',
    title: 'Trik Pembulatan Receh',
    body:
        'Setiap habis belanja Rp23.000, bayangkan harganya Rp25.000 dan sisihkan selisih Rp2.000 ke celengan. Lama-lama terkumpul tanpa terasa berat.',
    catQuote: 'Receh kecil yang rajin bisa jadi dana darurat.',
  ),
  FinancialTip(
    id: 'grocery_list',
    category: 'Belanja',
    title: 'Wajib Bawa Daftar Belanja',
    body:
        'Masuk minimarket atau supermarket tanpa daftar bikin barang titipan mata ikut masuk keranjang. Tulis daftar dulu dan patuhi sampai kasir.',
    catQuote: 'Kalau tidak ada di daftar, dadah dulu ya!',
  ),
  FinancialTip(
    id: 'never_shop_hungry',
    category: 'Belanja',
    title: 'Jangan Belanja Saat Lapar',
    body:
        'Perut lapar bikin semua camilan di rak terlihat wajib dibeli. Makan dulu di rumah sebelum berangkat belanja bulanan atau buka aplikasi pesan antar.',
    catQuote: 'Perut kenyang, keranjang belanja lebih masuk akal.',
  ),
  FinancialTip(
    id: 'compare_unit_price',
    category: 'Belanja',
    title: 'Cek Harga per Gram atau ml',
    body:
        'Kemasan besar tidak selalu lebih murah. Biasakan melihat harga per 100g atau per liter sebelum memilih produk agar tidak terkecoh promo.',
    catQuote: 'Hitung cepat sedikit, hematnya berkali-kali.',
  ),
  FinancialTip(
    id: 'emergency_starter',
    category: 'Dana Darurat',
    title: 'Target Awal Dana Darurat 1 Bulan',
    body:
        'Sebelum mengejar 6 bulan pengeluaran, fokus dulu ke 1 bulan biaya hidup. Target kecil terasa lebih realistis dan bikin semangat menabung.',
    catQuote: 'Langkah pertama selalu yang paling penting.',
  ),
  FinancialTip(
    id: 'separate_accounts',
    category: 'Atur Gaji',
    title: 'Pisahkan Rekening Harian & Tabungan',
    body:
        'Mencampur uang makan dan tabungan dalam satu saldo bikin pengeluaran sulit dikontrol. Pisahkan wadahnya agar batas belanjamu jelas.',
    catQuote: 'Beda fungsi, beda kandang biar nggak ketukar.',
  ),
  FinancialTip(
    id: 'track_immediately',
    category: 'Catatan Pintar',
    title: 'Catat Saat Itu Juga',
    body:
        'Menunda pencatatan sampai malam sering bikin transaksi kecil lupa. Biasakan catat dalam 10 detik tepat setelah bayar.',
    catQuote: 'Mumpung masih hangat di ingatan!',
  ),
  FinancialTip(
    id: 'delivery_fee_check',
    category: 'Makan',
    title: 'Hitung Total Ongkir + Biaya Layanan',
    body:
        'Harga makanan di aplikasi sering tampak murah sebelum ongkir dan biaya aplikasi. Jika jaraknya dekat, ambil sendiri bisa menghemat 25–40%.',
    catQuote: 'Jalan kaki sebentar, ongkirnya jadi tabungan.',
  ),
  FinancialTip(
    id: 'cashback_trap',
    category: 'Anti Impulsif',
    title: 'Waspada Jebakan Minimal Belanja',
    body:
        'Menambah barang Rp30.000 demi dapat gratis ongkir Rp12.000 sebenarnya membuatmu keluar uang Rp18.000 lebih banyak.',
    catQuote: 'Diskon hanya hemat kalau barangnya memang kamu butuh.',
  ),
  FinancialTip(
    id: 'cost_per_use',
    category: 'Perspektif',
    title: 'Hitung Biaya per Pemakaian',
    body:
        'Sepatu Rp500.000 yang dipakai 100 kali jauh lebih hemat daripada baju Rp150.000 yang cuma dipakai sekali lalu menggantung di lemari.',
    catQuote: 'Kualitas yang sering dipakai selalu menang.',
  ),
  FinancialTip(
    id: 'unfollow_promo',
    category: 'Anti Impulsif',
    title: 'Matikan Notifikasi Flash Sale',
    body:
        'Notifikasi promo dirancang untuk menciptakan rasa takut ketinggalan. Matikan notifikasi belanja dan buka aplikasi hanya saat memang ada kebutuhan.',
    catQuote: 'Tenang tanpa bunyi ting-ting promo setiap jam.',
  ),
  FinancialTip(
    id: 'monthly_theme',
    category: 'Evaluasi',
    title: 'Fokus 1 Kategori per Bulan',
    body:
        'Tidak perlu memangkas semua pos sekaligus. Bulan ini cukup fokus merapikan kategori terbesar, misalnya jajan kopi atau transport.',
    catQuote: 'Satu misi kecil lebih gampang menang.',
  ),
  FinancialTip(
    id: 'sinking_fund',
    category: 'Tujuan Keuangan',
    title: 'Siapkan Celengan Tahunan',
    body:
        'Pajak kendaraan, servis, atau hadiah lebaran bukan kejadian dadakan. Bagi total biayanya dengan 12 dan sisihkan sedikit setiap bulan.',
    catQuote: 'Biar tanggal jatuh tempo tidak terasa seperti kejutan.',
  ),
  FinancialTip(
    id: 'cash_envelope',
    category: 'Atur Gaji',
    title: 'Batas Mingguan untuk Uang Jajan',
    body:
        'Kalau jatah jajan sebulan Rp800.000, pecah jadi Rp200.000 per minggu. Saat minggu ke-2 jatah habis, rem dulu sampai minggu berikutnya.',
    catQuote: 'Rem mingguan jauh lebih aman daripada rem akhir bulan.',
  ),
  FinancialTip(
    id: 'check_bank_fees',
    category: 'Digital',
    title: 'Perhatikan Biaya Admin & Transfer',
    body:
        'Biaya transfer Rp6.500 yang dilakukan 15 kali sebulan setara Rp97.500. Manfaatkan metode transfer murah atau kumpulkan jadwal bayar sekaligus.',
    catQuote: 'Biaya tak terlihat itu licin banget, hati-hati!',
  ),
  FinancialTip(
    id: 'reward_yourself',
    category: 'Kebiasaan',
    title: 'Boleh Beri Hadiah ke Diri Sendiri',
    body:
        'Hemat yang terlalu ketat justru bikin balas dendam belanja. Sisihkan pos kecil khusus "senang-senang" agar kamu tetap menikmati prosesnya.',
    catQuote: 'Keseimbangan bikin kebiasaan bertahan lama.',
  ),
  FinancialTip(
    id: 'compare_prev_month',
    category: 'Evaluasi',
    title: 'Bandingkan dengan Bulan Lalu',
    body:
        'Tidak perlu membandingkan dompetmu dengan orang lain. Cukup cek apakah bulan ini lebih rapi daripada bulan kemarin.',
    catQuote: 'Kompetisi terbaik adalah melawan dirimu kemarin.',
  ),
  FinancialTip(
    id: 'generic_products',
    category: 'Belanja',
    title: 'Coba Merek Alternatif untuk Kebutuhan Dasar',
    body:
        'Tisu, sabun, gula, dan bahan dasar dapur sering punya kualitas mirip dengan selisih harga 15–30% antar merek. Uji coba sekali untuk tahu cocoknya.',
    catQuote: 'Pintar memilih tanpa harus mengorbankan nyaman.',
  ),
  FinancialTip(
    id: 'remove_saved_card',
    category: 'Anti Impulsif',
    title: 'Lepas Kartu Tersimpan di E-Commerce',
    body:
        'Pembayaran satu klik terlalu cepat untuk otak sempat berpikir. Mengetik ulang detail pembayaran memberi jeda alami sebelum checkout.',
    catQuote: 'Sedikit repot di kasir = banyak tenang di dompet.',
  ),
  FinancialTip(
    id: 'coffee_home',
    category: 'Makan',
    title: 'Seduh Kopi Favorit di Rumah',
    body:
        'Ganti sebagian jajan kopi harian dengan seduhan sendiri. Kamu tetap bisa ngopi di kafe sesekali sebagai momen spesial di akhir pekan.',
    catQuote: 'Ngopi enak nggak harus selalu keluar Rp35.000.',
  ),
  FinancialTip(
    id: 'sell_unused',
    category: 'Tabungan',
    title: 'Jual Barang yang Sudah Menganggur',
    body:
        'Pakaian, buku, atau gadget yang 6 bulan tidak tersentuh bisa diubah jadi tambahan dana darurat sekaligus bikin kamar lebih lega.',
    catQuote: 'Lemari rapi, celengan terisi!',
  ),
  FinancialTip(
    id: 'bill_calendar',
    category: 'Atur Gaji',
    title: 'Kumpulkan Tanggal Jatuh Tempo Tagihan',
    body:
        'Listrik, internet, cicilan, dan sewa sebaiknya dicatat di satu pengingat supaya terhindar dari denda keterlambatan yang tidak perlu.',
    catQuote: 'Denda itu uang yang terbang sia-sia.',
  ),
  FinancialTip(
    id: 'shared_split',
    category: 'Belanja',
    title: 'Catat Talangan dengan Jelas',
    body:
        'Kalau sering menalangi makan bareng teman, langsung pisahkan nominal milikmu dan nominal piutang agar pengeluaran pribadi tidak membengkak.',
    catQuote: 'Teman tetap akrab, catatan tetap akurat.',
  ),
  FinancialTip(
    id: 'micro_goals',
    category: 'Tujuan Keuangan',
    title: 'Pecah Target Besar Jadi Mini Milestone',
    body:
        'Menabung Rp10 juta terasa jauh, tapi mengumpulkan Rp500 ribu pertama terasa sangat mungkin. Rayakan setiap milestone kecilmu.',
    catQuote: 'Satu langkah kecil tetap mendekatkan ke tujuan.',
  ),
  FinancialTip(
    id: 'transport_pass',
    category: 'Transport',
    title: 'Hitung Langganan Transportasi Umum',
    body:
        'Jika rutin naik KRL, MRT, atau busway, bandingkan tarif harian dengan paket/kartu langganan agar biaya perjalanan lebih terkendali.',
    catQuote: 'Rute rutin pantas dapat perhitungan cermat.',
  ),
  FinancialTip(
    id: 'combine_errands',
    category: 'Transport',
    title: 'Gabungkan Rute Pergi dalam Satu Jalan',
    body:
        'Belanja, ambil paket, dan urusan bank yang dilakukan sekaligus dalam satu perjalanan menghemat bensin, parkir, dan waktu.',
    catQuote: 'Sekali jalan, banyak urusan beres.',
  ),
  FinancialTip(
    id: 'buy_off_season',
    category: 'Belanja',
    title: 'Beli Kebutuhan di Luar Musim Ramai',
    body:
        'Harga tiket, perlengkapan liburan, atau kebutuhan musiman biasanya lebih ramah jika direncanakan jauh hari sebelum puncak permintaan.',
    catQuote: 'Perencana tenang selalu dapat harga lebih manis.',
  ),
  FinancialTip(
    id: 'check_receipt_total',
    category: 'Catatan Pintar',
    title: 'Cek Ulang Total Struk Sebelum Pulang',
    body:
        'Kesalahan scan ganda atau promo yang belum terpotong kadang terjadi di kasir. Luangkan 5 detik melihat struk setelah bayar.',
    catQuote: 'Mata jeli menyelamatkan rupiah yang tersembunyi.',
  ),
  FinancialTip(
    id: 'one_in_one_out',
    category: 'Anti Impulsif',
    title: 'Prinsip Satu Masuk, Satu Keluar',
    body:
        'Ingin beli baju atau aksesori baru? Pastikan ada satu barang lama serupa yang sudah siap dilepas atau disumbangkan.',
    catQuote: 'Bikin lemari tetap bernapas lega.',
  ),
  FinancialTip(
    id: 'annual_review',
    category: 'Evaluasi',
    title: 'Simpan Rekap Akhir Tahun',
    body:
        'Melihat total pemasukan dan pengeluaran selama setahun memberi gambaran besar yang tidak terlihat dari catatan harian.',
    catQuote: 'Perjalanan setahunmu layak diapresiasi!',
  ),
  FinancialTip(
    id: 'windfall_rule',
    category: 'Tabungan',
    title: 'Bagi Bonus atau THR dengan Rumus 50/50',
    body:
        'Saat dapat rezeki tambahan seperti bonus atau THR, amankan minimal 50% ke tabungan/tujuan, dan gunakan sisanya untuk menikmati hasil kerja.',
    catQuote: 'Senang sekarang iya, tenang nanti juga iya.',
  ),
  FinancialTip(
    id: 'avoid_lifestyle_creep',
    category: 'Atur Gaji',
    title: 'Jaga Gaya Hidup Saat Penghasilan Naik',
    body:
        'Ketika pemasukan bertambah, naikkan dulu porsi tabungan sebelum menaikkan pengeluaran rutin agar kualitas finansialmu benar-benar naik.',
    catQuote: 'Naik kelas finansial itu dari sisa yang disimpan.',
  ),
  FinancialTip(
    id: 'digital_wallet_cap',
    category: 'Digital',
    title: 'Batasi Isi Saldo E-Wallet',
    body:
        'Mengisi e-wallet secukupnya untuk 1 minggu membantu mengerem transaksi kecil tanpa sadar yang biasanya cepat menguras saldo.',
    catQuote: 'Kalau saldo tipis, jari otomatis mikir dua kali.',
  ),
  FinancialTip(
    id: 'mood_awareness',
    category: 'Kebiasaan',
    title: 'Kenali Pemicu Emosi Saat Belanja',
    body:
        'Banyak jajan impulsif muncul saat stres, lelah, atau bosan. Tandai mood transaksi di Mihuu agar kamu tahu kapan harus istirahat bukan belanja.',
    catQuote: 'Kadang yang kamu butuh itu tidur siang, bukan paket baru.',
  ),
  FinancialTip(
    id: 'freeze_spending',
    category: 'Anti Impulsif',
    title: 'Puasa Belanja Non-Wajib 7 Hari',
    body:
        'Sesekali lakukan reset 1 minggu: hanya bayar tagihan, makan pokok, dan transport wajib. Efeknya langsung terasa di saldo dan pikiran.',
    catQuote: 'Reset ringan bikin dompet segar kembali.',
  ),
  FinancialTip(
    id: 'family_open_talk',
    category: 'Perspektif',
    title: 'Bicarakan Target dengan Orang Terdekat',
    body:
        'Jika tinggal bersama pasangan atau keluarga, menyepakati batas pengeluaran bulanan bersama mengurangi salah paham dan pengeluaran ganda.',
    catQuote: 'Kompak satu tim bikin target lebih ringan.',
  ),
  FinancialTip(
    id: 'health_is_saving',
    category: 'Perspektif',
    title: 'Tidur Cukup Juga Hemat Uang',
    body:
        'Kurang tidur bikin tubuh cepat cari kopi manis, makanan cepat saji, dan belanja impulsif. Istirahat cukup menjaga energi sekaligus dompet.',
    catQuote: 'Tidur nyenyak = investasi paling murah!',
  ),
  FinancialTip(
    id: 'library_free_fun',
    category: 'Hiburan',
    title: 'Cari Hiburan Gratis di Akhir Pekan',
    body:
        'Piknik taman, perpustakaan kota, olahraga sore, atau nonton bareng di rumah tetap seru tanpa harus menguras dompet.',
    catQuote: 'Bahagia tidak selalu butuh struk pembayaran.',
  ),
  FinancialTip(
    id: 'repair_first',
    category: 'Belanja',
    title: 'Perbaiki Dulu Sebelum Ganti Baru',
    body:
        'Sepatu lepas, tas rusak kecil, atau pakaian robek sedikit sering kali jauh lebih murah diperbaiki daripada langsung membeli baru.',
    catQuote: 'Rawat baik-baik, umurnya bisa dua kali lebih panjang.',
  ),
  FinancialTip(
    id: 'avoid_installment_stack',
    category: 'Atur Gaji',
    title: 'Batasi Total Cicilan di Bawah 30%',
    body:
        'Agar ruang napas bulanan tetap lega, usahakan total seluruh cicilan tidak melewati 30% dari pemasukan bersih bulananmu.',
    catQuote: 'Saldo yang lega bikin tidur makin tenang.',
  ),
  FinancialTip(
    id: 'pay_full_balance',
    category: 'Digital',
    title: 'Bayar Penuh Tagihan Kartu & PayLater',
    body:
        'Membayar hanya minimum payment membuat bunga terus berjalan. Gunakan fasilitas tunda bayar hanya jika kamu siap melunasinya penuh saat jatuh tempo.',
    catQuote: 'Jangan biarkan bunga numpang tinggal di dompetmu.',
  ),
  FinancialTip(
    id: 'backup_data',
    category: 'Catatan Pintar',
    title: 'Cadangkan Catatan secara Berkala',
    body:
        'Karena Mihuu berjalan 100% offline, luangkan waktu sebulan sekali untuk export/backup data agar riwayat keuanganmu selalu aman.',
    catQuote: 'Sedia cadangan sebelum ganti HP!',
  ),
  FinancialTip(
    id: 'focus_on_big_three',
    category: 'Evaluasi',
    title: 'Pantau 3 Pos Terbesar Saja',
    body:
        'Biasanya 70% pengeluaran datang dari tempat tinggal, makan, dan transport. Merapikan tiga pos ini memberi dampak jauh lebih besar.',
    catQuote: 'Urus yang besar dulu, yang kecil ikut rapi.',
  ),
  FinancialTip(
    id: 'pre_cook_staples',
    category: 'Makan',
    title: 'Masak Lauk Dasar Sekali untuk 3 Hari',
    body:
        'Menyiapkan nasi dan 1–2 lauk serbaguna membantu menghindari godaan pesan makanan mahal saat pulang kerja dalam keadaan capek.',
    catQuote: 'Pulang lelah tinggal hangat, dompet selamat.',
  ),
  FinancialTip(
    id: 'wishlist_review',
    category: 'Anti Impulsif',
    title: 'Bersihkan Wishlist Sebulan Sekali',
    body:
        'Buka daftar keinginanmu di akhir bulan. Kamu akan terkejut betapa banyak barang yang ternyata sudah tidak lagi kamu inginkan.',
    catQuote: 'Waktu adalah filter belanja terbaik.',
  ),
  FinancialTip(
    id: 'savings_name',
    category: 'Tujuan Keuangan',
    title: 'Beri Nama Spesifik pada Celengan',
    body:
        'Menamai celengan "Liburan Jogja 2027" atau "Laptop Kerja" terasa jauh lebih memotivasi dibandingkan sekadar "Tabungan Umum".',
    catQuote: 'Target yang punya nama lebih susah dilanggar.',
  ),
];

/// Returns a deterministic tip for the given day, rotating through all tips.
FinancialTip pickContextualFinancialTip({
  DateTime? now,
  String? categoryHint,
}) {
  final day = now ?? DateTime.now();
  if (categoryHint != null && categoryHint.trim().isNotEmpty) {
    final hint = categoryHint.toLowerCase();
    final matched = offlineFinancialTips.where((tip) {
      final cat = tip.category.toLowerCase();
      return (hint.contains('makan') && cat.contains('makan')) ||
          (hint.contains('belanja') && cat.contains('belanja')) ||
          (hint.contains('transport') && cat.contains('transport')) ||
          (hint.contains('hiburan') && cat.contains('hiburan')) ||
          (hint.contains('jajan') &&
              (cat.contains('impulsif') || cat.contains('makan')));
    }).toList();
    if (matched.isNotEmpty) {
      return matched[(day.day + day.month) % matched.length];
    }
  }
  final dayOfYear = day.difference(DateTime(day.year, 1, 1)).inDays;
  return offlineFinancialTips[dayOfYear % offlineFinancialTips.length];
}
