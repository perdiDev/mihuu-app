/// Pure Dart model for the in-app "Apa yang Baru?" release notes card.
class ChangelogEntry {
  const ChangelogEntry({
    required this.version,
    required this.title,
    required this.highlights,
    required this.personalNote,
  });

  final String version;
  final String title;
  final List<String> highlights;
  final String personalNote;
}

class MihuuChangelog {
  const MihuuChangelog._();

  static const String currentVersion = '1.1.0';

  static const ChangelogEntry latest = ChangelogEntry(
    version: currentVersion,
    title: 'Ada yang Baru di Mihuu v1.1!',
    highlights: [
      'Tombol + gestural: tahan & geser untuk Scan Struk, Pemasukan, atau Transfer.',
      'Header tanggal menempel di Riwayat lengkap dengan subtotal harian.',
      'Pratinjau cepat (Peek & Pop) dan penanda titik halus untuk pengeluaran besar.',
      'Grafik tren bisa digeser jari & pembanding dua bulan berdampingan.',
      'Jeda kunci PIN pintar, Hero zoom foto struk, & Mode Pamer / Latihan.',
    ],
    personalNote:
        'Semoga makin nyaman mencatat bareng Mihuu setiap hari ya!',
  );

  static bool shouldShow({
    required String? lastSeenVersion,
    String current = currentVersion,
  }) {
    return lastSeenVersion != current;
  }
}
