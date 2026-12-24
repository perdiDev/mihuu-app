import 'dart:math';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const int _dailyReminderId = 2026;

  static const List<String> cuteReminderMessages = [
    'Hihuu, hari ini habis jajan apa aja? Yuk catat biar nggak lupa.',
    'Dompetnya kangen nih~ Ada pengeluaran hari ini yang belum dicatat?',
    'Sebentar aja kok! Catat transaksi hari ini biar besok makin tenang.',
    'Hai! Kopi atau jajanan tadi udah masuk Mihuu belum nih?',
    'Waktunya cek dompet sebelum tidur. Yuk jaga streak kamu tetap nyala!',
  ];

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwin = DarwinInitializationSettings();
      const settings = InitializationSettings(
        android: android,
        iOS: darwin,
        macOS: darwin,
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } on Exception catch (_) {
      // Safe no-op on unsupported desktop/test environments.
    }
  }

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    String? nickname,
  }) async {
    await initialize();
    if (!_initialized) return;
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();

      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      final message = _pickMessage(nickname);
      await _plugin.zonedSchedule(
        id: _dailyReminderId,
        title: 'Pengingat Mihuu',
        body: message,
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'mihuu_daily_reminder',
            'Pengingat Harian Mihuu',
            channelDescription: 'Pengingat santai harian untuk mencatat keuangan',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } on Exception catch (_) {
      // Ignore platform scheduling errors gracefully.
    }
  }

  Future<void> cancelDailyReminder() async {
    await initialize();
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: _dailyReminderId);
    } on Exception catch (_) {
      // Ignore gracefully.
    }
  }

  Future<bool?> areNotificationsEnabled() async {
    await initialize();
    if (!_initialized) return null;
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await androidPlugin?.areNotificationsEnabled();
    } on Exception catch (_) {
      return null;
    }
  }

  Future<bool?> requestNotificationsPermission() async {
    await initialize();
    if (!_initialized) return null;
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await androidPlugin?.requestNotificationsPermission();
    } on Exception catch (_) {
      return null;
    }
  }

  Future<bool?> canScheduleExactAlarms() async {
    await initialize();
    if (!_initialized) return null;
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await androidPlugin?.canScheduleExactNotifications();
    } on Exception catch (_) {
      return null;
    }
  }

  Future<void> showTestNotification({String? nickname}) async {
    await initialize();
    if (!_initialized) return;
    try {
      await _plugin.show(
        id: _dailyReminderId + 1,
        title: 'Pengingat Mihuu',
        body: _pickMessage(nickname),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'mihuu_daily_reminder',
            'Pengingat Harian Mihuu',
            channelDescription: 'Pengingat santai harian untuk mencatat keuangan',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } on Exception catch (_) {
      // Ignore gracefully.
    }
  }

  Future<void> scheduleItemReminder({
    required int itemId,
    required String itemName,
    required bool isWarranty,
    required DateTime expiryDate,
  }) async {
    await initialize();
    if (!_initialized) return;
    try {
      final remindAt = expiryDate.subtract(
        Duration(days: isWarranty ? 7 : 3),
      );
      final target = tz.TZDateTime.from(
        DateTime(remindAt.year, remindAt.month, remindAt.day, 9, 0),
        tz.local,
      );
      if (target.isBefore(tz.TZDateTime.now(tz.local))) return;
      final title = isWarranty
          ? 'Garansi "$itemName" hampir habis'
          : 'Waktunya restock "$itemName"';
      final body = isWarranty
          ? 'Cek kondisi barang dan strukmu sebelum masa garansi selesai ya.'
          : 'Perkiraan masa pakai hampir habis, yuk siapkan budget restock.';
      await _plugin.zonedSchedule(
        id: 5000 + itemId,
        title: title,
        body: body,
        scheduledDate: target,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'mihuu_item_reminders',
            'Pengingat Garansi & Restock',
            channelDescription: 'Pengingat masa garansi dan waktu restock barang',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } on Exception catch (_) {
      // Ignore gracefully.
    }
  }

  Future<void> cancelItemReminder(int itemId) async {
    await initialize();
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: 5000 + itemId);
    } on Exception catch (_) {
      // Ignore gracefully.
    }
  }

  String _pickMessage(String? nickname) {
    final msg =
        cuteReminderMessages[Random().nextInt(cuteReminderMessages.length)];
    final name = nickname?.trim() ?? '';
    if (name.isEmpty) return msg;
    return '$name, $msg';
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
