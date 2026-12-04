import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/datasources/firebase_messaging_datasource.dart';
import 'data/datasources/notificacion_local_datasource.dart';
import 'data/repositories/notificacion_repository_impl.dart';
import 'domain/usecases/conectar_firebase.dart';
import 'domain/usecases/escuchar_notificaciones.dart';
import 'domain/usecases/mostrar_notificacion_local.dart';
import 'presentation/viewmodels/notificacion_viewmodel.dart';
import 'presentation/views/inicio_view.dart';

void main() {
  // Necesario para usar plugins nativos (Firebase) desde main().
  WidgetsFlutterBinding.ensureInitialized();

  // Se registra lo antes posible para atender mensajes con la app cerrada.
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Inyección de dependencias manual: datasource -> repository -> usecase -> viewmodel
  final notificacionRepo = NotificacionRepositoryImpl(
    FirebaseMessagingDatasource(),
    NotificacionLocalDatasource(),
  );

  runApp(
    ChangeNotifierProvider(
      // La conexión arranca después de runApp: la pantalla muestra
      // "Conectando..." y, si falla, el error (en vez de cerrarse la app).
      create: (_) => NotificacionViewModel(
        ConectarFirebase(notificacionRepo),
        EscucharNotificaciones(notificacionRepo),
        MostrarNotificacionLocal(notificacionRepo),
      )..iniciar(),
      child: const NotificacionesApp(),
    ),
  );
}

class NotificacionesApp extends StatelessWidget {
  const NotificacionesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notificaciones Push',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const InicioView(),
    );
  }
}
