// notifications_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:intl/intl.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  // Notification IDs pattern: 
  // - For reminder notifications: taskId.hashCode.abs()
  // - For completion notifications: -(taskId.hashCode.abs())

  // Initialize notifications
  static Future<void> initialize() async {
    // Initialize timezone database
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/app_icon_bg');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(settings);
  }

  // Request permissions (mainly for iOS)
  static Future<bool> requestPermissions() async {
    return await _notifications
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true) ??
        false;
  }

  // Create notification channel for Android 8.0+
  static Future<void> createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important task reminders.',
      importance: Importance.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('notification'),
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  // Schedule both reminder (1 hour before) and completion notifications
  static Future<void> scheduleTaskNotifications({
    required String taskId,
    required String title,
    required String time,
    required DateTime taskDate,
    required String category,
  }) async {
    try {
      // Parse the time string (e.g., "2:00pm")
      final taskDateTime = _parseTaskDateTime(taskDate, time);
      
      if (taskDateTime == null) return;

      // Schedule reminder notification (1 hour before)
      await _scheduleReminderNotification(
        taskId: taskId,
        title: title,
        taskDateTime: taskDateTime,
        timeString: time,
      );

      // Schedule completion notification (at exact time)
      await _scheduleCompletionNotification(
        taskId: taskId,
        title: title,
        taskDateTime: taskDateTime,
      );

      print(
        'Notifications scheduled for task: $title\n'
        'Reminder: ${taskDateTime.subtract(const Duration(hours: 1))}\n'
        'Completion: $taskDateTime',
      );
    } catch (e) {
      print('Error scheduling notifications: $e');
    }
  }

  // Schedule reminder notification (1 hour before)
  static Future<void> _scheduleReminderNotification({
    required String taskId,
    required String title,
    required tz.TZDateTime taskDateTime,
    required String timeString,
  }) async {
    final reminderTime = taskDateTime.subtract(const Duration(hours: 1));

    if (reminderTime.isBefore(tz.TZDateTime.now(tz.local))) {
      print('Reminder time is in the past, skipping...');
      return;
    }

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          channelDescription:
              'This channel is used for important task reminders.',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('notification'),
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      sound: 'default',
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Use positive ID for reminder notifications
    final notificationId = taskId.hashCode.abs();

    await _notifications.zonedSchedule(
      notificationId,
      'Task Reminder',
      'Your task "$title" is due in 1 hour at $timeString',
      reminderTime,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // Schedule completion notification (at exact time)
  static Future<void> _scheduleCompletionNotification({
    required String taskId,
    required String title,
    required tz.TZDateTime taskDateTime,
  }) async {
    if (taskDateTime.isBefore(tz.TZDateTime.now(tz.local))) {
      print('Completion time is in the past, skipping...');
      return;
    }

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          channelDescription:
              'This channel is used for important task reminders.',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('notification'),
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      sound: 'default',
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Use negative ID for completion notifications to differentiate from reminders
    final notificationId = -(taskId.hashCode.abs());

    await _notifications.zonedSchedule(
      notificationId,
      'Task Complete',
      'Time to complete your task: "$title"',
      taskDateTime,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // Parse task date and time
  static tz.TZDateTime? _parseTaskDateTime(
    DateTime taskDate,
    String timeString,
  ) {
    try {
      // Parse time string (e.g., "2:00pm")
      final timeFormat = DateFormat('h:mma');
      final parsedTime = timeFormat.parse(timeString.toLowerCase());

      // Combine date from taskDate with time from parsedTime
      final taskDateTime = DateTime(
        taskDate.year,
        taskDate.month,
        taskDate.day,
        parsedTime.hour,
        parsedTime.minute,
      );

      // Convert to timezone package format
      return tz.TZDateTime.from(taskDateTime, tz.local);
    } catch (e) {
      print('Error parsing time: $e');
      // Fallback: if time parsing fails, use 9 AM of the task date
      final fallbackTime = DateTime(
        taskDate.year,
        taskDate.month,
        taskDate.day,
        9, // 9 AM
      );

      return tz.TZDateTime.from(fallbackTime, tz.local);
    }
  }

  // Cancel both notifications for a specific task
  static Future<void> cancelTaskNotifications(String taskId) async {
    // Cancel reminder notification (positive ID)
    final reminderId = taskId.hashCode.abs();
    await _notifications.cancel(reminderId);

    // Cancel completion notification (negative ID)
    final completionId = -(taskId.hashCode.abs());
    await _notifications.cancel(completionId);

    print('Cancelled notifications for task: $taskId');
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Schedule notifications for a new task
  static Future<void> scheduleNotificationForNewTask({
    required String taskId,
    required String title,
    required String time,
    required DateTime date,
    required String category,
  }) async {
    await scheduleTaskNotifications(
      taskId: taskId,
      title: title,
      time: time,
      taskDate: date,
      category: category,
    );
  }

  // Cancel notification for a specific task
  static Future<void> cancelNotificationForTask(String taskId) async {
    await cancelTaskNotifications(taskId);
  }
}