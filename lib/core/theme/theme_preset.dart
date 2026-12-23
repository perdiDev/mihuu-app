enum MihuuThemePreset {
  mihuuPastel(
    displayName: 'Mihuu Pastel',
    subtitle: 'Krem-pink hangat dengan telinga kucing',
  ),
  popKomik(
    displayName: 'Pop Komik',
    subtitle: 'Kuning mentega, mint, dan bayangan tegas',
  ),
  awanKapas(
    displayName: 'Awan Kapas',
    subtitle: 'Biru bayi dan lavender super lembut',
  ),
  bukuJurnal(
    displayName: 'Buku Jurnal',
    subtitle: 'Kertas beige, matcha sage, dan dot grid',
  ),
  kacaKristal(
    displayName: 'Kaca Kristal',
    subtitle: 'Kilau lilac dan rose quartz semi-transparan',
  ),
  kucingMalam(
    displayName: 'Kucing Malam',
    subtitle: 'Indigo gelap tenang dengan emas bulan',
  );

  const MihuuThemePreset({
    required this.displayName,
    required this.subtitle,
  });

  final String displayName;
  final String subtitle;

  static MihuuThemePreset fromName(String? value) {
    for (final preset in MihuuThemePreset.values) {
      if (preset.name == value) return preset;
    }
    return MihuuThemePreset.mihuuPastel;
  }
}
