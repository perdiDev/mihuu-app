enum MihuuFontFamily {
  plusJakartaSans(
    displayName: 'Modern Bersih',
    subtitle: 'Plus Jakarta Sans — rapi & tegas',
    familyName: 'PlusJakartaSans',
  ),
  dmSans(
    displayName: 'Rounded Imut',
    subtitle: 'DM Sans — membulat & ramah',
    familyName: 'DMSans',
  ),
  inter(
    displayName: 'Jurnal Hangat',
    subtitle: 'Inter — nyaman dibaca panjang',
    familyName: 'Inter',
  ),
  poppins(
    displayName: 'Bulat Modern',
    subtitle: 'Poppins — geometris & ceria',
    familyName: 'Poppins',
  ),
  nunito(
    displayName: 'Imut Lembut',
    subtitle: 'Nunito — bulat halus & hangat',
    familyName: 'Nunito',
  ),
  quicksand(
    displayName: 'Kapsul Manis',
    subtitle: 'Quicksand — ringan & playful',
    familyName: 'Quicksand',
  ),
  outfit(
    displayName: 'Minimal Futuristik',
    subtitle: 'Outfit — simetris & bersih',
    familyName: 'Outfit',
  ),
  manrope(
    displayName: 'Rapi Elegan',
    subtitle: 'Manrope — seimbang & tajam',
    familyName: 'Manrope',
  ),
  lora(
    displayName: 'Klasik Serif',
    subtitle: 'Lora — hangat ala buku jurnal',
    familyName: 'Lora',
  ),
  playfairDisplay(
    displayName: 'Editorial Mewah',
    subtitle: 'Playfair Display — serif berkarakter',
    familyName: 'PlayfairDisplay',
  ),
  merriweather(
    displayName: 'Novel Nyaman',
    subtitle: 'Merriweather — serif tegas & terbaca',
    familyName: 'Merriweather',
  ),
  caveat(
    displayName: 'Tulisan Tangan',
    subtitle: 'Caveat — santai & personal',
    familyName: 'Caveat',
  ),
  spaceGrotesk(
    displayName: 'Brutalist Unik',
    subtitle: 'Space Grotesk — modern & edgy',
    familyName: 'SpaceGrotesk',
  ),
  jetBrainsMono(
    displayName: 'Kode & Pixel',
    subtitle: 'JetBrains Mono — monospaced presisi',
    familyName: 'JetBrainsMono',
  ),
  system(
    displayName: 'Sistem',
    subtitle: 'Ikuti font bawaan perangkat',
    familyName: null,
  );

  const MihuuFontFamily({
    required this.displayName,
    required this.subtitle,
    required this.familyName,
  });

  final String displayName;
  final String subtitle;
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
  ),
  kucingLucu(
    displayName: 'Kucing Lucu',
    subtitle: 'Susu stroberi lembut dengan kucing animasi',
  ),
  beruangMadu(
    displayName: 'Beruang Madu',
    subtitle: 'Karamel hangat dan madu dengan beruang imut',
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
