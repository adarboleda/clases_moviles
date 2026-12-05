import '../../domain/entities/notificacion.dart';
import '../../domain/entities/pedido.dart';

class NotificacionModel {
  //convierte un mensaje de FCM (titulo, cuerpo y bloque data) en una notificacion
  static Notificacion desdeMensaje({
    required String? id,
    required String? titulo,
    required String? cuerpo,
    required Map<String, dynamic> datos,
    DateTime? fecha,
  }) {
    final ahora = fecha ?? DateTime.now();
    return Notificacion(
      id: id ?? 'local-${ahora.microsecondsSinceEpoch}',
      titulo: titulo ?? datos['titulo']?.toString() ?? 'Voltio',
      cuerpo: cuerpo ?? datos['cuerpo']?.toString() ?? '',
      fecha: ahora,
      pedidoId: int.tryParse(datos['pedidoId']?.toString() ?? ''),
      estado: EstadoPedido.desdeClave(datos['estado']?.toString()),
    );
  }

  static Notificacion desdeJson(Map<String, dynamic> json) => Notificacion(
    id: json['id'] as String,
    titulo: json['titulo'] as String,
    cuerpo: json['cuerpo'] as String,
    fecha: DateTime.parse(json['fecha'] as String),
    pedidoId: (json['pedidoId'] as num?)?.toInt(),
    estado: EstadoPedido.desdeClave(json['estado'] as String?),
    leida: json['leida'] as bool? ?? false,
  );

  static Map<String, dynamic> aJson(Notificacion n) => {
    'id': n.id,
    'titulo': n.titulo,
    'cuerpo': n.cuerpo,
    'fecha': n.fecha.toIso8601String(),
    'pedidoId': n.pedidoId,
    'estado': n.estado?.clave,
    'leida': n.leida,
  };
}
