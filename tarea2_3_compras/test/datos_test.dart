import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:tarea2_3_compras/data/datasources/api_cliente.dart';
import 'package:tarea2_3_compras/data/datasources/sesion_local.dart';
import 'package:tarea2_3_compras/data/datasources/tienda_api.dart';
import 'package:tarea2_3_compras/data/repositories/auth_repository_impl.dart';
import 'package:tarea2_3_compras/domain/entities/item_carrito.dart';
import 'package:tarea2_3_compras/domain/entities/pedido.dart';
import 'package:tarea2_3_compras/domain/entities/usuario.dart';
import 'package:tarea2_3_compras/domain/errores/tienda_exception.dart';

import 'fakes.dart';

http.Response json(Object cuerpo, [int codigo = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(cuerpo)),
  codigo,
  headers: {'content-type': 'application/json'},
);

const _usuarioJson = {
  'id': 1,
  'nombre': 'Ana Torres',
  'correo': 'ana@voltio.ec',
  'direccion': 'Quito',
};

void main() {
  test('envía el token y completa las URLs de las imágenes', () async {
    late http.Request recibida;
    final cliente = ApiCliente(
      baseUrl: 'http://api',
      cliente: MockClient((r) async {
        recibida = r;
        return json([
          {
            'id': 1,
            'nombre': 'iPhone 13 Pro',
            'marca': 'Apple',
            'categoria': 'telefonos',
            'precio': 999,
            'precioAnterior': 1099,
            'stock': 6,
            'calificacion': 4.8,
            'resenas': 212,
            'descripcion': 'Pantalla de 6,1 pulgadas',
            'imagenes': ['/productos/iphone/1.webp'],
          },
        ]);
      }),
    )..token = 'abc';

    final productos = await ProductoApi(cliente).productos();
    expect(recibida.headers['Authorization'], 'Bearer abc');
    expect(
      productos.single.imagenes.single,
      'http://api/productos/iphone/1.webp',
    );
    expect(productos.single.porcentajeDescuento, 9);
  });

  test('lee el pedido creado y el resultado del envío push', () async {
    final cliente = ApiCliente(
      baseUrl: 'http://api',
      cliente: MockClient((r) async {
        final cuerpo = jsonDecode(r.body) as Map<String, dynamic>;
        expect(cuerpo['items'], [
          {'productoId': 1, 'cantidad': 2},
        ]);
        return json({
          'id': 7,
          'items': [
            {
              'productoId': 1,
              'nombre': 'iPhone 13 Pro',
              'imagen': '/productos/iphone/1.webp',
              'precio': 999,
              'cantidad': 2,
            },
          ],
          'total': 1998,
          'direccion': 'Quito',
          'estado': 'registrado',
          'fecha': '2026-12-04T15:00:00.000Z',
          'historial': [
            {'estado': 'registrado', 'fecha': '2026-12-04T15:00:00.000Z'},
          ],
          'notificacion': {
            'modo': 'firebase',
            'dispositivos': 1,
            'enviados': 1,
          },
        }, 201);
      }),
    );

    final tienda = TiendaFalsa();
    final pedido = await PedidoApi(cliente).registrar([
      ItemCarrito(producto: tienda.productos.first, cantidad: 2),
    ], 'Quito');
    expect(pedido.id, 7);
    expect(pedido.estado, EstadoPedido.registrado);
    expect(pedido.envio!.exitoso, isTrue);
    expect(pedido.items.single.imagen, 'http://api/productos/iphone/1.webp');
  });

  test('un 401 se convierte en sesión expirada', () async {
    final cliente = ApiCliente(
      baseUrl: 'http://api',
      cliente: MockClient(
        (_) async => json({'mensaje': 'La sesión no es válida'}, 401),
      ),
    );
    expect(
      () => PedidoApi(cliente).pedidos(),
      throwsA(isA<SesionExpiradaException>()),
    );
  });

  test('sin servidor lanza un error de conexión', () async {
    final cliente = ApiCliente(
      baseUrl: 'http://api',
      cliente: MockClient((_) async => throw Exception('sin red')),
    );
    expect(
      () => ProductoApi(cliente).categorias(),
      throwsA(isA<ConexionException>()),
    );
  });

  group('AuthRepositoryImpl', () {
    test('guarda la sesión al iniciar y la restaura', () async {
      var llamadas = 0;
      final cliente = ApiCliente(
        baseUrl: 'http://api',
        cliente: MockClient((r) async {
          llamadas++;
          if (r.url.path == '/auth/login') {
            return json({'token': 't1', 'usuario': _usuarioJson});
          }
          expect(r.headers['Authorization'], 'Bearer t1');
          return json(_usuarioJson);
        }),
      );
      final local = SesionLocal(AlmacenMemoria());
      final repo = AuthRepositoryImpl(
        api: AuthApi(cliente),
        local: local,
        cliente: cliente,
      );

      await repo.iniciarSesion('ana@voltio.ec', 'voltio123');
      cliente.token = null;
      final restaurada = await repo.restaurarSesion();
      expect(restaurada?.usuario.nombre, 'Ana Torres');
      expect(cliente.token, 't1');
      expect(llamadas, 2);
    });

    test('borra la sesión guardada si el token ya no sirve', () async {
      final almacen = AlmacenMemoria();
      final local = SesionLocal(almacen);
      await local.guardar(const Sesion(token: 'viejo', usuario: ana));
      final cliente = ApiCliente(
        baseUrl: 'http://api',
        cliente: MockClient((_) async => json({'mensaje': 'no'}, 401)),
      );
      final repo = AuthRepositoryImpl(
        api: AuthApi(cliente),
        local: local,
        cliente: cliente,
      );

      expect(await repo.restaurarSesion(), isNull);
      expect(almacen.datos, isEmpty);
    });
  });
}
