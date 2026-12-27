import 'dart:math';

import '../../../../core/theme/mihuu_design_system.dart';

/// Stores warm, personal, non-guilt-tripping greeting lines shown on cold start.
///
/// Contains 80+ Indonesian phrases across time-of-day buckets and a general
/// pool, strongly preferring personalized `{nama}` lines when a nickname is set
/// and avoiding immediate repeats.
class MascotGreetingMessages {
  MascotGreetingMessages._();

  static final Random _random = Random();
  static String? _lastMessage;

  static const List<String> _morningWithName = [
    'Pagi, {nama}! Semoga hari ini terasa enteng ya.',
    'Selamat pagi, {nama}! Jangan lupa sarapan biar fokus.',
    'Bangun juga akhirnya, {nama}~ Semoga harimu manis!',
    'Halo pagi, {nama}! Kita jalani hari ini pelan-pelan aja.',
    'Pagi cerah buat kamu, {nama}! Ada rencana seru hari ini?',
    'Selamat pagi, {nama}! Minum air putih dulu sebelum mulai, ya.',
    'Pagi, {nama}! Aku siap nemenin catatanmu hari ini.',
    'Hai {nama}, semoga banyak kejutan kecil yang bikin senyum pagi ini.',
  ];

  static const List<String> _morning = [
    'Pagi! Semoga hari ini terasa enteng buat kamu.',
    'Selamat pagi! Jangan lupa sarapan biar bertenaga.',
    'Halo pagi! Kita jalani hari ini pelan-pelan aja, ya.',
    'Pagi yang hangat! Minum air putih dulu sebelum mulai.',
    'Selamat pagi! Satu langkah kecil hari ini sudah keren banget.',
    'Pagi! Semoga hari ini ramah dan lancar buat kamu.',
    'Hai pagi! Semoga ada banyak hal kecil yang bikin senyum.',
  ];

  static const List<String> _afternoonWithName = [
    'Siang, {nama}! Jangan kelewatan makan siang, ya.',
    'Halo {nama}, tarik napas sebentar di tengah sibuknya hari.',
    'Selamat siang, {nama}! Kerja kerasmu pagi ini keren banget.',
    'Siang gini enak minum yang segar ya, {nama}.',
    'Hai {nama}! Kalau sudah capek, rehat 5 menit tidak apa-apa kok.',
    'Selamat siang, {nama}! Semoga sisa harimu tetap adem dan lancar.',
    'Siang, {nama}! Masih semangat? Aku di sini nemenin.',
  ];

  static const List<String> _afternoon = [
    'Siang! Jangan kelewatan makan siang, ya.',
    'Halo siang! Tarik napas sebentar di tengah sibuknya hari.',
    'Selamat siang! Kerja kerasmu pagi ini keren banget.',
    'Siang gini enak minum yang segar dan istirahat sebentar.',
    'Hai! Kalau sudah capek, rehat 5 menit tidak apa-apa kok.',
    'Selamat siang! Semoga energimu tetap terjaga sampai sore.',
  ];

  static const List<String> _eveningWithName = [
    'Sore, {nama}! Gimana rasanya hari ini?',
    'Selamat sore, {nama}! Waktunya mulai rileks pelan-pelan.',
    'Hai {nama}, terima kasih sudah melewati hari ini dengan baik.',
    'Sore yang hangat, {nama}! Semoga perjalanan pulangmu lancar.',
    'Selamat sore, {nama}! Duduk sebentar, tarik napas lega, ya.',
    'Halo sore, {nama}! Bangga banget sama usahamu hari ini.',
    'Sore, {nama}! Jangan lupa kasih jeda buat diri sendiri.',
  ];

  static const List<String> _evening = [
    'Sore! Waktunya mulai rileks pelan-pelan.',
    'Selamat sore! Terima kasih sudah bertahan sejauh ini hari ini.',
    'Halo sore! Duduk sebentar dan tarik napas lega, ya.',
    'Sore yang hangat! Semoga perjalanan pulangmu lancar.',
    'Hai sore! Bangga banget sama usahamu hari ini.',
    'Selamat sore! Jangan lupa kasih jeda buat diri sendiri.',
  ];

  static const List<String> _nightWithName = [
    'Malam, {nama}! Waktunya lepas penat pelan-pelan.',
    'Selamat malam, {nama}! Terima kasih sudah berjuang hari ini.',
    'Hai {nama}, belum tidur? Jangan begadang terlalu larut, ya.',
    'Malam tenang buat kamu, {nama}. Besok kita lanjut lagi.',
    'Selamat malam, {nama}! Kamu sudah cukup hebat hari ini.',
    'Halo malam, {nama}! Semoga tidurmu nyenyak nanti.',
    'Malam, {nama}! Taruh dulu bebannya, sekarang waktunya istirahat.',
    'Hai {nama}, sebelum tidur jangan lupa minum air hangat dikit ya.',
  ];

  static const List<String> _night = [
    'Malam! Waktunya lepas penat pelan-pelan.',
    'Selamat malam! Terima kasih sudah berjuang hari ini.',
    'Belum tidur? Jangan begadang terlalu larut, ya.',
    'Malam yang tenang! Kamu boleh istirahat sekarang.',
    'Selamat malam! Kamu sudah cukup hebat hari ini.',
    'Halo malam! Semoga tidurmu nyenyak nanti.',
  ];

  static const List<String> _generalWithName = [
    'Hei {nama}, kangen deh! Senang lihat kamu mampir lagi.',
    '{nama}, pelan-pelan menabung juga tetap maju kok.',
    'Kamu sudah berusaha keras, {nama}. Aku bangga!',
    'Jangan lupa minum air ya, {nama}.',
    'Tidak apa-apa kalau hari ini terasa pelan, {nama}.',
    'Aku selalu senang kalau {nama} buka aku.',
    'Tarik napas dulu, {nama}. Semuanya baik-baik saja.',
    'Semoga dompet dan hati {nama} sama-sama tenang hari ini.',
    'Ada aku di sini nemenin {nama}, kapan pun butuh.',
    'Kalau lelah istirahat dulu ya, {nama}. Besok kita lanjut.',
    'Hal-hal baik sedang pelan-pelan mendekat ke {nama}.',
    'Terima kasih sudah merawat dirimu dengan sabar, {nama}.',
    'Satu hal dulu saja, {nama}. Tidak usah buru-buru.',
    'Jangan lupa senyum sedikit hari ini ya, {nama}!',
    '{nama}, kamu berhak merasa bangga pada dirimu sendiri.',
    'Pelan tapi pasti itu tetap kemajuan, {nama}.',
    'Semoga hari ini bawa kabar baik buat {nama}.',
    'Istirahat itu juga bagian dari menjaga diri, {nama}.',
    'Aku siap catat apa pun bareng {nama} hari ini!',
    'Hei {nama}, kamu sudah melakukan lebih baik dari yang kamu kira.',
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

    final generalPool = hasName ? _generalWithName : _general;

    final candidates = <String>[
      ...timePool,
      ...generalPool,
    ]
        .map((line) => hasName ? line.replaceAll('{nama}', trimmedName) : line)
        .toList();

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
