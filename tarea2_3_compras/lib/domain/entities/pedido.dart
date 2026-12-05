//estados en el orden en que avanza un pedido
enum EstadoPedido {
  registrado('registrado', 'Registrado', 'Recibimos tu compra'),
  enPreparacion(
    'en_preparacion',
    'En preparación',
    'Estamos empacando tus productos',
  ),
  listo('listo', 'Listo', 'Tu pedido sale a entrega'),
  entregado('entregado', 'Entregado', 'Pedido entregado');

  //valor que usa la API
  final String clave;
  final String etiqueta;
  final String descripcion;

  const EstadoPedido(this.clave, this.etiqueta, this.descripcion);

  static EstadoPedido? desdeClave(String? clave) {
    for (final estado in values) {
      if (estado.clave == clave) return estado;
    }
    return null;
  }

  bool get esFinal => this == entregado;
}

class LineaPedido {
  final int productoId;
  final String nombre;
  final String imagen;
  final double precio;
  final int cantidad;

  const LineaPedido({
    required this.productoId,
    required this.nombre,
    required this.imagen,
    required this.precio,
    required this.cantidad,
  });

  double get subtotal => precio * cantidad;
}

class CambioEstado {
  final EstadoPedido estado;
  final DateTime fecha;

  const CambioEstado({required this.estado, required this.fecha});
}

//resultado del envio de la notificacion push que hizo la API
class EnvioPush {
  final String modo;
  final int dispositivos;
  final int enviados;

  const EnvioPush({
    required this.modo,
    required this.dispositivos,
    required this.enviados,
  });

  bool get exitoso => enviados > 0;
}

class Pedido {
  final int id;
  final List<LineaPedido> items;
  final double total;
  final String direccion;
  final EstadoPedido estado;
  final DateTime fecha;
  final List<CambioEstado> historial;
  //solo viene al confirmar la compra
  final EnvioPush? envio;

  const Pedido({
    required this.id,
    required this.items,
    required this.total,
    required this.direccion,
    required this.estado,
    required this.fecha,
    required this.historial,
    this.envio,
  });

  int get unidades => items.fold(0, (suma, item) => suma + item.cantidad);

  bool get enCurso => !estado.esFinal;

  Pedido conEnvio(EnvioPush? envio) => Pedido(
    id: id,
    items: items,
    total: total,
    direccion: direccion,
    estado: estado,
    fecha: fecha,
    historial: historial,
    envio: envio,
  );

  DateTime? fechaDe(EstadoPedido buscado) {
    for (final cambio in historial) {
      if (cambio.estado == buscado) return cambio.fecha;
    }
    return null;
  }
}
