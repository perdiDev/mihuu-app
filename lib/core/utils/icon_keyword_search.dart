/// Pure-Dart Indonesian keyword catalog for searchable icon & emoji pickers.
class IconKeywordOption {
  const IconKeywordOption({
    required this.key,
    required this.label,
    required this.keywords,
    this.emoji = '',
  });

  final String key;
  final String label;
  final String emoji;
  final List<String> keywords;

  bool matches(String rawQuery) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (label.toLowerCase().contains(q)) return true;
    if (key.toLowerCase().contains(q)) return true;
    if (emoji.isNotEmpty && emoji.contains(q)) return true;
    return keywords.any((k) => k.contains(q));
  }
}

const List<IconKeywordOption> kMihuuIconCatalog = [
  IconKeywordOption(
    key: 'coffee',
    label: 'Kopi',
    emoji: '☕',
    keywords: ['kopi', 'kafe', 'cafe', 'minum', 'teh', 'boba', 'latte', 'nongkrong'],
  ),
  IconKeywordOption(
    key: 'restaurant',
    label: 'Makan',
    emoji: '🍽️',
    keywords: ['makan', 'makanan', 'sarapan', 'siang', 'malam', 'warteg', 'resto', 'nasi', 'mie'],
  ),
  IconKeywordOption(
    key: 'cookie',
    label: 'Jajan',
    emoji: '🍪',
    keywords: ['jajan', 'snack', 'cemilan', 'kue', 'roti', 'eskrim', 'es krim', 'dessert'],
  ),
  IconKeywordOption(
    key: 'directions_bus',
    label: 'Transport',
    emoji: '🚌',
    keywords: ['transport', 'bus', 'ojol', 'gojek', 'grab', 'kereta', 'mrt', 'krl', 'angkot', 'motor', 'bensin'],
  ),
  IconKeywordOption(
    key: 'fuel',
    label: 'Bensin / Motor',
    emoji: '⛽',
    keywords: ['bensin', 'bbm', 'pertalite', 'pertamax', 'motor', 'mobil', 'isi bensin', 'kendaraan'],
  ),
  IconKeywordOption(
    key: 'parking',
    label: 'Parkir',
    emoji: '🅿️',
    keywords: ['parkir', 'tol', 'motor', 'mobil'],
  ),
  IconKeywordOption(
    key: 'shopping_bag',
    label: 'Belanja',
    emoji: '🛍️',
    keywords: ['belanja', 'baju', 'sepatu', 'mall', 'olshop', 'checkout', 'paket', 'skincare', 'kosmetik'],
  ),
  IconKeywordOption(
    key: 'sparkles',
    label: 'Skincare',
    emoji: '✨',
    keywords: ['skincare', 'makeup', 'kosmetik', 'kecantikan', 'salon', 'perawatan', 'glowing'],
  ),
  IconKeywordOption(
    key: 'card_giftcard',
    label: 'Kado',
    emoji: '🎁',
    keywords: ['kado', 'hadiah', 'ultah', 'ulang tahun', 'anniversary', 'kondangan', 'gift'],
  ),
  IconKeywordOption(
    key: 'heart',
    label: 'Hadiah / Kasih',
    emoji: '❤️',
    keywords: ['kado', 'hadiah', 'sayang', 'pacar', 'date', 'sedekah', 'donasi', 'keluarga'],
  ),
  IconKeywordOption(
    key: 'plane',
    label: 'Liburan',
    emoji: '✈️',
    keywords: ['liburan', 'travel', 'pesawat', 'tiket', 'hotel', 'wisata', 'jalan-jalan', 'healing'],
  ),
  IconKeywordOption(
    key: 'music',
    label: 'Konser / Musik',
    emoji: '🎵',
    keywords: ['konser', 'musik', 'lagu', 'spotify', 'tiket', 'festival', 'hiburan'],
  ),
  IconKeywordOption(
    key: 'tv',
    label: 'Nonton / Streaming',
    emoji: '📺',
    keywords: ['nonton', 'bioskop', 'film', 'netflix', 'streaming', 'youtube', 'hiburan'],
  ),
  IconKeywordOption(
    key: 'smartphone',
    label: 'Gadget / HP',
    emoji: '📱',
    keywords: ['gadget', 'hp', 'iphone', 'laptop', 'elektronik', 'pulsa', 'kuota', 'data'],
  ),
  IconKeywordOption(
    key: 'wifi',
    label: 'Internet / WiFi',
    emoji: '📶',
    keywords: ['wifi', 'internet', 'indihome', 'kuota', 'paket data', 'tagihan'],
  ),
  IconKeywordOption(
    key: 'home',
    label: 'Rumah / Kos',
    emoji: '🏠',
    keywords: ['rumah', 'kos', 'kontrakan', 'sewa', 'listrik', 'air', 'pdam', 'token', 'tagihan'],
  ),
  IconKeywordOption(
    key: 'house',
    label: 'Rumah / Kos',
    emoji: '🏡',
    keywords: ['rumah', 'kos', 'kontrakan', 'renovasi', 'furnitur', 'dp rumah'],
  ),
  IconKeywordOption(
    key: 'receipt_long',
    label: 'Tagihan',
    emoji: '🧾',
    keywords: ['tagihan', 'bill', 'cicilan', 'bayar', 'listrik', 'bpjs', 'asuransi'],
  ),
  IconKeywordOption(
    key: 'piggy_bank',
    label: 'Celengan',
    emoji: '🐷',
    keywords: ['celengan', 'tabungan', 'nabung', 'dana darurat', 'simpanan', 'target'],
  ),
  IconKeywordOption(
    key: 'gem',
    label: 'Wishlist / Emas',
    emoji: '💎',
    keywords: ['wishlist', 'emas', 'investasi', 'perhiasan', 'mewah', 'impian'],
  ),
  IconKeywordOption(
    key: 'account_balance_wallet',
    label: 'Dompet / Gaji',
    emoji: '💰',
    keywords: ['dompet', 'gaji', 'uang', 'saldo', 'pemasukan', 'bonus', 'thr'],
  ),
  IconKeywordOption(
    key: 'star',
    label: 'Favorit / Bonus',
    emoji: '⭐',
    keywords: ['favorit', 'bintang', 'bonus', 'reward', 'spesial'],
  ),
  IconKeywordOption(
    key: 'shopping_cart',
    label: 'Groceries',
    keywords: ['groceries', 'pasar', 'supermarket', 'indomaret', 'alfamart', 'sembako', 'sayur', 'buah', 'bulanan'],
  ),
  IconKeywordOption(
    key: 'health',
    label: 'Kesehatan',
    keywords: ['kesehatan', 'obat', 'dokter', 'apotek', 'rs', 'rumah sakit', 'klinik', 'vitamin', 'gym', 'olahraga'],
  ),
  IconKeywordOption(
    key: 'book',
    label: 'Belajar',
    keywords: ['belajar', 'buku', 'kursus', 'les', 'kuliah', 'sekolah', 'seminar', 'ebook'],
  ),
  IconKeywordOption(
    key: 'briefcase',
    label: 'Freelance',
    keywords: ['freelance', 'kerja', 'kantor', 'bisnis', 'proyek', 'meeting', 'lembur'],
  ),
  IconKeywordOption(
    key: 'store',
    label: 'Usaha',
    keywords: ['usaha', 'toko', 'warung', 'jualan', 'dagang', 'umkm', 'omzet'],
  ),
  IconKeywordOption(
    key: 'trending_up',
    label: 'Investasi',
    keywords: ['investasi', 'saham', 'reksadana', 'kripto', 'obligasi', 'profit', 'cuan'],
  ),
  IconKeywordOption(
    key: 'coins',
    label: 'Cashback',
    keywords: ['cashback', 'koin', 'receh', 'kembalian', 'bunga', 'dividen'],
  ),
  IconKeywordOption(
    key: 'ice_cream',
    label: 'Dessert',
    keywords: ['es krim', 'ice cream', 'gelato', 'dessert', 'manis', 'matcha', 'jajan'],
  ),
  IconKeywordOption(
    key: 'cake',
    label: 'Kue',
    keywords: ['kue', 'cake', 'roti', 'bakery', 'ulang tahun', 'ultah', 'brownies'],
  ),
  IconKeywordOption(
    key: 'electricity',
    label: 'Listrik',
    keywords: ['listrik', 'pln', 'token', 'kwh', 'tagihan', 'energi'],
  ),
  IconKeywordOption(
    key: 'water',
    label: 'Air',
    keywords: ['air', 'pdam', 'galon', 'aqua', 'minum', 'tagihan'],
  ),
  IconKeywordOption(
    key: 'gas',
    label: 'Gas',
    keywords: ['gas', 'lpg', 'elpiji', 'dapur', 'masak', 'kompor'],
  ),
  IconKeywordOption(
    key: 'film',
    label: 'Bioskop',
    keywords: ['bioskop', 'film', 'movie', 'xxi', 'cgv', 'nonton', 'hiburan'],
  ),
  IconKeywordOption(
    key: 'ticket',
    label: 'Tiket',
    keywords: ['tiket', 'event', 'konser', 'kereta', 'bus', 'masuk', 'wahana'],
  ),
  IconKeywordOption(
    key: 'party',
    label: 'Acara',
    keywords: ['acara', 'pesta', 'party', 'kondangan', 'syukuran', 'arisan', 'nongkrong'],
  ),
  IconKeywordOption(
    key: 'camera',
    label: 'Foto',
    keywords: ['foto', 'kamera', 'fotografi', 'konten', 'studio', 'cetak'],
  ),
  IconKeywordOption(
    key: 'education',
    label: 'Pendidikan',
    keywords: ['pendidikan', 'kuliah', 'ukt', 'spp', 'sekolah', 'kampus', 'kursus', 'bootcamp'],
  ),
  IconKeywordOption(
    key: 'pet',
    label: 'Hewan',
    keywords: ['hewan', 'kucing', 'anjing', 'pet', 'pakan', 'pasir', 'dokter hewan', 'vet'],
  ),
  IconKeywordOption(
    key: 'family',
    label: 'Keluarga',
    keywords: ['keluarga', 'orang tua', 'ortu', 'anak', 'bayi', 'popok', 'susu', 'istri', 'suami'],
  ),
  IconKeywordOption(
    key: 'nature',
    label: 'Taman',
    keywords: ['taman', 'tanaman', 'bunga', 'kebun', 'pupuk', 'outdoor', 'alam', 'camping'],
  ),
  IconKeywordOption(
    key: 'bank',
    label: 'Bank',
    keywords: ['bank', 'admin', 'transfer', 'pajak', 'biaya', 'atm'],
  ),
  IconKeywordOption(
    key: 'credit_card',
    label: 'Cicilan',
    keywords: ['cicilan', 'kredit', 'kartu', 'paylater', 'angsuran', 'pinjaman', 'utang'],
  ),
  IconKeywordOption(
    key: 'cash',
    label: 'Tunai',
    keywords: ['tunai', 'cash', 'tarik tunai', 'uang', 'kertas', 'gaji'],
  ),
  IconKeywordOption(
    key: 'insurance',
    label: 'Asuransi',
    keywords: ['asuransi', 'bpjs', 'proteksi', 'kesehatan', 'jiwa', 'jaminan'],
  ),
  IconKeywordOption(
    key: 'trophy',
    label: 'Target',
    keywords: ['target', 'goal', 'hadiah', 'juara', 'reward', 'pencapaian'],
  ),
  IconKeywordOption(
    key: 'tag',
    label: 'Promo',
    keywords: ['promo', 'diskon', 'voucher', 'sale', 'murah', 'hemat', 'label'],
  ),
  IconKeywordOption(
    key: 'more_horiz',
    label: 'Lainnya',
    keywords: ['lainnya', 'other', 'umum', 'dll', 'macam-macam'],
  ),
];

/// Filters [options] by a Bahasa Indonesia search query.
List<IconKeywordOption> filterIconOptions(
  List<IconKeywordOption> options,
  String query,
) {
  final trimmed = query.trim();
  if (trimmed.isEmpty) return options;
  return options.where((o) => o.matches(trimmed)).toList(growable: false);
}

/// Filters savings-goal icon choices using the Indonesian keyword catalog.
List<({String key, String label})> filterSavingsIconChoices(
  List<({String key, String label})> choices,
  String query,
) {
  final trimmed = query.trim().toLowerCase();
  if (trimmed.isEmpty) return choices;
  return choices.where((choice) {
    if (choice.label.toLowerCase().contains(trimmed) ||
        choice.key.toLowerCase().contains(trimmed)) {
      return true;
    }
    for (final entry in kMihuuIconCatalog) {
      if (entry.key == choice.key && entry.matches(trimmed)) {
        return true;
      }
    }
    return false;
  }).toList(growable: false);
}
