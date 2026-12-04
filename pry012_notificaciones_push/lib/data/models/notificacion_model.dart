import 'package:firebase_messaging/firebase_messaging.dart';

import '../../domain/entities/notificacion.dart';

class NotificacionModel extends Notificacion {
  const NotificacionModel({required super.titulo, required super.cuerpo});

  /// Convierte un mensaje de FCM en entidad de dominio.
  /// Si el mensaje no trae bloque `notification`, muestra su `data`.
  factory NotificacionModel.fromRemoteMessage(RemoteMessage message) {
    final notification = message.notification;
    return NotificacionModel(
      titulo: notification?.title ?? 'Sin título',
      cuerpo: notification?.body ?? message.data.toString(),
    );
  }
}
