import 'package:flutter_test/flutter_test.dart';

import 'package:tarea2_3_compras/data/datasources/bandeja_local.dart';
import 'package:tarea2_3_compras/data/models/notificacion_model.dart';
import 'package:tarea2_3_compras/data/repositories/notificacion_repository_impl.dart';
import 'package:tarea2_3_compras/domain/entities/item_carrito.dart';
import 'package:tarea2_3_compras/domain/entities/pedido.dart';
import 'package:tarea2_3_compras/domain/errores/tienda_exception.dart';
import 'package:tarea2_3_compras/domain/reglas/reglas_compra.dart';
import 'package:tarea2_3_compras/domain/usecases/confirmar_compra.dart';
import 'package:tarea2_3_compras/domain/usecases/iniciar_sesion.dart';
import 'package:tarea2_3_compras/domain/usecases/obtener_pedidos.dart';
import 'package:tarea2_3_compras/presentation/utils/formato.dart';
import 'package:tarea2_3_compras/presentation/viewmodels/carrito_viewmodel.dart';
import 'package:tarea2_3_compras/presentation/viewmodels/pedido_viewmodel.dart';

import 'fakes.dart';

Matcher lanzaRegla(String texto) => throwsA(
  isA<ReglaNegocioException>().having(
    (e) => e.mensaje,
    'mensaje',
    contains(texto),
  ),
);

void main() {
  group('Reglas de compra', () {
    test('valida stock, agotados y el máximo por producto', () {
      final telefono = producto(1, 'iPhone', stock: 3);
      expect(ReglasCompra.validarCantidad(telefono, 3), isNull);
      expect(ReglasCompra.validarCantidad(telefono, 4), contains('quedan 3'));
      expect(
        ReglasCompra.validarCantidad(producto(2, 'A', stock: 20), 6),
        contains('5 unidades'),
      );
      expect(
        ReglasCompra.validarCantidad(producto(3, 'Base', stock: 0), 1),
        contains('agotado'),
      );
      expect(ReglasCompra.cantidadMaxima(telefono), 3);
    });

    test('valida correo y contraseña antes de llamar a la API', () {
      final iniciar = IniciarSesion(TiendaFalsa());
      expect(() => iniciar.ejecutar('ana', 'voltio123'), lanzaRegla('formato'));
      expect(
        () => iniciar.ejecutar('ana@voltio.ec', ''),
        lanzaRegla('contraseña'),
      );
    });
  });

  group('ConfirmarCompra', () {
    test('compra solo los productos seleccionados', () async {
      final tienda = TiendaFalsa();
      final items = [
        ItemCarrito(producto: tienda.productos[0], cantidad: 2),
        ItemCarrito(
          producto: tienda.productos[1],
          cantidad: 1,
          seleccionado: false,
        ),
      ];
      final pedido = await ConfirmarCompra(tienda).ejecutar(items, 'Quito');
      expect(pedido.items.length, 1);
      expect(pedido.total, 1998);
      expect(pedido.estado, EstadoPedido.registrado);
    });

    test('no llama a la API si no hay nada seleccionado', () async {
      final tienda = TiendaFalsa();
      final items = [
        ItemCarrito(
          producto: tienda.productos[0],
          cantidad: 1,
          seleccionado: false,
        ),
      ];
      await expectLater(
        ConfirmarCompra(tienda).ejecutar(items, 'Quito'),
        throwsA(isA<ReglaNegocioException>()),
      );
      expect(tienda.compras, 0);
    });
  });

  group('CarritoViewModel', () {
    test('suma cantidades y respeta el stock', () {
      final carrito = CarritoViewModel(ConfirmarCompra(TiendaFalsa()));
      final tablet = producto(2, 'Tablet', stock: 2);
      expect(carrito.agregar(tablet), isNull);
      expect(carrito.agregar(tablet), isNull);
      expect(carrito.agregar(tablet), contains('quedan 2'));
      expect(carrito.unidades, 2);
      expect(
        carrito.agregar(producto(3, 'Base', stock: 0)),
        contains('agotado'),
      );
    });

    test('quitar y deshacer devuelve el producto', () {
      final carrito = CarritoViewModel(ConfirmarCompra(TiendaFalsa()));
      carrito.agregar(producto(1, 'iPhone'), cantidad: 2);
      final quitado = carrito.quitar(1)!;
      expect(carrito.items, isEmpty);
      carrito.restaurar(quitado);
      expect(carrito.cantidadDe(1), 2);
    });

    test('al confirmar solo deja en el carrito lo no seleccionado', () async {
      final tienda = TiendaFalsa();
      final carrito = CarritoViewModel(ConfirmarCompra(tienda))
        ..direccion = 'Quito';
      carrito.agregar(tienda.productos[0]);
      carrito.agregar(tienda.productos[1]);
      carrito.alternarSeleccion(2);
      expect(carrito.total, 999);

      await carrito.confirmarCompra();
      expect(carrito.items.map((i) => i.producto.id), [2]);
    });
  });

  group('Bandeja de notificaciones', () {
    test('convierte el bloque data de FCM', () {
      final n = NotificacionModel.desdeMensaje(
        id: 'm1',
        titulo: 'Pedido #5 listo',
        cuerpo: 'Sale a entrega',
        datos: {'pedidoId': '5', 'estado': 'listo', 'tipo': 'pedido'},
      );
      expect(n.pedidoId, 5);
      expect(n.estado, EstadoPedido.listo);
      expect(n.leida, isFalse);
    });

    test('no guarda dos veces el mismo mensaje y permite marcarlo', () async {
      final bandeja = BandejaLocal(AlmacenMemoria());
      final repo = NotificacionRepositoryImpl(bandeja);
      final n = NotificacionModel.desdeMensaje(
        id: 'm1',
        titulo: 'Compra confirmada',
        cuerpo: 'Pedido #3',
        datos: {'pedidoId': '3', 'estado': 'registrado'},
        fecha: ahora,
      );
      expect(await bandeja.agregar(n), isTrue);
      expect(await bandeja.agregar(n), isFalse);

      await repo.marcarLeida('m1');
      expect((await repo.obtener()).single.leida, isTrue);
      await repo.eliminar('m1');
      expect(await repo.obtener(), isEmpty);
    });
  });

  test(
    'PedidoViewModel conserva el envío push al recargar los pedidos',
    () async {
      final tienda = TiendaFalsa();
      final pedidos = PedidoViewModel(ObtenerPedidos(tienda));
      final comprado = await tienda.registrarPedido([
        ItemCarrito(producto: tienda.productos[0], cantidad: 1),
      ], 'Quito');
      pedidos.agregar(comprado);

      //GET /pedidos y GET /pedidos/:id devuelven el pedido sin el envio
      await pedidos.cargar();
      expect(pedidos.porId(comprado.id)!.envio!.exitoso, isTrue);
      await pedidos.actualizar(comprado.id);
      expect(pedidos.porId(comprado.id)!.envio!.exitoso, isTrue);
    },
  );

  test('formatea precios en dólares', () {
    expect(dinero(1899), r'$1,899.00');
    expect(dinero(49.5), r'$49.50');
  });
}
