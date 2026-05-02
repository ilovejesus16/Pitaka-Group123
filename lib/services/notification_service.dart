import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(android: android);

    await _notifications.initialize(settings);
  }

  static Future<void> scheduleBillReminder({
    required String title,
    required DateTime dueDate,
    required int reminderDays,
  }) async {
    final reminderDate = dueDate.subtract(Duration(days: reminderDays));

    final scheduledDate = tz.TZDateTime.from(reminderDate, tz.local);

    await _notifications.zonedSchedule(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      "Upcoming Bill",
      "$title is due soon",
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'bill_channel',
          'Bills',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}