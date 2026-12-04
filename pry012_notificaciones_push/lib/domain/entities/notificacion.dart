/// Entidad de dominio: una notificación (recibida o generada por la app).
class Notificacion {
  final String titulo;
  final String cuerpo;

  const Notificacion({required this.titulo, required this.cuerpo});
}
