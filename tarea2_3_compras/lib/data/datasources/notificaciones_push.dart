import 'dart:async';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../domain/entities/notificacion.dart';
import '../../firebase_options.dart';
import '../models/notificacion_model.dart';
import 'almacen_local.dart';
import 'bandeja_local.dart';

Notificacion notificacionDesdeMensaje(RemoteMessage mensaje) =>
    NotificacionModel.desdeMensaje(
      id: mensaje.messageId,
      titulo: mensaje.notification?.title,
      cuerpo: mensaje.notification?.body,
      datos: mensaje.data,
      fecha: mensaje.sentTime,
    );

//mensajes que llegan con la app en segundo plano o cerrada.
//Android muestra la notificacion solo; aqui se guarda en la bandeja.
//Corre en otro isolate, por eso vuelve a inicializar Firebase y los plugins
@pragma('vm:entry-point')
Future<void> manejarMensajeEnSegundoPlano(RemoteMessage mensaje) async {
  DartPluginRegistrant.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await BandejaLocal(AlmacenPreferencias())
      .agregar(notificacionDesdeMensaje(mensaje));
}

//FCM solo funciona en Android e iOS
bool get pushSoportado =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

//acceso a Firebase Cloud Messaging y a las notificaciones locales
class NotificacionesPush {
  //el mismo canal que usa la API al enviar (api/src/push.js)
  static const canal = AndroidNotificationChannel(
    'pedidos',
    'Pedidos',
    description: 'Avisos sobre el estado de tus pedidos',
    importance: Importance.high,
  );

  static const _detalles = NotificationDetails(
    android: AndroidNotificationDetails(
      'pedidos',
      'Pedidos',
      channelDescription: 'Avisos sobre el estado de tus pedidos',
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_notificacion',
      color: Color(0xFFB7D433),
    ),
    iOS: DarwinNotificationDetails(),
  );

  static const _tiempoMaximoRegistro = Duration(seconds: 20);

  late final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  late final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  final _pedidosAbiertos = StreamController<int>.broadcast();
  final _suscripciones = <StreamSubscription>[];
  bool _iniciado = false;

  String get plataforma => defaultTargetPlatform.name;

  Stream<int> get pedidosAbiertos => _pedidosAbiertos.stream;

  Stream<RemoteMessage> get enPrimerPlano => FirebaseMessaging.onMessage;

  //FCM puede cambiar el FID del dispositivo
  Stream<String> get fidActualizado => _messaging.onRegistered;

  Future<void> inicializar() async {
    if (_iniciado) return;
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notificacion'),
        iOS: DarwinInitializationSettings(),
      ),
      //toque en una notificacion local (las que se muestran con la app abierta)
      onDidReceiveNotificationResponse: (respuesta) =>
          _abrirPedido(respuesta.payload),
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(canal);

    //toque en una notificacion de FCM con la app en segundo plano
    _suscripciones.add(
      FirebaseMessaging.onMessageOpenedApp.listen(
        (m) => _abrirPedido(m.data['pedidoId']?.toString()),
      ),
    );
    //la app estaba cerrada y se abrio tocando la notificacion
    final inicial = await _messaging.getInitialMessage();
    if (inicial != null) _abrirPedido(inicial.data['pedidoId']?.toString());

    _iniciado = true;
  }

  void _abrirPedido(String? pedidoId) {
    final id = int.tryParse(pedidoId ?? '');
    if (id != null) _pedidosAbiertos.add(id);
  }

  //Android 13+ e iOS piden permiso para mostrar notificaciones
  Future<bool> solicitarPermiso() async {
    final ajustes = await _messaging.requestPermission();
    return ajustes.authorizationStatus == AuthorizationStatus.authorized ||
        ajustes.authorizationStatus == AuthorizationStatus.provisional;
  }

  //registra el dispositivo en FCM y devuelve su FID.
  //Se escucha onRegistered antes de register() para no perder el evento
  Future<String> registrar() async {
    final primerFid = _messaging.onRegistered.first;
    await _messaging.register();
    return primerFid.timeout(_tiempoMaximoRegistro);
  }

  //con la app abierta Android no muestra la notificacion de FCM; se muestra aqui
  Future<void> mostrar(Notificacion notificacion) => _local.show(
    id: notificacion.id.hashCode & 0x7fffffff,
    title: notificacion.titulo,
    body: notificacion.cuerpo,
    notificationDetails: _detalles,
    payload: notificacion.pedidoId?.toString(),
  );
}
