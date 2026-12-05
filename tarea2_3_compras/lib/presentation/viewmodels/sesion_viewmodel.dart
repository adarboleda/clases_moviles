import 'package:flutter/material.dart';

import '../../domain/entities/usuario.dart';
import '../../domain/errores/tienda_exception.dart';
import '../../domain/usecases/cerrar_sesion.dart';
import '../../domain/usecases/iniciar_sesion.dart';
import '../../domain/usecases/restaurar_sesion.dart';

enum EstadoSesion { comprobando, sinSesion, activa }

class SesionViewModel extends ChangeNotifier {
  final IniciarSesion iniciar;
  final RestaurarSesion restaurar;
  final CerrarSesion cerrar;

  SesionViewModel(this.iniciar, this.restaurar, this.cerrar);

  EstadoSesion estado = EstadoSesion.comprobando;
  Usuario? usuario;
  bool enviando = false;
  String error = '';

  //al abrir la app: entra directo si hay una sesion guardada
  Future<void> comprobar() async {
    try {
      final sesion = await restaurar.ejecutar();
      usuario = sesion?.usuario;
    } catch (_) {
      usuario = null;
    }
    estado = usuario == null ? EstadoSesion.sinSesion : EstadoSesion.activa;
    notifyListeners();
  }

  Future<bool> iniciarSesion(String correo, String clave) async {
    enviando = true;
    error = '';
    notifyListeners();

    try {
      final sesion = await iniciar.ejecutar(correo, clave);
      usuario = sesion.usuario;
      estado = EstadoSesion.activa;
    } on TiendaException catch (e) {
      error = e.mensaje;
    } catch (_) {
      error = 'No se pudo iniciar sesión';
    }

    enviando = false;
    notifyListeners();
    return estado == EstadoSesion.activa;
  }

  void limpiarError() {
    if (error.isEmpty) return;
    error = '';
    notifyListeners();
  }

  //fid: dispositivo que deja de recibir las notificaciones de este usuario
  Future<void> cerrarSesion({String? fid}) async {
    await cerrar.ejecutar(fid: fid);
    usuario = null;
    estado = EstadoSesion.sinSesion;
    notifyListeners();
  }
}
