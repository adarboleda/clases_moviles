import '../../domain/entities/notificacion.dart';
import '../../domain/repositories/notificacion_repository.dart';
import '../datasources/bandeja_local.dart';

class NotificacionRepositoryImpl implements NotificacionRepository {
  final BandejaLocal bandeja;

  NotificacionRepositoryImpl(this.bandeja);

  @override
  Future<List<Notificacion>> obtener() => bandeja.leer();

  @override
  Future<void> guardar(Notificacion notificacion) =>
      bandeja.agregar(notificacion);

  Future<void> _actualizar(
    Notificacion Function(Notificacion) cambio, {
    bool Function(Notificacion)? donde,
  }) async {
    final lista = await bandeja.leer();
    await bandeja.escribir([
      for (final n in lista) (donde == null || donde(n)) ? cambio(n) : n,
    ]);
  }

  @override
  Future<void> marcarLeida(String id, {bool leida = true}) =>
      _actualizar((n) => n.copiarCon(leida: leida), donde: (n) => n.id == id);

  @override
  Future<void> marcarTodasLeidas() =>
      _actualizar((n) => n.copiarCon(leida: true));

  @override
  Future<void> eliminar(String id) async {
    final lista = await bandeja.leer();
    await bandeja.escribir(lista.where((n) => n.id != id).toList());
  }

  @override
  Future<void> eliminarTodas() => bandeja.escribir(const []);
}
