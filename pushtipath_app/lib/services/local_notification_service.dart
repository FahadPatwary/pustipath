import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationService {
  static final LocalNotificationService _instance =
      LocalNotificationService._();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelId = 'pushtipath_reminders';
  static const _channelName = 'PushtiPath Reminders';
  static const _channelDesc = 'Health reminders for mothers and children';

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Dhaka'));
    } catch (_) {}

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    await _createChannel();
    _initialized = true;
  }

  Future<void> _createChannel() async {
    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDesc,
      importance: Importance.high,
      enableVibration: true,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    if (!_initialized) await initialize();
    final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);
    if (tzDate.isBefore(tz.TZDateTime.now(tz.local))) return;

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzDate,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> scheduleAncReminder({
    required int baseId,
    required DateTime ancDate,
    required String visitLabel,
  }) async {
    await scheduleNotification(
      id: baseId,
      title: 'ANC ভিজিট আগামীকাল',
      body: '$visitLabel — আগামীকাল আপনার প্রসবপূর্ব পরীক্ষা আছে। প্রস্তুত থাকুন।',
      scheduledDate: ancDate.subtract(const Duration(days: 1)),
    );
    await scheduleNotification(
      id: baseId + 1,
      title: 'ANC ভিজিট ২ ঘণ্টা পরে',
      body: '$visitLabel — ২ ঘণ্টা পরে আপনার প্রসবপূর্ব পরীক্ষা আছে।',
      scheduledDate: ancDate.subtract(const Duration(hours: 2)),
    );
  }

  Future<void> scheduleVaccineReminder({
    required int baseId,
    required DateTime vaccineDate,
    required String vaccineName,
  }) async {
    await scheduleNotification(
      id: baseId,
      title: 'টিকা আগামীকাল',
      body: '$vaccineName টিকার তারিখ আগামীকাল। সময়মতো যান।',
      scheduledDate: vaccineDate.subtract(const Duration(days: 1)),
    );
    final dayOf = DateTime(
        vaccineDate.year, vaccineDate.month, vaccineDate.day, 8);
    await scheduleNotification(
      id: baseId + 1,
      title: 'আজকে টিকার দিন',
      body: 'আজ $vaccineName টিকা দেওয়ার দিন। ভুলবেন না!',
      scheduledDate: dayOf,
    );
  }

  Future<void> scheduleDailyMedicineReminder({
    required int id,
    required String medicineName,
    required int hour,
    required int minute,
  }) async {
    if (!_initialized) await initialize();

    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      'ওষুধ খাওয়ার সময়',
      '$medicineName খাওয়ার সময় হয়েছে।',
      scheduled,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> scheduleChwVisitReminder({
    required int id,
    required DateTime visitDate,
    required String chwName,
  }) async {
    await scheduleNotification(
      id: id,
      title: 'স্বাস্থ্যকর্মীর ভিজিট আগামীকাল',
      body: '$chwName আগামীকাল আপনার বাড়িতে আসবেন। প্রস্তুত থাকুন।',
      scheduledDate: visitDate.subtract(const Duration(hours: 24)),
    );
  }

  Future<void> showImmediate({
    required int id,
    required String title,
    required String body,
  }) async {
    if (!_initialized) await initialize();
    await _plugin.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  Future<void> cancel(int id) async => _plugin.cancel(id);
  Future<void> cancelAll() async => _plugin.cancelAll();

  void debugListPending() {
    _plugin.pendingNotificationRequests().then((list) {
      for (final n in list) {
        debugPrint('Pending: id=${n.id} title=${n.title}');
      }
    });
  }
}
