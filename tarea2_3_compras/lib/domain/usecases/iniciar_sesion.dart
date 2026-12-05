import '../entities/usuario.dart';
import '../errores/tienda_exception.dart';
import '../reglas/reglas_compra.dart';
import '../repositories/auth_repository.dart';

class IniciarSesion {
  final AuthRepository repository;

  IniciarSesion(this.repository);

  //valida los campos antes de llamar a la API
  Future<Sesion> ejecutar(String correo, String clave) async {
    final motivo =
        ReglasCompra.validarCorreo(correo) ?? ReglasCompra.validarClave(clave);
    if (motivo != null) throw ReglaNegocioException(motivo);
    return repository.iniciarSesion(correo.trim().toLowerCase(), clave);
  }
}
