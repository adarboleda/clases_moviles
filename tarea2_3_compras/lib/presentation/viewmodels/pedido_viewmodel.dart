import 'package:flutter/material.dart';

import '../../domain/entities/pedido.dart';
import '../../domain/errores/tienda_exception.dart';
import '../../domain/usecases/obtener_pedidos.dart';

class PedidoViewModel extends ChangeNotifier {
  final ObtenerPedidos obtener;

  PedidoViewModel(this.obtener);

  List<Pedido> pedidos = [];
  bool cargando = false;
  String error = '';

  List<Pedido> get enCurso => pedidos.where((p) => p.enCurso).toList();

  List<Pedido> get entregados => pedidos.where((p) => !p.enCurso).toList();

  Future<void> cargar() async {
    cargando = true;
    notifyListeners();
    try {
      final nuevos = await obtener.ejecutar();
      pedidos = nuevos.map(_conservarEnvio).toList()
        ..sort((a, b) => b.fecha.compareTo(a.fecha));
      error = '';
    } on TiendaException catch (e) {
      error = e.mensaje;
    } catch (_) {
      error = 'No se pudieron cargar tus pedidos';
    }
    cargando = false;
    notifyListeners();
  }

  Pedido? porId(int id) {
    for (final p in pedidos) {
      if (p.id == id) return p;
    }
    return null;
  }

  //vuelve a pedir un solo pedido, por ejemplo al llegar una notificacion
  Future<void> actualizar(int id) async {
    try {
      final pedido = await obtener.porId(id);
      _reemplazar(pedido);
    } catch (_) {
      //se mantiene la version anterior
    }
  }

  //agrega el pedido recien confirmado sin esperar a recargar la lista
  void agregar(Pedido pedido) => _reemplazar(pedido);

  //GET /pedidos no trae el resultado del envio push de la compra:
  //se conserva el que llego al confirmarla
  Pedido _conservarEnvio(Pedido nuevo) {
    if (nuevo.envio != null) return nuevo;
    final anterior = porId(nuevo.id);
    return anterior?.envio == null ? nuevo : nuevo.conEnvio(anterior!.envio);
  }

  void _reemplazar(Pedido pedido) {
    pedido = _conservarEnvio(pedido);
    final i = pedidos.indexWhere((p) => p.id == pedido.id);
    pedidos = i == -1 ? [pedido, ...pedidos] : ([...pedidos]..[i] = pedido);
    notifyListeners();
  }

  void limpiar() {
    pedidos = [];
    error = '';
    notifyListeners();
  }
}
