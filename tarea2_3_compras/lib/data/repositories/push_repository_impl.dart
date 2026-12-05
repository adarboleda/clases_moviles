import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../../domain/entities/notificacion.dart';
import '../../domain/errores/tienda_exception.dart';
import '../../domain/repositories/push_repository.dart';
import '../datasources/bandeja_local.dart';
import '../datasources/notificaciones_push.dart';
import '../datasources/tienda_api.dart';

class PushRepositoryImpl implements PushRepository {
  final NotificacionesPush push;
  final DispositivoApi api;
  final BandejaLocal bandeja;

  final _recibidas = StreamController<Notificacion>.broadcast();
  StreamSubscription? _mensajes;
  StreamSubscription? _cambiosFid;

  PushRepositoryImpl({
    required this.push,
    required this.api,
    required this.bandeja,
  });

  @override
  Stream<Notificacion> get recibidas => _recibidas.stream;

  @override
  Stream<int> get pedidosAbiertos => push.pedidosAbiertos;

  @override
  Future<RegistroPush> activar() async {
    if (!pushSoportado) {
      throw const TiendaException(
        'Las notificaciones push solo funcionan en Android e iOS',
      );
    }
    await push.inicializar();
    final permitido = await push.solicitarPermiso();

    final String fid;
    try {
      fid = await push.registrar();
    } on TimeoutException {
      throw const TiendaException(
        'Firebase no respondió. Revisa la conexión a internet del teléfono.',
      );
    }
    await api.registrar(fid, push.plataforma);

    _mensajes ??= push.enPrimerPlano.listen(_alRecibir);
    _cambiosFid ??= push.fidActualizado.listen((nuevo) {
      api.registrar(nuevo, push.plataforma).catchError((_) {});
    });

    return RegistroPush(fid: fid, permitido: permitido);
  }

  Future<void> _alRecibir(RemoteMessage mensaje) async {
    final notificacion = notificacionDesdeMensaje(mensaje);
    final nueva = await bandeja.agregar(notificacion);
    if (!nueva) return;
    await push.mostrar(notificacion);
    _recibidas.add(notificacion);
  }
}
