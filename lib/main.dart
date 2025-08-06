import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_with_calendar/screens/home_screen.dart';

import 'utils/notification_helper.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

// This function will be called when a notification is received while the app is in background
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse notificationResponse) {
  print('Background notification tapped: ${notificationResponse.payload}');

  // Extract task information from payload if needed
  final payload = notificationResponse.payload;
  if (payload != null && payload.startsWith('task_')) {
    final taskId = payload.replaceFirst('task_', '');
    print('Task notification tapped: $taskId');
  }
}

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    print('🚀 Starting app initialization...');

    // Initialize notifications with background handler
    await NotificationHelper.init();
    print('✅ Notifications initialized');

    // Check notification permissions on startup
    final hasPermission = await NotificationHelper.checkPermissions();
    if (hasPermission) {
      print('✅ Notification permissions granted');
    } else {
      print('⚠️ Notification permissions not granted');
    }

    print('🎯 Launching app...');
    runApp(ProviderScope(child: MyApp()));
  } catch (e) {
    print('❌ Error during app initialization: $e');
    print('Stack trace: $StackTrace');
    print(e.toString());
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskNest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: HomeScreen(),
    );
  }
}
