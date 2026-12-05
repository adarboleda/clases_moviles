import '../../domain/entities/item_carrito.dart';
import '../../domain/entities/pedido.dart';
import '../../domain/repositories/pedido_repository.dart';
import '../datasources/tienda_api.dart';

class PedidoRepositoryImpl implements PedidoRepository {
  final PedidoApi api;

  PedidoRepositoryImpl(this.api);

  @override
  Future<List<Pedido>> obtenerPedidos() => api.pedidos();

  @override
  Future<Pedido> obtenerPedido(int id) => api.pedido(id);

  @override
  Future<Pedido> registrarPedido(List<ItemCarrito> items, String direccion) =>
      api.registrar(items, direccion);
}
