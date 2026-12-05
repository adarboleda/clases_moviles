import '../entities/notificacion.dart';

//bandeja de notificaciones guardada en el dispositivo
abstract class NotificacionRepository {
  //de la mas reciente a la mas antigua
  Future<List<Notificacion>> obtener();

  //no agrega dos veces la misma notificacion (mismo id)
  Future<void> guardar(Notificacion notificacion);

  Future<void> marcarLeida(String id, {bool leida = true});

  Future<void> marcarTodasLeidas();

  Future<void> eliminar(String id);

  Future<void> eliminarTodas();
}
