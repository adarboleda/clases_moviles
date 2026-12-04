import '../entities/notificacion.dart';

abstract class NotificacionRepository {
  /// Conecta con Firebase y devuelve el token del dispositivo.
  /// Lanza una excepción si no se puede conectar.
  Future<String> conectar();

  /// Notificaciones push recibidas: la que abrió la app (si estaba cerrada)
  /// y las que llegan después.
  Stream<Notificacion> escucharNotificaciones();

  /// Muestra una notificación del sistema generada por la propia app.
  Future<void> mostrarNotificacionLocal(Notificacion notificacion);
}
