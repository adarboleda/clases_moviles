import '../../domain/entities/usuario.dart';

class UsuarioModel {
  static Usuario desdeJson(Map<String, dynamic> json) => Usuario(
    id: (json['id'] as num).toInt(),
    nombre: json['nombre'] as String,
    correo: json['correo'] as String,
    direccion: json['direccion'] as String? ?? '',
  );

  static Map<String, dynamic> aJson(Usuario usuario) => {
    'id': usuario.id,
    'nombre': usuario.nombre,
    'correo': usuario.correo,
    'direccion': usuario.direccion,
  };
}
