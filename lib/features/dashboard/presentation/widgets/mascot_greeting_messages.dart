import 'dart:math';

import '../../../../core/theme/mihuu_design_system.dart';

/// Stores warm, non-guilt-tripping greeting lines shown on cold start.
///
/// Contains 40+ Indonesian phrases across time-of-day buckets and a general
/// pool, with optional nickname interpolation and no immediate repeats.
class MascotGreetingMessages {
  MascotGreetingMessages._();

  static final Random _random = Random();
  static String? _lastMessage;

  static const List<String> _morningWithName = [
    'Selamat pagi, {nama}! Semoga harimu ringan.',
    'Pagi, {nama}! Sudah siap menyambut hari dengan tenang?',
    'Halo pagi, {nama}! Pelan-pelan saja hari ini, ya.',
    'Selamat pagi, {nama}! Semoga banyak hal kecil yang bikin senyum.',
    'Pagi ceria, {nama}! Jangan lupa sarapan dan minum air.',
  ];

  static const List<String> _morning = [
    'Selamat pagi! Semoga harimu ringan.',
    'Pagi! Sudah siap menyambut hari dengan tenang?',
    'Halo pagi! Semoga hari ini ramah sama kamu.',
    'Pagi yang hangat! Jangan lupa minum air putih, ya.',
    'Selamat pagi! Satu langkah kecil hari ini sudah cukup banget.',
  ];

  static const List<String> _afternoonWithName = [
    'Selamat siang, {nama}! Jangan lupa istirahat sebentar.',
    'Siang, {nama}! Tarik napas dulu, sudah makan siang?',
    'Halo siang, {nama}! Semoga siangmu tetap adem dan lancar.',
    'Selamat siang, {nama}! Kamu sudah bekerja keras pagi ini.',
  ];

  static const List<String> _afternoon = [
    'Selamat siang! Jangan lupa istirahat sebentar.',
    'Siang! Tarik napas dulu, sudah makan siang?',
    'Halo siang! Semoga energimu tetap terjaga.',
    'Siang yang cerah! Jangan lupa minum air, ya.',
  ];

  static const List<String> _eveningWithName = [
    'Selamat sore, {nama}! Waktunya pelan-pelan rileks.',
    'Sore, {nama}! Terima kasih sudah melewati hari ini.',
    'Halo sore, {nama}! Gimana rasanya hari ini?',
    'Selamat sore, {nama}! Kamu sudah melakukan yang terbaik.',
  ];

  static const List<String> _evening = [
    'Selamat sore! Waktunya pelan-pelan rileks.',
    'Sore! Terima kasih sudah bertahan sejauh ini hari ini.',
    'Halo sore! Duduk sebentar dan tarik napas lega, ya.',
    'Sore yang hangat! Semoga pulangmu nanti lancar.',
  ];

  static const List<String> _nightWithName = [
    'Selamat malam, {nama}! Waktunya beristirahat dengan tenang.',
    'Malam, {nama}! Terima kasih sudah berjuang hari ini.',
    'Halo malam, {nama}! Jangan lupa tidur cukup, ya.',
    'Selamat malam, {nama}! Lepaskan penatmu pelan-pelan.',
  ];

  static const List<String> _night = [
    'Selamat malam! Waktunya beristirahat dengan tenang.',
    'Malam! Terima kasih sudah berjuang hari ini.',
    'Halo malam! Jangan lupa tidur cukup, ya.',
    'Malam yang tenang! Kamu boleh istirahat sekarang.',
  ];

  static const List<String> _general = [
    'Pelan-pelan menabung juga tetap maju, kok.',
    'Kamu sudah berusaha keras. Aku bangga!',
    'Jangan lupa minum air, ya.',
    'Tidak apa-apa kalau hari ini terasa pelan.',
    'Setiap langkah kecil tetap berarti besar.',
    'Aku senang kamu mampir lagi hari ini.',
    'Tarik napas dulu. Semuanya baik-baik saja.',
    'Kamu sudah melakukan lebih baik dari yang kamu kira.',
    'Semoga dompet dan hatimu sama-sama tenang hari ini.',
    'Ada aku di sini menemani harimu.',
    'Boleh istirahat kalau lelah, besok kita lanjut lagi.',
    'Hal-hal baik sedang pelan-pelan mendekat.',
    'Terima kasih sudah merawat dirimu dengan sabar.',
    'Hari ini cukup jalani satu hal demi satu hal.',
    'Aku selalu senang melihatmu kembali.',
    'Jangan lupa senyum sedikit hari ini, ya.',
    'Kamu berhak merasa bangga pada dirimu sendiri.',
    'Pelan tapi pasti, itu tetap kemajuan.',
    'Semoga hari ini membawa kabar baik untukmu.',
    'Istirahat itu juga bagian dari menjaga diri.',
  ];

  /// Picks a random greeting matching the current time of day without
  /// repeating the previous message.
  static String pick({
    required DateTime now,
    String? nickname,
  }) {
    final trimmedName = nickname?.trim() ?? '';
    final hasName = trimmedName.isNotEmpty;
    final hour = now.hour;

    final timePool = switch (hour) {
      >= 5 && < 11 => hasName ? _morningWithName : _morning,
      >= 11 && < 15 => hasName ? _afternoonWithName : _afternoon,
      >= 15 && < 18 => hasName ? _eveningWithName : _evening,
      _ => hasName ? _nightWithName : _night,
    };

    final candidates = <String>[
      ...timePool.map(
        (line) => hasName ? line.replaceAll('{nama}', trimmedName) : line,
      ),
      ..._general,
    ];

    final filtered = candidates.length > 1
        ? candidates.where((m) => m != _lastMessage).toList()
        : candidates;

    final chosen = filtered[_random.nextInt(filtered.length)];
    _lastMessage = chosen;
    return chosen;
  }

  /// Short bubble text shown while the user is petting the mascot.
  static String petResponse(MihuuMascotCharacter character) {
    return switch (character) {
      MihuuMascotCharacter.bear => 'grrr hangat~',
      MihuuMascotCharacter.pastelCat ||
      MihuuMascotCharacter.moonCat ||
      MihuuMascotCharacter.strawberryCat ||
      MihuuMascotCharacter.none =>
        'purrr~',
    };
  }
}
