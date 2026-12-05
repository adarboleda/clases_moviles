import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'data/datasources/almacen_local.dart';
import 'data/datasources/api_cliente.dart';
import 'data/datasources/bandeja_local.dart';
import 'data/datasources/notificaciones_push.dart';
import 'data/datasources/sesion_local.dart';
import 'data/datasources/tienda_api.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/notificacion_repository_impl.dart';
import 'data/repositories/pedido_repository_impl.dart';
import 'data/repositories/producto_repository_impl.dart';
import 'data/repositories/push_repository_impl.dart';

import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/notificacion_repository.dart';
import 'domain/repositories/pedido_repository.dart';
import 'domain/repositories/producto_repository.dart';
import 'domain/repositories/push_repository.dart';
import 'domain/usecases/activar_notificaciones.dart';
import 'domain/usecases/cerrar_sesion.dart';
import 'domain/usecases/confirmar_compra.dart';
import 'domain/usecases/escuchar_notificaciones.dart';
import 'domain/usecases/gestionar_bandeja.dart';
import 'domain/usecases/iniciar_sesion.dart';
import 'domain/usecases/obtener_catalogo.dart';
import 'domain/usecases/obtener_pedidos.dart';
import 'domain/usecases/restaurar_sesion.dart';

import 'presentation/theme/app_tema.dart';
import 'presentation/viewmodels/carrito_viewmodel.dart';
import 'presentation/viewmodels/catalogo_viewmodel.dart';
import 'presentation/viewmodels/navegacion_viewmodel.dart';
import 'presentation/viewmodels/notificacion_viewmodel.dart';
import 'presentation/viewmodels/pedido_viewmodel.dart';
import 'presentation/viewmodels/sesion_viewmodel.dart';
import 'presentation/views/arranque_view.dart';
import 'presentation/views/detalle_pedido_view.dart';
import 'presentation/views/detalle_producto_view.dart';
import 'presentation/views/login_view.dart';
import 'presentation/views/principal_view.dart';

import 'routes/app_routes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  //se registra lo antes posible para guardar los mensajes que
  //llegan con la app cerrada (Firebase se inicializa despues, al activar)
  if (pushSoportado) {
    FirebaseMessaging.onBackgroundMessage(manejarMensajeEnSegundoPlano);
  }

  //inyeccion de dependencias: datasource -> repository -> usecase -> viewmodel
  final cliente = ApiCliente();
  final almacen = AlmacenPreferencias();
  final bandeja = BandejaLocal(almacen);

  runApp(
    MultiProvider(
      providers: crearProveedores(
        auth: AuthRepositoryImpl(
          api: AuthApi(cliente),
          local: SesionLocal(almacen),
          cliente: cliente,
        ),
        productos: ProductoRepositoryImpl(ProductoApi(cliente)),
        pedidos: PedidoRepositoryImpl(PedidoApi(cliente)),
        notificaciones: NotificacionRepositoryImpl(bandeja),
        push: PushRepositoryImpl(
          push: NotificacionesPush(),
          api: DispositivoApi(cliente),
          bandeja: bandeja,
        ),
      ),
      child: const VoltioApp(),
    ),
  );
}

//crea los casos de uso y los view models a partir de los repositorios.
//las pruebas lo usan con repositorios falsos
List<SingleChildWidget> crearProveedores({
  required AuthRepository auth,
  required ProductoRepository productos,
  required PedidoRepository pedidos,
  required NotificacionRepository notificaciones,
  required PushRepository push,
}) {
  return [
    ChangeNotifierProvider(create: (_) => NavegacionViewModel()),
    ChangeNotifierProvider(
      create: (_) => SesionViewModel(
        IniciarSesion(auth),
        RestaurarSesion(auth),
        CerrarSesion(auth, notificaciones),
      ),
    ),
    ChangeNotifierProvider(
      create: (_) => CatalogoViewModel(ObtenerCatalogo(productos)),
    ),
    ChangeNotifierProvider(
      create: (_) => CarritoViewModel(ConfirmarCompra(pedidos)),
    ),
    ChangeNotifierProvider(
      create: (_) => PedidoViewModel(ObtenerPedidos(pedidos)),
    ),
    ChangeNotifierProvider(
      lazy: false,
      create: (_) => NotificacionViewModel(
        GestionarBandeja(notificaciones),
        ActivarNotificaciones(push),
        EscucharNotificaciones(push),
      ),
    ),
  ];
}

class VoltioApp extends StatelessWidget {
  const VoltioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Voltio',
      theme: AppTema.tema,
      initialRoute: AppRoutes.arranque,
      routes: {
        AppRoutes.arranque: (_) => const ArranqueView(),
        AppRoutes.login: (_) => const LoginView(),
        AppRoutes.principal: (_) => const PrincipalView(),
        AppRoutes.producto: (_) => const DetalleProductoView(),
        AppRoutes.pedido: (_) => const DetallePedidoView(),
      },
    );
  }
}
