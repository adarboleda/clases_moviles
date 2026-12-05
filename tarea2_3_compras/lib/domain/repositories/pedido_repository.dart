import '../entities/item_carrito.dart';
import '../entities/pedido.dart';

abstract class PedidoRepository {
  Future<List<Pedido>> obtenerPedidos();

  Future<Pedido> obtenerPedido(int id);

  //la API registra el pedido y envia la notificacion "Compra confirmada"
  Future<Pedido> registrarPedido(List<ItemCarrito> items, String direccion);
}
