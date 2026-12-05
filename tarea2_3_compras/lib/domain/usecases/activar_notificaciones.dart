import '../repositories/push_repository.dart';

class ActivarNotificaciones {
  final PushRepository repository;

  ActivarNotificaciones(this.repository);

  //registra el dispositivo para que la API le envie las notificaciones
  Future<RegistroPush> ejecutar() => repository.activar();
}
