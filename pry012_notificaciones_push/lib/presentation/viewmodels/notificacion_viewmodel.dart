import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/estado_conexion.dart';
import '../../domain/entities/notificacion.dart';
import '../../domain/usecases/conectar_firebase.dart';
import '../../domain/usecases/escuchar_notificaciones.dart';
import '../../domain/usecases/mostrar_notificacion_local.dart';

class NotificacionViewModel extends ChangeNotifier {
  final ConectarFirebase _conectarFirebase;
  final EscucharNotificaciones _escucharNotificaciones;
  final MostrarNotificacionLocal _mostrarNotificacionLocal;

  NotificacionViewModel(
    this._conectarFirebase,
    this._escucharNotificaciones,
    this._mostrarNotificacionLocal,
  );

  static const avisoConexionExitosa = Notificacion(
    titulo: 'Firebase',
    cuerpo: 'Conexión exitosa a Firebase',
  );

  EstadoConexion _estado = EstadoConexion.conectando;
  String? _token;
  final List<Notificacion> _notificaciones = [];
  StreamSubscription<Notificacion>? _suscripcion;

  EstadoConexion get estado => _estado;
  String? get token => _token;

  /// Del más reciente al más antiguo.
  List<Notificacion> get notificaciones => List.unmodifiable(_notificaciones);

  Future<void> iniciar() async {
    try {
      _token = await _conectarFirebase();
    } catch (error) {
      debugPrint('No se pudo conectar con Firebase: $error');
      _cambiarEstado(EstadoConexion.error);
      return;
    }
    _cambiarEstado(EstadoConexion.conectado);
    _suscripcion = _escucharNotificaciones().listen(_agregarNotificacion);
    await _avisarConexionExitosa();
  }

  /// Un fallo al mostrar la notificación local no invalida la conexión.
  Future<void> _avisarConexionExitosa() async {
    try {
      await _mostrarNotificacionLocal(avisoConexionExitosa);
    } catch (error) {
      debugPrint('No se pudo mostrar la notificación local: $error');
    }
  }

  void _agregarNotificacion(Notificacion notificacion) {
    _notificaciones.insert(0, notificacion);
    notifyListeners();
  }

  void _cambiarEstado(EstadoConexion estado) {
    _estado = estado;
    notifyListeners();
  }

  @override
  void dispose() {
    _suscripcion?.cancel();
    super.dispose();
  }
}
