import '../entities/pedido.dart';
import '../repositories/pedido_repository.dart';

class ObtenerPedidos {
  final PedidoRepository repository;

  ObtenerPedidos(this.repository);

  Future<List<Pedido>> ejecutar() => repository.obtenerPedidos();

  Future<Pedido> porId(int id) => repository.obtenerPedido(id);
}
