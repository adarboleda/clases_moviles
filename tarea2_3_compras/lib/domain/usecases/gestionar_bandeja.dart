import '../entities/notificacion.dart';
import '../repositories/notificacion_repository.dart';

//operaciones sobre las notificaciones recibidas en el dispositivo
class GestionarBandeja {
  final NotificacionRepository repository;

  GestionarBandeja(this.repository);

  Future<List<Notificacion>> obtener() => repository.obtener();

  Future<void> guardar(Notificacion notificacion) =>
      repository.guardar(notificacion);

  Future<void> marcarLeida(String id, {bool leida = true}) =>
      repository.marcarLeida(id, leida: leida);

  Future<void> marcarTodasLeidas() => repository.marcarTodasLeidas();

  Future<void> eliminar(String id) => repository.eliminar(id);

  Future<void> eliminarTodas() => repository.eliminarTodas();
}
