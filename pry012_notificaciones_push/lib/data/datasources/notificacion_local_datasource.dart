import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Muestra notificaciones del sistema generadas por la propia app
/// (sin pasar por los servidores de Firebase).
class NotificacionLocalDatasource {
  static const _canalId = 'estado_firebase';
  static const _canalNombre = 'Estado de Firebase';
  static const _iconoAndroid = '@mipmap/ic_launcher';

  static const _detalles = NotificationDetails(
    android: AndroidNotificationDetails(
      _canalId,
      _canalNombre,
      channelDescription: 'Avisos sobre la conexión con Firebase',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
  );

  // `late`: el plugin solo se crea al usarlo.
  late final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _inicializado = false;
  int _siguienteId = 0;

  Future<void> mostrar({required String titulo, required String cuerpo}) async {
    await _inicializar();
    await _plugin.show(
      id: _siguienteId++,
      title: titulo,
      body: cuerpo,
      notificationDetails: _detalles,
    );
  }

  Future<void> _inicializar() async {
    if (_inicializado) return;
    const settings = InitializationSettings(
      android: AndroidInitializationSettings(_iconoAndroid),
      iOS: DarwinInitializationSettings(),
      macOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings: settings);
    _inicializado = true;
  }
}
