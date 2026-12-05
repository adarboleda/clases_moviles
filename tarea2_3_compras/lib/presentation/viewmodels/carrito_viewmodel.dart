import 'package:flutter/material.dart';

import '../../domain/entities/item_carrito.dart';
import '../../domain/entities/pedido.dart';
import '../../domain/entities/producto.dart';
import '../../domain/reglas/reglas_compra.dart';
import '../../domain/usecases/confirmar_compra.dart';

class CarritoViewModel extends ChangeNotifier {
  final ConfirmarCompra confirmar;

  CarritoViewModel(this.confirmar);

  List<ItemCarrito> items = [];
  bool confirmando = false;
  //direccion de entrega; empieza con la del usuario
  String direccion = '';

  void cambiarDireccion(String nueva) {
    direccion = nueva.trim();
    notifyListeners();
  }

  int get unidades => items.fold(0, (s, i) => s + i.cantidad);

  List<ItemCarrito> get seleccionados =>
      items.where((i) => i.seleccionado).toList();

  int get unidadesSeleccionadas =>
      seleccionados.fold(0, (s, i) => s + i.cantidad);

  double get total => seleccionados.fold(0, (s, i) => s + i.subtotal);

  bool get todosSeleccionados =>
      items.isNotEmpty && items.every((i) => i.seleccionado);

  int cantidadDe(int productoId) {
    for (final i in items) {
      if (i.producto.id == productoId) return i.cantidad;
    }
    return 0;
  }

  //devuelve el motivo si no se pudo agregar, o null
  String? agregar(Producto producto, {int cantidad = 1}) {
    final nueva = cantidadDe(producto.id) + cantidad;
    final motivo = ReglasCompra.validarCantidad(producto, nueva);
    if (motivo != null) return motivo;

    final i = items.indexWhere((x) => x.producto.id == producto.id);
    if (i == -1) {
      items = [...items, ItemCarrito(producto: producto, cantidad: cantidad)];
    } else {
      items = [...items]
        ..[i] = items[i].copiarCon(cantidad: nueva, seleccionado: true);
    }
    notifyListeners();
    return null;
  }

  String? cambiarCantidad(int productoId, int cantidad) {
    final i = items.indexWhere((x) => x.producto.id == productoId);
    if (i == -1) return null;
    if (cantidad < 1) {
      quitar(productoId);
      return null;
    }
    final motivo = ReglasCompra.validarCantidad(items[i].producto, cantidad);
    if (motivo != null) return motivo;
    items = [...items]..[i] = items[i].copiarCon(cantidad: cantidad);
    notifyListeners();
    return null;
  }

  //devuelve el item quitado para poder deshacer
  ItemCarrito? quitar(int productoId) {
    final i = items.indexWhere((x) => x.producto.id == productoId);
    if (i == -1) return null;
    final quitado = items[i];
    items = [...items]..removeAt(i);
    notifyListeners();
    return quitado;
  }

  void restaurar(ItemCarrito item) {
    if (cantidadDe(item.producto.id) > 0) return;
    items = [...items, item];
    notifyListeners();
  }

  void alternarSeleccion(int productoId) {
    items = [
      for (final i in items)
        i.producto.id == productoId
            ? i.copiarCon(seleccionado: !i.seleccionado)
            : i,
    ];
    notifyListeners();
  }

  void seleccionarTodos(bool valor) {
    items = [for (final i in items) i.copiarCon(seleccionado: valor)];
    notifyListeners();
  }

  void quitarSeleccionados() {
    items = items.where((i) => !i.seleccionado).toList();
    notifyListeners();
  }

  void vaciar() {
    items = [];
    notifyListeners();
  }

  //registra el pedido; los productos comprados salen del carrito.
  //lanza TiendaException si no se cumple una regla
  Future<Pedido> confirmarCompra() async {
    confirmando = true;
    notifyListeners();
    try {
      final pedido = await confirmar.ejecutar(items, direccion);
      items = items.where((i) => !i.seleccionado).toList();
      return pedido;
    } finally {
      confirmando = false;
      notifyListeners();
    }
  }
}
