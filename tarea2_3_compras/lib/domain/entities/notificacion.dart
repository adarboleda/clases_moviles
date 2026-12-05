import 'pedido.dart';

//notificacion push recibida en el dispositivo
class Notificacion {
  final String id;
  final String titulo;
  final String cuerpo;
  final DateTime fecha;
  final int? pedidoId;
  final EstadoPedido? estado;
  final bool leida;

  const Notificacion({
    required this.id,
    required this.titulo,
    required this.cuerpo,
    required this.fecha,
    this.pedidoId,
    this.estado,
    this.leida = false,
  });

  bool get esDePedido => pedidoId != null;

  Notificacion copiarCon({bool? leida}) => Notificacion(
    id: id,
    titulo: titulo,
    cuerpo: cuerpo,
    fecha: fecha,
    pedidoId: pedidoId,
    estado: estado,
    leida: leida ?? this.leida,
  );
}
