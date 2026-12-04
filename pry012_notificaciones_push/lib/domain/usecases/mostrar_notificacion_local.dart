import '../entities/notificacion.dart';
import '../repositories/notificacion_repository.dart';

class MostrarNotificacionLocal {
  final NotificacionRepository repository;

  MostrarNotificacionLocal(this.repository);

  Future<void> call(Notificacion notificacion) =>
      repository.mostrarNotificacionLocal(notificacion);
}
