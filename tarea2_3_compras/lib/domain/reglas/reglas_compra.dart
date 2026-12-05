import '../entities/item_carrito.dart';
import '../entities/producto.dart';

//mismas reglas que valida la API (api/src/reglas.js)
class ReglasCompra {
  static const maxPorProducto = 5;

  //devuelve el motivo por el que no se puede tener esa cantidad, o null
  static String? validarCantidad(Producto producto, int cantidad) {
    if (producto.agotado) return '${producto.nombre} está agotado';
    if (cantidad < 1) return 'La cantidad mínima es 1';
    if (cantidad > maxPorProducto) {
      return 'Solo se pueden comprar $maxPorProducto unidades de cada producto';
    }
    if (cantidad > producto.stock) {
      return 'Solo quedan ${producto.stock} unidades de ${producto.nombre}';
    }
    return null;
  }

  //cantidad maxima que se puede poner en el carrito
  static int cantidadMaxima(Producto producto) =>
      producto.stock < maxPorProducto ? producto.stock : maxPorProducto;

  static String? validarCompra(List<ItemCarrito> items) {
    if (items.isEmpty) return 'Selecciona al menos un producto para comprar';
    for (final item in items) {
      final motivo = validarCantidad(item.producto, item.cantidad);
      if (motivo != null) return motivo;
    }
    return null;
  }

  static final _correo = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? validarCorreo(String correo) {
    if (correo.trim().isEmpty) return 'Ingresa tu correo';
    if (!_correo.hasMatch(correo.trim())) {
      return 'El correo no tiene un formato válido';
    }
    return null;
  }

  static String? validarClave(String clave) {
    if (clave.isEmpty) return 'Ingresa tu contraseña';
    if (clave.length < 6) return 'La contraseña tiene al menos 6 caracteres';
    return null;
  }
}
