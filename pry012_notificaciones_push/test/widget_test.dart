import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:pry012_notificaciones_push/domain/entities/notificacion.dart';
import 'package:pry012_notificaciones_push/domain/usecases/conectar_firebase.dart';
import 'package:pry012_notificaciones_push/domain/usecases/escuchar_notificaciones.dart';
import 'package:pry012_notificaciones_push/domain/usecases/mostrar_notificacion_local.dart';
import 'package:pry012_notificaciones_push/main.dart';
import 'package:pry012_notificaciones_push/presentation/viewmodels/notificacion_viewmodel.dart';

import 'fakes/fake_notificacion_repository.dart';

void main() {
  late FakeNotificacionRepository repo;

  /// Monta la app igual que main(), pero con el repositorio falso.
  Future<void> montarApp(WidgetTester tester) async {
    repo = FakeNotificacionRepository();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => NotificacionViewModel(
          ConectarFirebase(repo),
          EscucharNotificaciones(repo),
          MostrarNotificacionLocal(repo),
        )..iniciar(),
        child: const NotificacionesApp(),
      ),
    );
  }

  testWidgets('mientras conecta muestra "Conectando..." sin SnackBar', (
    tester,
  ) async {
    await montarApp(tester);

    expect(find.text('Conectando a Firebase...'), findsOneWidget);
    expect(find.text('Obteniendo token...'), findsOneWidget);
    expect(find.text('Aún no hay notificaciones'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('conexión exitosa: tarjeta verde, token y SnackBar', (
    tester,
  ) async {
    await montarApp(tester);

    repo.conexion.complete('token-de-prueba');
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    // Una vez en la tarjeta de estado y otra en el SnackBar.
    expect(find.text('Conexión exitosa a Firebase'), findsNWidgets(2));
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('token-de-prueba'), findsOneWidget);
  });

  testWidgets('conexión fallida: muestra el error', (tester) async {
    await montarApp(tester);

    repo.conexion.completeError(Exception('Sin internet'));
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byIcon(Icons.error), findsOneWidget);
    expect(find.textContaining('No se pudo conectar'), findsNWidgets(2));
  });

  testWidgets('pinta las notificaciones push recibidas', (tester) async {
    await montarApp(tester);
    repo.conexion.complete('token-de-prueba');
    await tester.pump();

    repo.notificacionesPush.add(
      const Notificacion(titulo: 'Hola', cuerpo: 'Mensaje 1'),
    );
    await tester.pump();

    expect(find.text('Hola'), findsOneWidget);
    expect(find.text('Mensaje 1'), findsOneWidget);
    expect(find.text('Aún no hay notificaciones'), findsNothing);
  });
}
