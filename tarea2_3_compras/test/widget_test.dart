import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:tarea2_3_compras/data/datasources/bandeja_local.dart';
import 'package:tarea2_3_compras/data/repositories/notificacion_repository_impl.dart';
import 'package:tarea2_3_compras/domain/entities/notificacion.dart';
import 'package:tarea2_3_compras/domain/entities/pedido.dart';
import 'package:tarea2_3_compras/main.dart';
import 'package:tarea2_3_compras/presentation/widgets/acciones_producto.dart';

import 'fakes.dart';

class Entorno {
  final TiendaFalsa tienda;
  final PushFalso push;

  Entorno(this.tienda, this.push);
}

Future<Entorno> abrirApp(WidgetTester tester, {bool conSesion = false}) async {
  await tester.binding.setSurfaceSize(const Size(420, 1300));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  final tienda = TiendaFalsa()..sesionGuardada = conSesion;
  final push = PushFalso();
  await tester.pumpWidget(
    MultiProvider(
      providers: crearProveedores(
        auth: tienda,
        productos: tienda,
        pedidos: tienda,
        notificaciones: NotificacionRepositoryImpl(
          BandejaLocal(AlmacenMemoria()),
        ),
        push: push,
      ),
      child: const VoltioApp(),
    ),
  );
  await tester.pumpAndSettle();
  return Entorno(tienda, push);
}

