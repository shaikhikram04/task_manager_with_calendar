import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/task_model.dart';

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  static const _reminderMinutes = 15; // Reminder time before task
  static bool _initialized = false;
  static const _channelId = 'task_reminders';
  static const _channelName = 'Task Reminders';
  static const _channelDesc = 'Notifications for upcoming tasks';

  static void _handleNotificationResponse(NotificationResponse response) {
    print('Notification response received: ${response.payload}');
  }

  static void _handleBackgroundNotification(NotificationResponse response) {
    print('Background notification received: ${response.payload}');
  }

  static Future<void> init() async {
    if (_initialized) return;

    try {
      // Initialize timezone data first
      tz.initializeTimeZones();

      // Android initialization settings
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

      // iOS initialization settings (if you plan to support iOS)
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      );

      // Initialize notifications with handlers
      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _handleNotificationResponse,
        onDidReceiveBackgroundNotificationResponse: _handleBackgroundNotification,
      );

      // Android-specific setup
      final androidPlugin =
          _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

      if (androidPlugin != null) {
        // Request permissions first
        final permissionGranted = await androidPlugin.requestNotificationsPermission();
        if (permissionGranted != null && !permissionGranted) {
          print('Notification permission denied');
          return;
        }

        // Request exact alarm permission (required for precise scheduling)
        final exactAlarmPermission = await androidPlugin.requestExactAlarmsPermission();
        if (exactAlarmPermission != null && !exactAlarmPermission) {
          print('Exact alarm permission denied - notifications may not be precise');
        }

        // Create notification channel
        const androidChannel = AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDesc,
          importance: Importance.high,
          enableLights: true,
          enableVibration: true,
          playSound: true,
        );

        await androidPlugin.createNotificationChannel(androidChannel);
      }

      _initialized = true;
      print('NotificationHelper initialized successfully');
    } catch (e) {
      print('Error initializing NotificationHelper: $e');
    }
  }

  static Future<void> scheduleTaskReminder(Task task) async {
    if (!_initialized) {
      print('NotificationHelper not initialized');
      return;
    }

    if (!task.hasReminder) {
      print('Task does not have reminder enabled');
      return;
    }

    try {
      // Calculate reminder time (15 minutes before task time)
      final taskDateTime = DateTime(
        task.date.year,
        task.date.month,
        task.date.day,
        task.time.hour,
        task.time.minute,
      );

      final reminderTime = taskDateTime.subtract(Duration(minutes: _reminderMinutes));

      // Don't schedule if the reminder time has already passed
      if (reminderTime.isBefore(DateTime.now())) {
        print('Skipping reminder for past task: ${task.title}');
        return;
      }

      // Use a consistent ID generation method
      final notificationId = _generateNotificationId(task);

      // Cancel any existing notification with the same ID
      await _notifications.cancel(notificationId);

      // Prepare notification details
      final androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
        enableLights: true,
        enableVibration: true,
        playSound: true,
        icon: '@mipmap/ic_launcher',
        largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        styleInformation: BigTextStyleInformation(
          'Your task "${task.title}" starts in $_reminderMinutes minutes\n\nPriority: ${task.priority.toString().split('.').last}\nDescription: ${task.description}',
          htmlFormatBigText: false,
          contentTitle: 'Upcoming Task: ${task.title}',
          htmlFormatContentTitle: false,
        ),
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
        autoCancel: true,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
      );

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      // Convert to TZDateTime
      final scheduledDate = tz.TZDateTime.from(reminderTime, tz.local);

      await _notifications.zonedSchedule(
        notificationId,
        'Upcoming Task: ${task.title}',
        'Your task "${task.title}" starts in $_reminderMinutes minutes',
        scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'task_${task.createdAt.millisecondsSinceEpoch}',
      );

      print('Notification scheduled for ${task.title} at $scheduledDate (ID: $notificationId)');
    } catch (e) {
      print('Error scheduling notification for task ${task.title}: $e');
    }
  }

  static Future<void> cancelTaskReminder(Task task) async {
    if (!_initialized) return;

    try {
      final notificationId = _generateNotificationId(task);
      await _notifications.cancel(notificationId);
      print('Cancelled notification for task: ${task.title} (ID: $notificationId)');
    } catch (e) {
      print('Error cancelling notification for task ${task.title}: $e');
    }
  }

  static Future<void> updateTaskReminder(Task task) async {
    if (!_initialized) return;

    try {
      // Cancel existing notification
      await cancelTaskReminder(task);

      // Schedule new notification if reminder is enabled
      if (task.hasReminder) {
        await scheduleTaskReminder(task);
      }
    } catch (e) {
      print('Error updating notification for task ${task.title}: $e');
    }
  }

  static Future<void> showImmediateNotification(String title, String body) async {
    if (!_initialized) return;

    try {
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
        enableLights: true,
        enableVibration: true,
        playSound: true,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        notificationDetails,
      );
    } catch (e) {
      print('Error showing immediate notification: $e');
    }
  }

  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (!_initialized) return [];

    try {
      final pending = await _notifications.pendingNotificationRequests();
      print('Pending notifications: ${pending.length}');
      for (var notification in pending) {
        print('- ${notification.title} (ID: ${notification.id})');
      }
      return pending;
    } catch (e) {
      print('Error getting pending notifications: $e');
      return [];
    }
  }

  static Future<void> cancelAllNotifications() async {
    if (!_initialized) return;

    try {
      await _notifications.cancelAll();
      print('All notifications cancelled');
    } catch (e) {
      print('Error cancelling all notifications: $e');
    }
  }

  // Generate a consistent notification ID for a task
  static int _generateNotificationId(Task task) {
    // Use a combination of created timestamp and hash of title for uniqueness
    final baseId = task.createdAt.millisecondsSinceEpoch ~/ 1000;
    final titleHash = task.title.hashCode.abs();
    return (baseId + titleHash) % 2147483647; // Keep within int32 range
  }

  static Future<bool> checkPermissions() async {
    if (!_initialized) return false;

    final androidPlugin =
        _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      final hasPermission = await androidPlugin.areNotificationsEnabled();
      print('Notification permission status: $hasPermission');
      return hasPermission ?? false;
    }

    return true; // Assume granted for other platforms
  }

  static Future<void> openNotificationSettings() async {
    final androidPlugin =
        _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }
  }
}
