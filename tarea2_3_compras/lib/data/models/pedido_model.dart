import '../../domain/entities/item_carrito.dart';
import '../../domain/entities/pedido.dart';

class PedidoModel {
  static Pedido desdeJson(
    Map<String, dynamic> json,
    String Function(String) urlCompleta,
  ) {
    final envio = json['notificacion'] as Map<String, dynamic>?;
    return Pedido(
      id: (json['id'] as num).toInt(),
      items: [
        for (final item in json['items'] as List)
          LineaPedido(
            productoId: (item['productoId'] as num).toInt(),
            nombre: item['nombre'] as String,
            imagen: urlCompleta(item['imagen'] as String? ?? ''),
            precio: (item['precio'] as num).toDouble(),
            cantidad: (item['cantidad'] as num).toInt(),
          ),
      ],
      total: (json['total'] as num).toDouble(),
      direccion: json['direccion'] as String? ?? '',
      estado:
          EstadoPedido.desdeClave(json['estado'] as String?) ??
          EstadoPedido.registrado,
      fecha: DateTime.parse(json['fecha'] as String).toLocal(),
      historial: [
        for (final cambio in json['historial'] as List? ?? const [])
          if (EstadoPedido.desdeClave(cambio['estado'] as String?) != null)
            CambioEstado(
              estado: EstadoPedido.desdeClave(cambio['estado'] as String)!,
              fecha: DateTime.parse(cambio['fecha'] as String).toLocal(),
            ),
      ],
      envio: envio == null
          ? null
          : EnvioPush(
              modo: envio['modo'] as String? ?? '',
              dispositivos: (envio['dispositivos'] as num? ?? 0).toInt(),
              enviados: (envio['enviados'] as num? ?? 0).toInt(),
            ),
    );
  }

  static Map<String, dynamic> nuevoPedidoAJson(
    List<ItemCarrito> items,
    String direccion,
  ) => {
    'items': [
      for (final item in items)
        {'productoId': item.producto.id, 'cantidad': item.cantidad},
    ],
    'direccion': direccion,
  };
}
