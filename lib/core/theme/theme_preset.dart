enum MihuuFontFamily {
  plusJakartaSans(
    displayName: 'Plus Jakarta Sans',
    familyName: 'PlusJakartaSans',
  ),
  inter(
    displayName: 'Inter',
    familyName: 'Inter',
  ),
  dmSans(
    displayName: 'DM Sans',
    familyName: 'DMSans',
  ),
  system(
    displayName: 'Sistem',
    familyName: null,
  );

  const MihuuFontFamily({
    required this.displayName,
    required this.familyName,
  });

  final String displayName;
  final String? familyName;

  static MihuuFontFamily fromName(String? value) {
    for (final font in MihuuFontFamily.values) {
      if (font.name == value) return font;
    }
    return MihuuFontFamily.plusJakartaSans;
  }
}

enum MihuuAppearanceMode {
  system(displayName: 'Otomatis', subtitle: 'Ikuti perangkat'),
  light(displayName: 'Terang', subtitle: 'Selalu terang'),
  dark(displayName: 'Gelap', subtitle: 'Selalu gelap');

  const MihuuAppearanceMode({
    required this.displayName,
    required this.subtitle,
  });

  final String displayName;
  final String subtitle;

  static MihuuAppearanceMode fromName(String? value) {
    for (final mode in MihuuAppearanceMode.values) {
      if (mode.name == value) return mode;
    }
    return MihuuAppearanceMode.system;
  }
}

enum MihuuThemePreset {
  minimal(
    displayName: 'Minimal',
    subtitle: 'Bersih, tenang, garis tipis modern',
  ),
  brutalist(
    displayName: 'Brutalist',
    subtitle: 'Sudut tajam, garis tebal, kontras tegas',
  ),
  pill(
    displayName: 'Pill',
    subtitle: 'Serba membulat kapsul dan lapang',
  ),
  pixel(
    displayName: 'Pixel',
    subtitle: 'Retro kotak 8-bit dengan grid piksel',
  ),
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
    return MihuuThemePreset.minimal;
  }
}
