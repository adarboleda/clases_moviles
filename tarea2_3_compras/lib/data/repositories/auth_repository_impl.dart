import '../../domain/entities/usuario.dart';
import '../../domain/errores/tienda_exception.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/api_cliente.dart';
import '../datasources/sesion_local.dart';
import '../datasources/tienda_api.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApi api;
  final SesionLocal local;
  final ApiCliente cliente;

  AuthRepositoryImpl({
    required this.api,
    required this.local,
    required this.cliente,
  });

  @override
  Future<Sesion> iniciarSesion(String correo, String clave) async {
    final sesion = await api.login(correo, clave);
    cliente.token = sesion.token;
    await local.guardar(sesion);
    return sesion;
  }

  @override
  Future<Sesion?> restaurarSesion() async {
    final guardada = await local.leer();
    if (guardada == null) return null;
    cliente.token = guardada.token;
    try {
      //confirma que el token sigue siendo valido y trae los datos actuales
      final usuario = await api.yo();
      return Sesion(token: guardada.token, usuario: usuario);
    } on SesionExpiradaException {
      cliente.token = null;
      await local.borrar();
      return null;
    } on ConexionException {
      //sin conexion se entra con los datos guardados
      return guardada;
    }
  }

  @override
  Future<void> cerrarSesion({String? fid}) async {
    try {
      await api.logout(fid: fid);
    } on TiendaException {
      //aunque la API no responda, la sesion se cierra en el dispositivo
    }
    cliente.token = null;
    await local.borrar();
  }
}
