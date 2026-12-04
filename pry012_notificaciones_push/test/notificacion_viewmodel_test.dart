import 'package:flutter_test/flutter_test.dart';
import 'package:pry012_notificaciones_push/domain/entities/estado_conexion.dart';
import 'package:pry012_notificaciones_push/domain/entities/notificacion.dart';
import 'package:pry012_notificaciones_push/domain/usecases/conectar_firebase.dart';
import 'package:pry012_notificaciones_push/domain/usecases/escuchar_notificaciones.dart';
import 'package:pry012_notificaciones_push/domain/usecases/mostrar_notificacion_local.dart';
import 'package:pry012_notificaciones_push/presentation/viewmodels/notificacion_viewmodel.dart';

import 'fakes/fake_notificacion_repository.dart';

NotificacionViewModel crearViewModel(FakeNotificacionRepository repo) {
  return NotificacionViewModel(
    ConectarFirebase(repo),
    EscucharNotificaciones(repo),
    MostrarNotificacionLocal(repo),
  );
}

void main() {
  test('empieza en estado conectando y sin token', () {
    final viewModel = crearViewModel(FakeNotificacionRepository());

    expect(viewModel.estado, EstadoConexion.conectando);
    expect(viewModel.token, isNull);
    expect(viewModel.notificaciones, isEmpty);
  });

  test('conexión exitosa: guarda el token y muestra la notificación local',
      () async {
    final repo = FakeNotificacionRepository();
    final viewModel = crearViewModel(repo);

    repo.conexion.complete('token-123');
    await viewModel.iniciar();

    expect(viewModel.estado, EstadoConexion.conectado);
    expect(viewModel.token, 'token-123');
    expect(repo.notificacionesLocales.single.cuerpo,
        'Conexión exitosa a Firebase');
  });

  test('conexión fallida: estado error y sin notificación local', () async {
    final repo = FakeNotificacionRepository();
    final viewModel = crearViewModel(repo);

    repo.conexion.completeError(Exception('Sin internet'));
    await viewModel.iniciar();

    expect(viewModel.estado, EstadoConexion.error);
    expect(viewModel.token, isNull);
    expect(repo.notificacionesLocales, isEmpty);
  });

  test('si falla la notificación local, la conexión sigue siendo exitosa',
      () async {
    final repo = FakeNotificacionRepository(falloNotificacionLocal: true);
    final viewModel = crearViewModel(repo);

    repo.conexion.complete('token-123');
    await viewModel.iniciar();

    expect(viewModel.estado, EstadoConexion.conectado);
  });

  test('las notificaciones push se agregan de la más reciente a la más antigua',
      () async {
    final repo = FakeNotificacionRepository();
    final viewModel = crearViewModel(repo);
    repo.conexion.complete('token-123');
    await viewModel.iniciar();

    repo.notificacionesPush
      ..add(const Notificacion(titulo: 'Primera', cuerpo: '1'))
      ..add(const Notificacion(titulo: 'Segunda', cuerpo: '2'));
    await Future<void>.delayed(Duration.zero);

    expect(
      viewModel.notificaciones.map((n) => n.titulo),
      ['Segunda', 'Primera'],
    );
  });
}
