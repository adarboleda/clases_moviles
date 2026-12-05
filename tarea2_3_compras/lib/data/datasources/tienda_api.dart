import '../../domain/entities/item_carrito.dart';
import '../../domain/entities/pedido.dart';
import '../../domain/entities/producto.dart';
import '../../domain/entities/usuario.dart';
import '../models/pedido_model.dart';
import '../models/producto_model.dart';
import '../models/usuario_model.dart';
import 'api_cliente.dart';

//endpoints de sesion: /auth
class AuthApi {
  final ApiCliente cliente;

  AuthApi(this.cliente);

  Future<Sesion> login(String correo, String clave) async {
    final json = await cliente.post('/auth/login', {
      'correo': correo,
      'clave': clave,
    });
    return Sesion(
      token: json['token'] as String,
      usuario: UsuarioModel.desdeJson(json['usuario'] as Map<String, dynamic>),
    );
  }

  Future<Usuario> yo() async =>
      UsuarioModel.desdeJson(await cliente.get('/auth/yo'));

  Future<void> logout({String? fid}) =>
      cliente.post('/auth/logout', {'fid': ?fid});
}

//endpoints del catalogo: /categorias y /productos
class ProductoApi {
  final ApiCliente cliente;

  ProductoApi(this.cliente);

  Future<List<Categoria>> categorias() async {
    final lista = await cliente.get('/categorias') as List;
    return [
      for (final json in lista)
        ProductoModel.categoriaDesdeJson(json as Map<String, dynamic>),
    ];
  }

  Future<List<Producto>> productos() async {
    final lista = await cliente.get('/productos') as List;
    return [
      for (final json in lista)
        ProductoModel.desdeJson(
          json as Map<String, dynamic>,
          cliente.urlCompleta,
        ),
    ];
  }
}

//endpoints de pedidos del usuario: /pedidos
class PedidoApi {
  final ApiCliente cliente;

  PedidoApi(this.cliente);

  Pedido _pedido(dynamic json) =>
      PedidoModel.desdeJson(json as Map<String, dynamic>, cliente.urlCompleta);

  Future<List<Pedido>> pedidos() async {
    final lista = await cliente.get('/pedidos') as List;
    return lista.map(_pedido).toList();
  }

  Future<Pedido> pedido(int id) async =>
      _pedido(await cliente.get('/pedidos/$id'));

  Future<Pedido> registrar(List<ItemCarrito> items, String direccion) async =>
      _pedido(
        await cliente.post(
          '/pedidos',
          PedidoModel.nuevoPedidoAJson(items, direccion),
        ),
      );
}

//registro del FID de Firebase para que la API sepa a donde enviar
class DispositivoApi {
  final ApiCliente cliente;

  DispositivoApi(this.cliente);

  Future<void> registrar(String fid, String plataforma) =>
      cliente.post('/dispositivos', {'fid': fid, 'plataforma': plataforma});
}
