import 'producto.dart';

class ItemCarrito {
  final Producto producto;
  final int cantidad;
  //solo los items seleccionados entran en la compra
  final bool seleccionado;

  const ItemCarrito({
    required this.producto,
    required this.cantidad,
    this.seleccionado = true,
  });

  double get subtotal => producto.precio * cantidad;

  ItemCarrito copiarCon({int? cantidad, bool? seleccionado}) => ItemCarrito(
    producto: producto,
    cantidad: cantidad ?? this.cantidad,
    seleccionado: seleccionado ?? this.seleccionado,
  );
}
