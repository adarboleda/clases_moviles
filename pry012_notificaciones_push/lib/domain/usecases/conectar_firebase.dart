import '../repositories/notificacion_repository.dart';

class ConectarFirebase {
  final NotificacionRepository repository;

  ConectarFirebase(this.repository);

  /// Devuelve el token del dispositivo si la conexión fue exitosa.
  Future<String> call() => repository.conectar();
}
