import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import '../models/task_model.dart'; // 👈 Import this to get RepeatType enum

class NotificationService {
  // 👇 create the notifications plugin instance
  static final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  // 👇 initialize notifications
  static Future init() async {
    tzdata.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('drawable/notification_icon');
    const iOSInit = DarwinInitializationSettings();
    const settings = InitializationSettings(android: androidInit, iOS: iOSInit);

    await _notifications.initialize(settings);
  }

  // 👇 schedule notification (with repeat support)
  static Future showNotification({
    required String title,
    required String body,
    required DateTime scheduledTime,
    RepeatType repeat = RepeatType.none, // ✅ supports recurring types
  }) async {
    final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);

    // 👇 choose recurrence rule
    DateTimeComponents? match;
    if (repeat == RepeatType.daily) {
      match = DateTimeComponents.time;
    } else if (repeat == RepeatType.weekly) {
      match = DateTimeComponents.dayOfWeekAndTime;
    } else if (repeat == RepeatType.monthly) {
      match = DateTimeComponents.dayOfMonthAndTime;
    }

    await _notifications.zonedSchedule(
      0,
      title,
      body,
      tzTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_channel',
          'Task Reminders',
          icon: 'drawable/notification_icon',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: match, // ✅ handles recurring reminders
    );
  }

  // 👇 optional: cancel notification
  static Future cancelAll() async {
    await _notifications.cancelAll();
  }
}
