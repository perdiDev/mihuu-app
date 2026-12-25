import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/l10n/app_language.dart';
import 'package:mihuu/core/l10n/app_strings.dart';
import 'package:mihuu/features/settings/presentation/providers/user_profile_provider.dart';

void main() {
  group('AppLanguage', () {
    test('defaults to Indonesian for null or unknown storage keys', () {
      expect(AppLanguage.fromStorageKey(null), AppLanguage.id);
      expect(AppLanguage.fromStorageKey(''), AppLanguage.id);
      expect(AppLanguage.fromStorageKey('jp'), AppLanguage.id);
    });

    test('parses English storage key', () {
      expect(AppLanguage.fromStorageKey('en'), AppLanguage.en);
      expect(AppLanguage.en.isEnglish, isTrue);
      expect(AppLanguage.en.localeCode, 'en_US');
    });

    test('Indonesian metadata matches default', () {
      expect(AppLanguage.id.isIndonesian, isTrue);
      expect(AppLanguage.id.localeCode, 'id_ID');
      expect(AppLanguage.id.displayName, 'Bahasa Indonesia');
    });
  });

  group('AppStrings', () {
    test('returns Indonesian tab labels by default', () {
      const s = AppStrings(AppLanguage.id);
      expect(s.tabLabel('beranda'), 'Beranda');
      expect(s.tabLabel('riwayat'), 'Transaksi');
      expect(s.tabLabel('pengaturan'), 'Pengaturan');
    });

    test('returns English tab labels when set to en', () {
      const s = AppStrings(AppLanguage.en);
      expect(s.tabLabel('beranda'), 'Home');
      expect(s.tabLabel('riwayat'), 'Transactions');
      expect(s.tabLabel('pengaturan'), 'Settings');
    });
  });

  group('UserProfileState greetings', () {
    test('defaults to Indonesian greeting', () {
      const state = UserProfileState(nickname: 'Budi');
      expect(state.language, AppLanguage.id);
      expect(state.greetingFor(DateTime(2026, 1, 1, 8)), 'Selamat pagi, Budi!');
      expect(state.subGreetingFor(DateTime(2026, 1, 1, 8)), 'Yuk catat jajan hari ini.');
    });

    test('switches greeting to English', () {
      const state = UserProfileState(
        nickname: 'Budi',
        language: AppLanguage.en,
      );
      expect(state.greetingFor(DateTime(2026, 1, 1, 8)), 'Good morning, Budi!');
      expect(
        state.subGreetingFor(DateTime(2026, 1, 1, 8)),
        "Let's log today's spending.",
      );
    });
  });
}
