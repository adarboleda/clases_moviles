//error con un mensaje que se puede mostrar al usuario
class TiendaException implements Exception {
  final String mensaje;

  const TiendaException(this.mensaje);

  @override
  String toString() => mensaje;
}

//no se cumple una regla de negocio (stock, cantidades, estados del pedido)
class ReglaNegocioException extends TiendaException {
  const ReglaNegocioException(super.mensaje);
}

//la app no pudo comunicarse con la API
class ConexionException extends TiendaException {
  const ConexionException(super.mensaje);
}

//el token ya no es valido y hay que volver a iniciar sesion
class SesionExpiradaException extends TiendaException {
  const SesionExpiradaException(super.mensaje);
}
