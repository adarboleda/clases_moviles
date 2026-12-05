import '../entities/usuario.dart';

abstract class AuthRepository {
  Future<Sesion> iniciarSesion(String correo, String clave);

  //sesion guardada en el dispositivo y todavia valida, o null
  Future<Sesion?> restaurarSesion();

  //fid: dispositivo que deja de recibir notificaciones de este usuario
  Future<void> cerrarSesion({String? fid});
}
