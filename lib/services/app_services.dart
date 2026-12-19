import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:home_widget/home_widget.dart';

class AppServices {
  static final FlutterLocalNotificationsPlugin notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await notifications.initialize(settings: settings);

    await notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    if (!kIsWeb) {
      await HomeWidget.setAppGroupId('systemleveler');
    }
  }

  static Future<void> showLevelUp({required int level}) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'system_level_up',
        'System level ups',
        channelDescription: 'Notifications when a daily quest raises your level',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await notifications.show(
      id: 1,
      title: 'SYSTEM LEVEL-UP',
      body: 'You reached Level $level.',
      notificationDetails: details,
    );
  }

  static Future<void> updateHomeWidget({
    required int level,
    required int completedToday,
  }) async {
    await HomeWidget.saveWidgetData<int>('level', level);
    await HomeWidget.saveWidgetData<int>('completed_today', completedToday);
    await HomeWidget.updateWidget(
      name: 'SystemLevelerWidget',
      androidName: 'SystemLevelerWidget',
    );
  }
}
