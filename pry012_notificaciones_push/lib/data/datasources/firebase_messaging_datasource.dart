import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

/// Handler para mensajes que llegan con la app en segundo plano o cerrada.
/// Debe ser una función de nivel superior (fuera de cualquier clase) y
/// llevar la anotación para que no se elimine al compilar en release.
/// Se ejecuta en un isolate aparte, por eso vuelve a inicializar Firebase.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugPrint('Mensaje en segundo plano: ${message.messageId}');
}

/// Acceso a Firebase y Firebase Cloud Messaging (FCM).
class FirebaseMessagingDatasource {
  /// Tiempo máximo esperando a que FCM registre el dispositivo.
  static const _tiempoMaximoRegistro = Duration(seconds: 20);

  // `late`: solo se obtiene al usarlo, después de inicializar Firebase.
  late final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  /// Carga la configuración generada por `flutterfire configure`.
  /// No contacta con el servidor: solo prepara el SDK.
  Future<void> inicializar() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  /// Android 13+ e iOS piden permiso explícito para mostrar notificaciones.
  Future<void> solicitarPermiso() async {
    final settings = await _messaging.requestPermission();
    debugPrint('Permiso de notificaciones: ${settings.authorizationStatus}');
  }

  /// Registra el dispositivo en los servidores de FCM y devuelve su token.
  /// Nos suscribimos a [FirebaseMessaging.onRegistered] antes de llamar a
  /// register() para no perder el evento.
  Future<String> registrarDispositivo() async {
    final primerToken = _messaging.onRegistered.first;
    await _messaging.register();
    final token = await primerToken.timeout(_tiempoMaximoRegistro);
    debugPrint('Token FCM: $token');
    return token;
  }

  /// Une en un solo stream los tres casos en que llega un mensaje push:
  /// - la app estaba cerrada y se abrió tocando la notificación,
  /// - la app está abierta (Android no muestra la notificación sola),
  /// - la app estaba en segundo plano y el usuario tocó la notificación.
  Stream<RemoteMessage> escucharMensajes() {
    final controller = StreamController<RemoteMessage>();
    final suscripciones = [
      FirebaseMessaging.onMessage.listen(controller.add),
      FirebaseMessaging.onMessageOpenedApp.listen(controller.add),
    ];
    _messaging.getInitialMessage().then((mensaje) {
      if (mensaje != null) controller.add(mensaje);
    });
    controller.onCancel = () async {
      for (final suscripcion in suscripciones) {
        await suscripcion.cancel();
      }
    };
    return controller.stream;
  }
}
