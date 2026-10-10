import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_planner.dart';

/// Batas ke notifikasi lokal ponsel. Dipisah sebagai antarmuka supaya
/// [ReminderController] bisa diuji tanpa platform.
abstract class NotificationGateway {
  /// Meminta izin notifikasi. True jika diberikan.
  Future<bool> requestPermission();

  /// Izin notifikasi sedang aktif di ponsel.
  Future<bool> isGranted();

  /// Buka pengaturan notifikasi aplikasi di ponsel.
  Future<void> openSystemSettings();

  /// Ganti semua jadwal lama dengan [slots].
  Future<void> replaceAll(List<ReminderSlot> slots);
}

/// Implementasi nyata dengan `flutter_local_notifications` + `timezone`.
class LocalNotificationGateway implements NotificationGateway {
  LocalNotificationGateway([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  static const _channelId = 'daily_reminder';

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('Zona waktu tidak terbaca, memakai UTC: $e');
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_stat_bangkit'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    if (Platform.isAndroid) {
      return await _android?.requestNotificationsPermission() ?? false;
    }
    if (Platform.isIOS) {
      return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
    }
    return false;
  }

  @override
  Future<bool> isGranted() async {
    await _init();
    if (Platform.isAndroid) {
      return await _android?.areNotificationsEnabled() ?? false;
    }
    if (Platform.isIOS) {
      return (await _ios?.checkPermissions())?.isEnabled ?? false;
    }
    return false;
  }

  @override
  Future<void> openSystemSettings() async {
    await _init();
    if (Platform.isAndroid) {
      await _android?.openAppNotificationSettings();
    } else if (Platform.isIOS) {
      await _ios?.openAppNotificationSettings();
    }
  }

  @override
  Future<void> replaceAll(List<ReminderSlot> slots) async {
    await _init();
    await _plugin.cancelAll();
    for (final s in slots) {
      await _plugin.zonedSchedule(
        id: s.id,
        title: ReminderPlanner.title,
        body: s.body,
        scheduledDate: tz.TZDateTime(
          tz.local,
          s.at.year,
          s.at.month,
          s.at.day,
          s.at.hour,
          s.at.minute,
        ),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            'Pengingat harian',
            channelDescription:
                'Satu ajakan singkat setiap hari untuk membaca hadist.',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        // Tidak perlu izin alarm tepat; selisih beberapa menit tidak masalah.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
