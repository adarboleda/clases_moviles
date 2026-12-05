import '../repositories/auth_repository.dart';
import '../repositories/notificacion_repository.dart';

class CerrarSesion {
  final AuthRepository auth;
  final NotificacionRepository bandeja;

  CerrarSesion(this.auth, this.bandeja);

  //el dispositivo deja de recibir notificaciones y se borra la bandeja
  Future<void> ejecutar({String? fid}) async {
    await auth.cerrarSesion(fid: fid);
    await bandeja.eliminarTodas();
  }
}
