class Usuario {
  final int id;
  final String nombre;
  final String correo;
  final String direccion;

  const Usuario({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.direccion,
  });

  String get primerNombre => nombre.split(' ').first;

  String get iniciales {
    final partes = nombre.trim().split(RegExp(r'\s+'));
    return partes.take(2).map((p) => p[0].toUpperCase()).join();
  }
}

//usuario autenticado y el token que se envia a la API
class Sesion {
  final String token;
  final Usuario usuario;

  const Sesion({required this.token, required this.usuario});
}
