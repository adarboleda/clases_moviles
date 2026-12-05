import '../entities/usuario.dart';
import '../repositories/auth_repository.dart';

class RestaurarSesion {
  final AuthRepository repository;

  RestaurarSesion(this.repository);

  Future<Sesion?> ejecutar() => repository.restaurarSesion();
}
