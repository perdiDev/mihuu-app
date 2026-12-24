/// Supported UI languages for Mihuu.
///
/// Defaults to [AppLanguage.id] (Bahasa Indonesia).
enum AppLanguage {
  id(
    storageKey: 'id',
    localeCode: 'id_ID',
    displayName: 'Bahasa Indonesia',
    shortLabel: 'ID',
  ),
  en(
    storageKey: 'en',
    localeCode: 'en_US',
    displayName: 'English',
    shortLabel: 'EN',
  );

  const AppLanguage({
    required this.storageKey,
    required this.localeCode,
    required this.displayName,
    required this.shortLabel,
  });

  final String storageKey;
  final String localeCode;
  final String displayName;
  final String shortLabel;

  bool get isIndonesian => this == AppLanguage.id;
  bool get isEnglish => this == AppLanguage.en;

  static AppLanguage fromStorageKey(String? key) {
    if (key == 'en') return AppLanguage.en;
    return AppLanguage.id;
  }
}
