import '../entities/notificacion.dart';

//resultado de registrar el dispositivo en Firebase y en la API
class RegistroPush {
  final String fid;
  //si es false las notificaciones llegan pero el telefono no las muestra
  final bool permitido;

  const RegistroPush({required this.fid, required this.permitido});
}

//conexion del dispositivo con Firebase Cloud Messaging
abstract class PushRepository {
  //pide permiso, obtiene el FID del dispositivo y lo registra en la API
  Future<RegistroPush> activar();

  //notificaciones que llegan con la app abierta
  Stream<Notificacion> get recibidas;

  //id del pedido de una notificacion que el usuario toco
  Stream<int> get pedidosAbiertos;
}
