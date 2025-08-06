import 'dart:async';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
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
    // You can add navigation logic here to open specific task
  }

  @pragma('vm:entry-point')
  static void _handleBackgroundNotification(NotificationResponse response) {
    print('Background notification received: ${response.payload}');
    // Handle background notification taps
  }

  static Future<void> init() async {
    if (_initialized) return;

    try {
      // Initialize timezone data first
      tz.initializeTimeZones();

      // Set local timezone
      final String timeZoneName = await _getLocalTimeZone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));

      // Request permissions first
      await _requestPermissions();

      // Android initialization settings
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

      // iOS initialization settings
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
        defaultPresentAlert: true,
        defaultPresentSound: true,
        defaultPresentBadge: true,
      );

      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      );

      // Initialize notifications with handlers
      final initialized = await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _handleNotificationResponse,
        onDidReceiveBackgroundNotificationResponse: _handleBackgroundNotification,
      );

      if (initialized != null && !initialized) {
        print('Failed to initialize notifications');
        return;
      }

      // Platform-specific setup
      if (Platform.isAndroid) {
        await _setupAndroid();
      } else if (Platform.isIOS) {
        await _setupIOS();
      }

      _initialized = true;
      print('NotificationHelper initialized successfully');
    } catch (e) {
      print('Error initializing NotificationHelper: $e');
      rethrow;
    }
  }

  static Future<void> _requestPermissions() async {
    if (Platform.isAndroid) {
      // Request notification permission for Android 13+
      final notificationStatus = await Permission.notification.request();
      if (notificationStatus.isDenied) {
        print('Notification permission denied');
      }

      // Request exact alarm permission for precise scheduling
      if (await Permission.scheduleExactAlarm.isDenied) {
        final alarmStatus = await Permission.scheduleExactAlarm.request();
        if (alarmStatus.isDenied) {
          print('Exact alarm permission denied - notifications may not be precise');
        }
      }
    }
  }

  static Future<void> _setupAndroid() async {
    final androidPlugin =
        _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      // Create notification channel
      const androidChannel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDesc,
        importance: Importance.high,
        enableLights: true,
        enableVibration: true,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('notification'),
      );

      await androidPlugin.createNotificationChannel(androidChannel);
      print('Android notification channel created');
    }
  }

  static Future<void> _setupIOS() async {
    final iosPlugin = _notifications.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

    if (iosPlugin != null) {
      await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      print('iOS permissions requested');
    }
  }

  static Future<String> _getLocalTimeZone() async {
    try {
      // Try to get system timezone
      final now = DateTime.now();
      final offset = now.timeZoneOffset;

      // Default fallback timezones based on offset
      final offsetHours = offset.inHours;
      if (offsetHours >= -12 && offsetHours <= 14) {
        // Common timezone mappings - you might want to expand this
        switch (offsetHours) {
          case -8:
            return 'America/Los_Angeles';
          case -5:
            return 'America/New_York';
          case 0:
            return 'Europe/London';
          case 1:
            return 'Europe/Paris';
          case 5:
            return 'Asia/Karachi';
          case 5.5:
            return 'Asia/Kolkata'; // India
          case 8:
            return 'Asia/Shanghai';
          case 9:
            return 'Asia/Tokyo';
          default:
            return 'UTC';
        }
      }
      return 'UTC';
    } catch (e) {
      print('Error getting timezone: $e');
      return 'UTC';
    }
  }

  static Future<void> scheduleTaskReminder(Task task) async {
    if (!_initialized) {
      print('NotificationHelper not initialized - initializing now');
      await init();
    }

    if (!task.hasReminder) {
      print('Task ${task.title} does not have reminder enabled');
      return;
    }

    try {
      // Calculate task datetime
      final taskDateTime = DateTime(
        task.date.year,
        task.date.month,
        task.date.day,
        task.time.hour,
        task.time.minute,
      );

      // Calculate reminder time (15 minutes before task time)
      final reminderTime = taskDateTime.subtract(Duration(minutes: _reminderMinutes));

      // Don't schedule if the reminder time has already passed
      final now = DateTime.now();
      if (reminderTime.isBefore(now)) {
        print('Skipping reminder for past task: ${task.title} (reminder time: $reminderTime, now: $now)');
        return;
      }

      // Generate notification ID
      final notificationId = _generateNotificationId(task);

      // Cancel any existing notification with the same ID
      await _notifications.cancel(notificationId);

      // Prepare notification content
      final String priorityStr = task.priority.toString().split('.').last.toUpperCase();

      final String title = 'Upcoming Task Reminder';
      final String body = '${task.title} starts in $_reminderMinutes minutes';
      final String bigText = 'Your task "${task.title}" is scheduled\n\n'
          'Priority: $priorityStr\n'
          'Description: ${task.description.isNotEmpty ? task.description : 'No description'}';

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
          bigText,
          htmlFormatBigText: false,
          contentTitle: title,
          htmlFormatContentTitle: false,
        ),
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
        autoCancel: true,
        fullScreenIntent: false,
        ongoing: false,
        onlyAlertOnce: false,
        showWhen: true,
        when: reminderTime.millisecondsSinceEpoch,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
        badgeNumber: 1,
        subtitle: 'Task Reminder',
        threadIdentifier: 'task-reminders',
      );

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      // Convert to TZDateTime for scheduling
      final scheduledDate = tz.TZDateTime.from(reminderTime, tz.local);

      // Ensure the scheduled date is in the future
      if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
        print('Scheduled date is in the past, skipping notification for ${task.title}');
        return;
      }

      // Schedule the notification
      await _notifications.zonedSchedule(
        notificationId,
        title,
        body,
        scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
        // uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'task_${task.createdAt.millisecondsSinceEpoch}',
      );

      print('✅ Notification scheduled for "${task.title}"');
      print('   Scheduled time: $scheduledDate');
      print('   Notification ID: $notificationId');
      print('   Task time: $taskDateTime');
    } catch (e) {
      print('❌ Error scheduling notification for task ${task.title}: $e');
      print('Stack trace: ${StackTrace.current}');
    }
  }

  static Future<void> cancelTaskReminder(Task task) async {
    if (!_initialized) return;

    try {
      final notificationId = _generateNotificationId(task);
      await _notifications.cancel(notificationId);
      print('✅ Cancelled notification for task: ${task.title} (ID: $notificationId)');
    } catch (e) {
      print('❌ Error cancelling notification for task ${task.title}: $e');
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
        print('✅ Updated notification for task: ${task.title}');
      } else {
        print('ℹ️ Reminder disabled for task: ${task.title}');
      }
    } catch (e) {
      print('❌ Error updating notification for task ${task.title}: $e');
    }
  }

  static Future<void> showImmediateNotification(String title, String body, {String? payload}) async {
    if (!_initialized) {
      await init();
    }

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
        autoCancel: true,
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

      final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      await _notifications.show(
        notificationId,
        title,
        body,
        notificationDetails,
        payload: payload,
      );

      print('✅ Immediate notification shown: $title');
    } catch (e) {
      print('❌ Error showing immediate notification: $e');
    }
  }

  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (!_initialized) return [];

    try {
      final pending = await _notifications.pendingNotificationRequests();
      print('📋 Pending notifications: ${pending.length}');
      for (var notification in pending) {
        print('   - ${notification.title} (ID: ${notification.id})');
      }
      return pending;
    } catch (e) {
      print('❌ Error getting pending notifications: $e');
      return [];
    }
  }

  static Future<void> cancelAllNotifications() async {
    if (!_initialized) return;

    try {
      await _notifications.cancelAll();
      print('✅ All notifications cancelled');
    } catch (e) {
      print('❌ Error cancelling all notifications: $e');
    }
  }

  // Generate a consistent notification ID for a task
  static int _generateNotificationId(Task task) {
    // Use a combination of created timestamp and hash of title for uniqueness
    final baseId = task.createdAt.millisecondsSinceEpoch ~/ 1000;
    final titleHash = task.title.hashCode.abs();
    final combined = (baseId + titleHash) % 2147483647; // Keep within int32 range
    return combined;
  }

  static Future<bool> checkPermissions() async {
    if (!_initialized) {
      await init();
    }

    try {
      if (Platform.isAndroid) {
        final androidPlugin =
            _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

        if (androidPlugin != null) {
          final hasPermission = await androidPlugin.areNotificationsEnabled();
          final hasExactAlarm = await Permission.scheduleExactAlarm.isGranted;

          print('📱 Notification permission: ${hasPermission ?? false}');
          print('⏰ Exact alarm permission: $hasExactAlarm');

          return (hasPermission ?? false) && hasExactAlarm;
        }
      } else if (Platform.isIOS) {
        // For iOS, assume granted if initialization was successful
        return true;
      }

      return false;
    } catch (e) {
      print('❌ Error checking permissions: $e');
      return false;
    }
  }

  static Future<void> openNotificationSettings() async {
    try {
      if (Platform.isAndroid) {
        final androidPlugin =
            _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        if (androidPlugin != null) {
          await androidPlugin.requestNotificationsPermission();
        }
      }
      await openAppSettings();
    } catch (e) {
      print('❌ Error opening notification settings: $e');
    }
  }

  // Test function to verify notifications work
  static Future<void> testNotification() async {
    try {
      await showImmediateNotification(
        'Test Notification',
        'If you see this, notifications are working!',
        payload: 'test',
      );

      // Schedule a test notification for 1 minute from now
      final testTime = tz.TZDateTime.now(tz.local).add(Duration(minutes: 1));

      await _notifications.zonedSchedule(
        999999, // Test ID
        'Test Scheduled Notification',
        'This is a test scheduled notification',
        testTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
        // uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );

      print('✅ Test notifications scheduled');
    } catch (e) {
      print('❌ Error in test notification: $e');
    }
  }
}
