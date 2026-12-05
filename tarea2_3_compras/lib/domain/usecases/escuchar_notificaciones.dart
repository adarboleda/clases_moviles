import '../entities/notificacion.dart';
import '../repositories/push_repository.dart';

class EscucharNotificaciones {
  final PushRepository repository;

  EscucharNotificaciones(this.repository);

  //notificaciones que llegan con la app abierta
  Stream<Notificacion> get recibidas => repository.recibidas;

  //pedido de la notificacion que el usuario toco
  Stream<int> get pedidosAbiertos => repository.pedidosAbiertos;
}
