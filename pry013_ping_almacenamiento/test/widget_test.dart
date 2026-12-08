import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pry013_ping_almacenamiento/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> openApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String pin) async {
    for (final digit in pin.split('')) {
      await tap(tester, digit);
    }
  }

  testWidgets('PIN incorrecto muestra el mensaje', (tester) async {
    await openApp(tester);
    await type(tester, '9999');

    expect(find.text('Pin incorrecto'), findsOneWidget);
  });

  testWidgets('borrar quita el último dígito', (tester) async {
    await openApp(tester);
    await type(tester, '12');
    await tap(tester, '⌫');

    expect(find.byIcon(Icons.circle), findsOneWidget);
  });

  testWidgets('PIN correcto abre la pantalla de inicio', (tester) async {
    await openApp(tester);
    await type(tester, '1234');

    expect(find.text('Bienvenido'), findsOneWidget);
  });

  testWidgets('cambiar PIN y restablecerlo', (tester) async {
    await openApp(tester);
    await tap(tester, 'Cambiar PIN');
    await tester.enterText(find.byType(TextField).first, '1234');
    await tester.enterText(find.byType(TextField).last, '5678');
    await tap(tester, 'Guardar');
    expect(find.text('Pin cambiado correctamente'), findsOneWidget);

    await tap(tester, 'Olvidé mi PIN');
    expect(find.text('PIN restablecido a 1234'), findsOneWidget);
  });
}
