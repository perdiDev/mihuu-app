class DailyMicroQuest {
  const DailyMicroQuest({
    required this.id,
    required this.title,
    required this.subtitle,
  });

  final String id;
  final String title;
  final String subtitle;

  static const List<DailyMicroQuest> catalog = [
    DailyMicroQuest(
      id: 'tumbler',
      title: 'Bawa tumbler minum sendiri hari ini',
      subtitle: 'Hemat beli air kemasan sekaligus ramah bumi.',
    ),
    DailyMicroQuest(
      id: 'log_before_9',
      title: 'Catat pengeluaran sebelum jam 9 malam',
      subtitle: 'Biar nggak ada jajan kecil yang terlewat.',
    ),
    DailyMicroQuest(
      id: 'check_coins',
      title: 'Cek uang receh terselip di tas',
      subtitle: 'Siapa tahu ada harta karun buat bayar parkir!',
    ),
    DailyMicroQuest(
      id: 'pack_lunch',
      title: 'Bawa bekal atau masak simpel sekali hari ini',
      subtitle: 'Dompet senang, perut juga tetap nyaman.',
    ),
    DailyMicroQuest(
      id: 'no_delivery_fee',
      title: 'Skip ongkir ojol hari ini',
      subtitle: 'Jalan sebentar beli makan sendiri juga sehat.',
    ),
    DailyMicroQuest(
      id: 'review_subs',
      title: 'Cek 1 langganan yang jarang dipakai',
      subtitle: 'Tidak perlu langsung batal, cukup sadar dulu.',
    ),
    DailyMicroQuest(
      id: 'save_small',
      title: 'Sisihkan minimal Rp5.000 ke tabungan',
      subtitle: 'Receh kecil yang konsisten lama-lama jadi bukit.',
    ),
    DailyMicroQuest(
      id: 'pause_cart',
      title: 'Tunda checkout keranjang online 24 jam',
      subtitle: 'Besok cek lagi apakah masih benar-benar butuh.',
    ),
    DailyMicroQuest(
      id: 'home_coffee',
      title: 'Seduh kopi atau teh sendiri hari ini',
      subtitle: 'Lumayan hemat Rp20.000–Rp35.000 sehari.',
    ),
    DailyMicroQuest(
      id: 'clean_wallet',
      title: 'Rapikan struk lama di dalam dompet',
      subtitle: 'Sekalian scan kalau ada yang belum tercatat.',
    ),
    DailyMicroQuest(
      id: 'compare_price',
      title: 'Cek harga satuan sebelum beli kebutuhan harian',
      subtitle: 'Lebih besar belum tentu lebih murah per gram.',
    ),
    DailyMicroQuest(
      id: 'walk_short',
      title: 'Jalan kaki untuk jarak dekat hari ini',
      subtitle: 'Hemat bensin & bikin badan lebih segar.',
    ),
    DailyMicroQuest(
      id: 'thank_yourself',
      title: 'Apresiasi 1 keputusan hematmu minggu ini',
      subtitle: 'Menjaga keuangan itu maraton, bukan sprint.',
    ),
    DailyMicroQuest(
      id: 'top_merchant_check',
      title: 'Intip daftar Top Merchant bulan ini',
      subtitle: 'Kenali tempat yang paling sering manggil dompetmu.',
    ),
  ];

  static DailyMicroQuest forDate(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    final seed = date.year * 367 + dayOfYear;
    return catalog[seed.abs() % catalog.length];
  }
}
