import '../entities/notificacion.dart';
import '../repositories/notificacion_repository.dart';

class EscucharNotificaciones {
  final NotificacionRepository repository;

  EscucharNotificaciones(this.repository);

  Stream<Notificacion> call() => repository.escucharNotificaciones();
}
