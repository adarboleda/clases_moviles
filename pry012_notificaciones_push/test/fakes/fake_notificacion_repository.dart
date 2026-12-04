import 'dart:async';

import 'package:pry012_notificaciones_push/domain/entities/notificacion.dart';
import 'package:pry012_notificaciones_push/domain/repositories/notificacion_repository.dart';

/// Repositorio falso: el test decide cuándo y cómo termina la conexión.
class FakeNotificacionRepository implements NotificacionRepository {
  FakeNotificacionRepository({this.falloNotificacionLocal = false});

  final bool falloNotificacionLocal;

  /// Completar con un token simula éxito; con un error, el fallo.
  final Completer<String> conexion = Completer<String>();

  /// Emitir aquí simula la llegada de una notificación push.
  final StreamController<Notificacion> notificacionesPush =
      StreamController<Notificacion>();

  /// Notificaciones locales que la app pidió mostrar.
  final List<Notificacion> notificacionesLocales = [];

  @override
  Future<String> conectar() => conexion.future;

  @override
  Stream<Notificacion> escucharNotificaciones() => notificacionesPush.stream;

  @override
  Future<void> mostrarNotificacionLocal(Notificacion notificacion) async {
    if (falloNotificacionLocal) throw Exception('Sin permiso');
    notificacionesLocales.add(notificacion);
  }
}
