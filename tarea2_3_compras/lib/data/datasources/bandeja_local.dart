import 'dart:convert';

import '../../domain/entities/notificacion.dart';
import '../models/notificacion_model.dart';
import 'almacen_local.dart';

//notificaciones recibidas, guardadas como una lista JSON en el dispositivo
class BandejaLocal {
  static const _clave = 'bandeja_notificaciones';
  static const _maximo = 100;
  final AlmacenLocal almacen;

  BandejaLocal(this.almacen);

  Future<List<Notificacion>> leer() async {
    final texto = await almacen.leer(_clave);
    if (texto == null) return [];
    try {
      final lista = jsonDecode(texto) as List;
      final notificaciones = [
        for (final json in lista)
          NotificacionModel.desdeJson(json as Map<String, dynamic>),
      ];
      notificaciones.sort((a, b) => b.fecha.compareTo(a.fecha));
      return notificaciones;
    } catch (_) {
      return [];
    }
  }

  Future<void> escribir(List<Notificacion> notificaciones) => almacen.escribir(
    _clave,
    jsonEncode(
      notificaciones.take(_maximo).map(NotificacionModel.aJson).toList(),
    ),
  );

  //devuelve false si ya estaba guardada
  Future<bool> agregar(Notificacion notificacion) async {
    final lista = await leer();
    if (lista.any((n) => n.id == notificacion.id)) return false;
    await escribir([notificacion, ...lista]);
    return true;
  }
}
