import 'dart:async';

import 'package:tarea2_3_compras/data/datasources/almacen_local.dart';
import 'package:tarea2_3_compras/domain/entities/item_carrito.dart';
import 'package:tarea2_3_compras/domain/entities/notificacion.dart';
import 'package:tarea2_3_compras/domain/entities/pedido.dart';
import 'package:tarea2_3_compras/domain/entities/producto.dart';
import 'package:tarea2_3_compras/domain/entities/usuario.dart';
import 'package:tarea2_3_compras/domain/errores/tienda_exception.dart';
import 'package:tarea2_3_compras/domain/repositories/auth_repository.dart';
import 'package:tarea2_3_compras/domain/repositories/pedido_repository.dart';
import 'package:tarea2_3_compras/domain/repositories/producto_repository.dart';
import 'package:tarea2_3_compras/domain/repositories/push_repository.dart';

final ahora = DateTime(2026, 12, 4, 10);

Producto producto(
  int id,
  String nombre, {
  double precio = 100,
  int stock = 5,
  String categoria = 'telefonos',
  double? precioAnterior,
}) => Producto(
  id: id,
  nombre: nombre,
  marca: 'Marca $id',
  categoria: categoria,
  precio: precio,
  precioAnterior: precioAnterior,
  stock: stock,
  calificacion: 4.5,
  resenas: 10 * id,
  descripcion: 'Descripción de $nombre',
  imagenes: const [],
);

const ana = Usuario(
  id: 1,
  nombre: 'Ana Torres',
  correo: 'ana@voltio.ec',
  direccion: 'Av. Amazonas N24-03, Quito',
);

//almacen en memoria en lugar de SharedPreferences
class AlmacenMemoria implements AlmacenLocal {
  final datos = <String, String>{};

  @override
  Future<String?> leer(String clave) async => datos[clave];

  @override
  Future<void> escribir(String clave, String valor) async =>
      datos[clave] = valor;

  @override
  Future<void> borrar(String clave) async => datos.remove(clave);
}

//API en memoria: sesion, catalogo y pedidos con descuento de stock
class TiendaFalsa
    implements AuthRepository, ProductoRepository, PedidoRepository {
  bool sesionGuardada = false;
  String? fidCerrado;
  int compras = 0;

  final productos = <Producto>[
    producto(1, 'iPhone 13 Pro', precio: 999, precioAnterior: 1099),
    producto(2, 'Galaxy Tab S8+', precio: 579, categoria: 'tablets'),
    producto(3, 'Base de carga', precio: 69, stock: 0, categoria: 'accesorios'),
  ];

  late final pedidos = <Pedido>[
    Pedido(
      id: 2,
      items: const [
        LineaPedido(
          productoId: 2,
          nombre: 'Galaxy Tab S8+',
          imagen: '',
          precio: 579,
          cantidad: 1,
        ),
      ],
      total: 579,
      direccion: ana.direccion,
      estado: EstadoPedido.enPreparacion,
      fecha: ahora.subtract(const Duration(days: 1)),
      historial: [
        CambioEstado(
          estado: EstadoPedido.registrado,
          fecha: ahora.subtract(const Duration(days: 1)),
        ),
        CambioEstado(
          estado: EstadoPedido.enPreparacion,
          fecha: ahora.subtract(const Duration(hours: 20)),
        ),
      ],
    ),
  ];

  //simula que la tienda cambio el estado de un pedido
  void cambiarEstado(int id, EstadoPedido estado) {
    final i = pedidos.indexWhere((p) => p.id == id);
    final p = pedidos[i];
    pedidos[i] = Pedido(
      id: p.id,
      items: p.items,
      total: p.total,
      direccion: p.direccion,
      estado: estado,
      fecha: p.fecha,
      historial: [
        ...p.historial,
        CambioEstado(estado: estado, fecha: ahora),
      ],
    );
  }

  @override
  Future<Sesion> iniciarSesion(String correo, String clave) async {
    if (correo != ana.correo || clave != 'voltio123') {
      throw const ReglaNegocioException(
        'El correo o la contraseña no son correctos',
      );
    }
    return const Sesion(token: 'token', usuario: ana);
  }

  @override
  Future<Sesion?> restaurarSesion() async =>
      sesionGuardada ? const Sesion(token: 'token', usuario: ana) : null;

  @override
  Future<void> cerrarSesion({String? fid}) async => fidCerrado = fid;

  @override
  Future<List<Categoria>> obtenerCategorias() async => const [
    Categoria(id: 'telefonos', nombre: 'Teléfonos'),
    Categoria(id: 'tablets', nombre: 'Tablets'),
    Categoria(id: 'accesorios', nombre: 'Accesorios'),
  ];

  @override
  Future<List<Producto>> obtenerProductos() async => List.of(productos);

  @override
  Future<List<Pedido>> obtenerPedidos() async => List.of(pedidos);

  @override
  Future<Pedido> obtenerPedido(int id) async =>
      pedidos.firstWhere((p) => p.id == id);

  @override
  Future<Pedido> registrarPedido(
    List<ItemCarrito> items,
    String direccion,
  ) async {
    compras++;
    final pedido = Pedido(
      id: 10 + compras,
      items: [
        for (final i in items)
          LineaPedido(
            productoId: i.producto.id,
            nombre: i.producto.nombre,
            imagen: '',
            precio: i.producto.precio,
            cantidad: i.cantidad,
          ),
      ],
      total: items.fold(0, (s, i) => s + i.subtotal),
      direccion: direccion,
      estado: EstadoPedido.registrado,
      fecha: ahora,
      historial: [CambioEstado(estado: EstadoPedido.registrado, fecha: ahora)],
      envio: const EnvioPush(modo: 'firebase', dispositivos: 1, enviados: 1),
    );
    //como la API: el resultado del envio solo viene en la respuesta de la compra
    pedidos.add(pedido.conEnvio(null));
    return pedido;
  }
}

//Firebase falso: las pruebas empujan notificaciones y toques
class PushFalso implements PushRepository {
  final recibidasCtrl = StreamController<Notificacion>.broadcast();
  final abiertosCtrl = StreamController<int>.broadcast();
  bool permitido = true;
  int activaciones = 0;

  @override
  Future<RegistroPush> activar() async {
    activaciones++;
    return RegistroPush(fid: 'fid-de-prueba-123456', permitido: permitido);
  }

  @override
  Stream<Notificacion> get recibidas => recibidasCtrl.stream;

  @override
  Stream<int> get pedidosAbiertos => abiertosCtrl.stream;
}