Future<void> mantenerPresionado(WidgetTester tester, Finder finder) async {
  await tester.longPress(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'inicia sesión y registra el dispositivo para las notificaciones',
    (tester) async {
      final e = await abrirApp(tester);
      expect(find.text('Inicia sesión'), findsOneWidget);

      //validacion antes de llamar a la API
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      expect(find.text('Ingresa tu correo'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Correo'),
        'ana@voltio.ec',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Contraseña'),
        'otra123',
      );
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      expect(
        find.text('El correo o la contraseña no son correctos'),
        findsOneWidget,
      );

      await tester.tap(find.text('Usar'));
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();

      expect(find.text('Hola, Ana'), findsOneWidget);
      expect(find.text('Estamos empacando tus productos'), findsOneWidget);
      expect(e.push.activaciones, 1);
    },
  );

  testWidgets('menú contextual de un producto, carrito y compra confirmada', (
    tester,
  ) async {
    final e = await abrirApp(tester, conSesion: true);

    await tester.tap(find.text('Catálogo').last);
    await tester.pumpAndSettle();
    expect(find.text('3 productos'), findsOneWidget);

    //mantener presionado abre el menu con el nombre del producto
    await mantenerPresionado(tester, find.text('iPhone 13 Pro').last);
    expect(find.text('Ver detalle'), findsOneWidget);
    expect(find.text('Agregar a favoritos'), findsOneWidget);
    expect(find.text('Más de Teléfonos'), findsOneWidget);
    await tester.tap(find.text('Agregar al carrito'));
    await tester.pumpAndSettle();
    expect(find.text('Agregaste iPhone 13 Pro al carrito'), findsOneWidget);

    //el producto agotado tiene la opcion deshabilitada
    //(se espera a que el aviso inferior desaparezca)
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await mantenerPresionado(tester, find.text('Base de carga').last);
    final opcionAgotado = tester.widget<PopupMenuItem<AccionProducto>>(
      find.ancestor(
        of: find.text('Agotado').last,
        matching: find.byType(PopupMenuItem<AccionProducto>),
      ),
    );
    expect(opcionAgotado.enabled, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Carrito').last);
    await tester.pumpAndSettle();
    expect(find.text(r'$999.00'), findsWidgets);

    //menu contextual del item: agregar uno mas
    await mantenerPresionado(tester, find.text('iPhone 13 Pro').last);
    await tester.tap(find.text('Agregar uno más'));
    await tester.pumpAndSettle();
    expect(find.text(r'$1,998.00'), findsOneWidget);

    await tester.tap(find.text('Confirmar compra'));
    await tester.pumpAndSettle();
    expect(find.text('¿Confirmar la compra?'), findsOneWidget);
    await tester.tap(find.text('Confirmar compra').last);
    await tester.pumpAndSettle();

    expect(e.tienda.compras, 1);
    expect(find.text('Pedido #11'), findsOneWidget);
    expect(find.text('Compra confirmada'), findsOneWidget);
    expect(
      find.text('Te enviamos una notificación con el resumen.'),
      findsOneWidget,
    );
    expect(find.text('Registrado'), findsWidgets);

    //al llegar la notificacion se recarga el pedido y el banner se mantiene
    e.push.recibidasCtrl.add(
      Notificacion(
        id: 'fcm-compra',
        titulo: 'Compra confirmada',
        cuerpo: 'Tu pedido #11 quedó registrado.',
        fecha: DateTime.now(),
        pedidoId: 11,
        estado: EstadoPedido.registrado,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Te enviamos una notificación con el resumen.'),
      findsOneWidget,
    );
  });

  testWidgets('quitar un producto del carrito con el menú y deshacer', (
    tester,
  ) async {
    await abrirApp(tester, conSesion: true);
    await tester.tap(find.text('Catálogo').last);
    await tester.pumpAndSettle();
    await mantenerPresionado(tester, find.text('Galaxy Tab S8+').last);
    await tester.tap(find.text('Agregar al carrito'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Carrito').last);
    await tester.pumpAndSettle();
    await mantenerPresionado(tester, find.text('Galaxy Tab S8+').last);
    await tester.tap(find.text('Quitar del carrito'));
    await tester.pumpAndSettle();
    expect(find.text('Tu carrito está vacío'), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(find.text('Tu carrito está vacío'), findsNothing);
  });

  testWidgets('una notificación push actualiza el pedido y aparece en Avisos', (
    tester,
  ) async {
    final e = await abrirApp(tester, conSesion: true);

    //la tienda marca el pedido como listo y llega la notificacion
    e.tienda.cambiarEstado(2, EstadoPedido.listo);
    e.push.recibidasCtrl.add(
      Notificacion(
        id: 'fcm-1',
        titulo: 'Pedido #2 listo',
        cuerpo: 'Tu pedido está empacado y sale a entrega en breve.',
        fecha: DateTime.now(),
        pedidoId: 2,
        estado: EstadoPedido.listo,
      ),
    );
    await tester.pumpAndSettle();

    //la tarjeta de inicio ya muestra el nuevo estado
    expect(find.text('Tu pedido sale a entrega'), findsOneWidget);

    await tester.tap(find.text('Avisos').last);
    await tester.pumpAndSettle();
    expect(find.text('Pedido #2 listo'), findsOneWidget);

    await mantenerPresionado(tester, find.text('Pedido #2 listo'));
    expect(find.text('Marcar como leído'), findsOneWidget);
    await tester.tap(find.text('Marcar como leído'));
    await tester.pumpAndSettle();

    await mantenerPresionado(tester, find.text('Pedido #2 listo'));
    expect(find.text('Marcar como no leído'), findsOneWidget);
    await tester.tap(find.text('Ver pedido'));
    await tester.pumpAndSettle();

    expect(find.text('Pedido #2'), findsOneWidget);
    expect(find.text('Listo'), findsWidgets);
  });

  testWidgets('tocar una notificación del sistema abre el pedido', (
    tester,
  ) async {
    final e = await abrirApp(tester, conSesion: true);
    e.push.abiertosCtrl.add(2);
    await tester.pumpAndSettle();
    expect(find.text('Pedido #2'), findsOneWidget);
    expect(find.text('En preparación'), findsWidgets);
  });

  testWidgets('cerrar sesión desde el perfil quita el dispositivo', (
    tester,
  ) async {
    final e = await abrirApp(tester, conSesion: true);
    await tester.tap(find.byTooltip('Tu cuenta'));
    await tester.pumpAndSettle();
    expect(find.text('Avisos activados'), findsOneWidget);

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión').last);
    await tester.pumpAndSettle();

    expect(e.tienda.fidCerrado, 'fid-de-prueba-123456');
    expect(find.text('Inicia sesión'), findsOneWidget);
  });
}
