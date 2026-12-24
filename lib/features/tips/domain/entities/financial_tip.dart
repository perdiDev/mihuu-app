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
];
