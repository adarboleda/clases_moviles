import '../entities/item_carrito.dart';
import '../entities/pedido.dart';
import '../errores/tienda_exception.dart';
import '../reglas/reglas_compra.dart';
import '../repositories/pedido_repository.dart';

class ConfirmarCompra {
  final PedidoRepository repository;

  ConfirmarCompra(this.repository);

  //registra el pedido con los items seleccionados del carrito
  Future<Pedido> ejecutar(List<ItemCarrito> items, String direccion) async {
    final seleccionados = items.where((i) => i.seleccionado).toList();
    final motivo = ReglasCompra.validarCompra(seleccionados);
    if (motivo != null) throw ReglaNegocioException(motivo);
    if (direccion.trim().isEmpty) {
      throw const ReglaNegocioException('Ingresa la dirección de entrega');
    }
    return repository.registrarPedido(seleccionados, direccion.trim());
  }
}
