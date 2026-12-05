import 'dart:convert';

import '../../domain/entities/usuario.dart';
import '../models/usuario_model.dart';
import 'almacen_local.dart';

//recuerda la sesion para no pedir el login cada vez que se abre la app
class SesionLocal {
  static const _clave = 'sesion';
  final AlmacenLocal almacen;

  SesionLocal(this.almacen);

  Future<void> guardar(Sesion sesion) => almacen.escribir(
    _clave,
    jsonEncode({
      'token': sesion.token,
      'usuario': UsuarioModel.aJson(sesion.usuario),
    }),
  );

  Future<Sesion?> leer() async {
    final texto = await almacen.leer(_clave);
    if (texto == null) return null;
    try {
      final json = jsonDecode(texto) as Map<String, dynamic>;
      return Sesion(
        token: json['token'] as String,
        usuario: UsuarioModel.desdeJson(
          json['usuario'] as Map<String, dynamic>,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> borrar() => almacen.borrar(_clave);
}
