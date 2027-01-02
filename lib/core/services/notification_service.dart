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

  static const List<String> cuteReminderMessagesEn = [
    'Hihuu, what did you spend on today? Log it so you do not forget.',
    'Your wallet misses you~ Any spending today you have not logged?',
    'Just a second! Log today\'s transactions so tomorrow feels calmer.',
    'Hey! Did that coffee or snack make it into Mihuu yet?',
    'Time to check your wallet before bed. Keep your streak alive!',
  ];

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      _configureLocalTimezone();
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

  void _configureLocalTimezone() {
    final localOffset = DateTime.now().timeZoneOffset;
    // Prefer standard Indonesian timezones when offset matches WIB/WITA/WIT.
    const preferredByHours = <int, String>{
      7: 'Asia/Jakarta',
      8: 'Asia/Makassar',
      9: 'Asia/Jayapura',
    };
    if (localOffset.inMinutes % 60 == 0) {
      final preferredName = preferredByHours[localOffset.inHours];
      if (preferredName != null) {
        final loc = tz.timeZoneDatabase.locations[preferredName];
        if (loc != null) {
          tz.setLocalLocation(loc);
          return;
        }
      }
    }
    for (final loc in tz.timeZoneDatabase.locations.values) {
      if (loc.currentTimeZone.offset == localOffset) {
        tz.setLocalLocation(loc);
        return;
      }
    }
  }

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    String? nickname,
    bool isEn = false,
  }) async {
    await initialize();
    if (!_initialized) return;
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();

      final nowLocal = DateTime.now();
      var targetLocal = DateTime(
        nowLocal.year,
        nowLocal.month,
        nowLocal.day,
        hour,
        minute,
      );
      if (targetLocal.isBefore(nowLocal)) {
        targetLocal = targetLocal.add(const Duration(days: 1));
      }
      final scheduled = tz.TZDateTime.from(targetLocal, tz.local);

      final message = _pickMessage(nickname, isEn: isEn);
      await _plugin.zonedSchedule(
        id: _dailyReminderId,
        title: isEn ? 'Mihuu Reminder' : 'Pengingat Mihuu',
        body: message,
        scheduledDate: scheduled,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'mihuu_daily_reminder',
            isEn ? 'Mihuu Daily Reminder' : 'Pengingat Harian Mihuu',
            channelDescription: isEn
                ? 'Casual daily reminder to log your finances'
                : 'Pengingat santai harian untuk mencatat keuangan',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: const DarwinNotificationDetails(),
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

  Future<void> showTestNotification({
    String? nickname,
    bool isEn = false,
  }) async {
    await initialize();
    if (!_initialized) return;
    try {
      await _plugin.show(
        id: _dailyReminderId + 1,
        title: isEn ? 'Mihuu Reminder' : 'Pengingat Mihuu',
        body: _pickMessage(nickname, isEn: isEn),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'mihuu_daily_reminder',
            isEn ? 'Mihuu Daily Reminder' : 'Pengingat Harian Mihuu',
            channelDescription: isEn
                ? 'Casual daily reminder to log your finances'
                : 'Pengingat santai harian untuk mencatat keuangan',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: const DarwinNotificationDetails(),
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
    bool isEn = false,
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
      final title = isEn
          ? (isWarranty
              ? 'Warranty for "$itemName" ending soon'
              : 'Time to restock "$itemName"')
          : (isWarranty
              ? 'Garansi "$itemName" hampir habis'
              : 'Waktunya restock "$itemName"');
      final body = isEn
          ? (isWarranty
              ? 'Check your item and receipt before the warranty expires.'
              : 'Estimated lifespan is almost up, prepare your restock budget.')
          : (isWarranty
              ? 'Cek kondisi barang dan strukmu sebelum masa garansi selesai ya.'
              : 'Perkiraan masa pakai hampir habis, yuk siapkan budget restock.');
      await _plugin.zonedSchedule(
        id: 5000 + itemId,
        title: title,
        body: body,
        scheduledDate: target,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'mihuu_item_reminders',
            isEn ? 'Warranty & Restock Reminders' : 'Pengingat Garansi & Restock',
            channelDescription: isEn
                ? 'Reminders for warranty expiry and item restock timing'
                : 'Pengingat masa garansi dan waktu restock barang',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: const DarwinNotificationDetails(),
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

  Future<void> showBudgetAlertNotification({
    required int notificationId,
    required String title,
    required String body,
    bool isEn = false,
  }) async {
    await initialize();
    if (!_initialized) return;
    try {
      await _plugin.show(
        id: notificationId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'mihuu_budget_alerts',
            isEn ? 'Budget Alerts' : 'Alert Budget',
            channelDescription: isEn
                ? 'Alerts when your spending approaches or exceeds a budget limit'
                : 'Pengingat saat pengeluaran mendekati atau melewati batas budget',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    } on Exception catch (_) {
      // Ignore gracefully.
    }
  }

  String _pickMessage(String? nickname, {bool isEn = false}) {
    final messages = isEn ? cuteReminderMessagesEn : cuteReminderMessages;
    final msg = messages[Random().nextInt(messages.length)];
    final name = nickname?.trim() ?? '';
    if (name.isEmpty) return msg;
    return '$name, $msg';
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
