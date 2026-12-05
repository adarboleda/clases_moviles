import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/entities/notificacion.dart';
import '../../domain/errores/tienda_exception.dart';
import '../../domain/usecases/activar_notificaciones.dart';
import '../../domain/usecases/escuchar_notificaciones.dart';
import '../../domain/usecases/gestionar_bandeja.dart';

enum EstadoPush { inactivo, activando, activo, sinPermiso, error }

class NotificacionViewModel extends ChangeNotifier {
  final GestionarBandeja bandeja;
  final ActivarNotificaciones activarUc;
  final EscucharNotificaciones escuchar;

  final _nuevas = StreamController<Notificacion>.broadcast();
  final _aperturas = StreamController<int>.broadcast();
  late final List<StreamSubscription> _suscripciones;

  NotificacionViewModel(this.bandeja, this.activarUc, this.escuchar) {
    _suscripciones = [
      escuchar.recibidas.listen(_alRecibir),
      escuchar.pedidosAbiertos.listen(_alAbrir),
    ];
  }

  List<Notificacion> lista = [];
  EstadoPush estadoPush = EstadoPush.inactivo;
  String? fid;
  String mensajePush = '';
  //pedido de una notificacion tocada antes de que exista la pantalla principal
  int? _pedidoPendiente;

  int get noLeidas => lista.where((n) => !n.leida).length;

  //las vistas escuchan estos streams para refrescar pedidos o abrir uno
  Stream<Notificacion> get nuevas => _nuevas.stream;
  Stream<int> get aperturas => _aperturas.stream;

  int? tomarPedidoPendiente() {
    final id = _pedidoPendiente;
    _pedidoPendiente = null;
    return id;
  }

  Future<void> cargar() async {
    lista = await bandeja.obtener();
    notifyListeners();
  }

  //registra el dispositivo en Firebase y en la API
  Future<void> activar() async {
    if (estadoPush == EstadoPush.activando) return;
    estadoPush = EstadoPush.activando;
    mensajePush = '';
    notifyListeners();

    try {
      final registro = await activarUc.ejecutar();
      fid = registro.fid;
      estadoPush = registro.permitido
          ? EstadoPush.activo
          : EstadoPush.sinPermiso;
      if (!registro.permitido) {
        mensajePush =
            'Permite las notificaciones de Voltio en los ajustes del teléfono';
      }
    } on TiendaException catch (e) {
      estadoPush = EstadoPush.error;
      mensajePush = e.mensaje;
    } catch (e) {
      estadoPush = EstadoPush.error;
      mensajePush = 'No se pudo conectar con Firebase';
    }
    await cargar();
  }

  void _alRecibir(Notificacion notificacion) {
    if (!lista.any((n) => n.id == notificacion.id)) {
      lista = [notificacion, ...lista];
      notifyListeners();
    }
    _nuevas.add(notificacion);
  }

  void _alAbrir(int pedidoId) {
    _pedidoPendiente = pedidoId;
    _aperturas.add(pedidoId);
    //la notificacion tocada se guardo en segundo plano; se recarga la bandeja
    cargar();
  }

  Future<void> marcarLeida(Notificacion n, {bool leida = true}) async {
    await bandeja.marcarLeida(n.id, leida: leida);
    lista = [
      for (final x in lista) x.id == n.id ? x.copiarCon(leida: leida) : x,
    ];
    notifyListeners();
  }

  Future<void> marcarTodasLeidas() async {
    await bandeja.marcarTodasLeidas();
    lista = [for (final x in lista) x.copiarCon(leida: true)];
    notifyListeners();
  }

  Future<void> eliminar(Notificacion n) async {
    await bandeja.eliminar(n.id);
    lista = lista.where((x) => x.id != n.id).toList();
    notifyListeners();
  }

  //deshace la eliminacion
  Future<void> restaurar(Notificacion n) async {
    await bandeja.guardar(n);
    await cargar();
  }

  Future<void> eliminarTodas() async {
    await bandeja.eliminarTodas();
    lista = [];
    notifyListeners();
  }

  //al cerrar sesion
  void limpiar() {
    lista = [];
    fid = null;
    estadoPush = EstadoPush.inactivo;
    mensajePush = '';
    notifyListeners();
  }

  @override
  void dispose() {
    for (final s in _suscripciones) {
      s.cancel();
    }
    _nuevas.close();
    _aperturas.close();
    super.dispose();
  }
}
