import '../../domain/entities/notificacion.dart';
import '../../domain/repositories/notificacion_repository.dart';
import '../datasources/firebase_messaging_datasource.dart';
import '../datasources/notificacion_local_datasource.dart';
import '../models/notificacion_model.dart';

class NotificacionRepositoryImpl implements NotificacionRepository {
  final FirebaseMessagingDatasource firebase;
  final NotificacionLocalDatasource local;

  NotificacionRepositoryImpl(this.firebase, this.local);

  /// La conexión se considera exitosa cuando FCM registra el dispositivo:
  /// eso exige comunicarse con los servidores de Firebase (inicializar()
  /// por sí solo no lo comprueba, solo carga la configuración local).
  @override
  Future<String> conectar() async {
    await firebase.inicializar();
    await firebase.solicitarPermiso();
    return firebase.registrarDispositivo();
  }

  @override
  Stream<Notificacion> escucharNotificaciones() =>
      firebase.escucharMensajes().map(NotificacionModel.fromRemoteMessage);

  @override
  Future<void> mostrarNotificacionLocal(Notificacion notificacion) =>
      local.mostrar(titulo: notificacion.titulo, cuerpo: notificacion.cuerpo);
}
