import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificacionService {
  static final plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await plugin.initialize(settings: settings);

    await plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  //visulaizar notificacion
  static Future<void> showNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'login_channel',
      'Inicio de sesión',
      importance: Importance.max,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await plugin.show(
      id: 1,
      title: 'Inicio de sesión exitoso',
      body: 'Usted ha iniciado sesión correctamente a su cuenta',
      notificationDetails: details,
    );
  }
}
