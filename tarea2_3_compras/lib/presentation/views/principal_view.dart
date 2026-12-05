import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/notificacion.dart';
import '../../routes/app_routes.dart';
import '../viewmodels/carrito_viewmodel.dart';
import '../viewmodels/navegacion_viewmodel.dart';
import '../viewmodels/notificacion_viewmodel.dart';
import '../viewmodels/pedido_viewmodel.dart';
import 'carrito_view.dart';
import 'catalogo_view.dart';
import 'inicio_view.dart';
import 'notificaciones_view.dart';
import 'pedidos_view.dart';

//pantalla con la barra inferior. Tambien reacciona a las notificaciones:
//actualiza el pedido que cambio y abre el pedido de la notificacion tocada
class PrincipalView extends StatefulWidget {
  const PrincipalView({super.key});

  @override
  State<PrincipalView> createState() => _PrincipalViewState();
}

class _PrincipalViewState extends State<PrincipalView>
    with WidgetsBindingObserver {
  final _suscripciones = <StreamSubscription>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final notificaciones = context.read<NotificacionViewModel>();
    _suscripciones
      ..add(notificaciones.nuevas.listen(_alLlegarNotificacion))
      ..add(notificaciones.aperturas.listen((_) => _abrirPendiente()));
    //notificacion tocada mientras la app arrancaba
    WidgetsBinding.instance.addPostFrameCallback((_) => _abrirPendiente());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final s in _suscripciones) {
      s.cancel();
    }
    super.dispose();
  }

  //al volver a la app se leen las notificaciones guardadas en segundo plano
  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) {
      context.read<NotificacionViewModel>().cargar();
      context.read<PedidoViewModel>().cargar();
    }
  }

  void _alLlegarNotificacion(Notificacion notificacion) {
    final id = notificacion.pedidoId;
    if (id != null) context.read<PedidoViewModel>().actualizar(id);
  }

  void _abrirPendiente() {
    final id = context.read<NotificacionViewModel>().tomarPedidoPendiente();
    if (id == null || !mounted) return;
    context.read<PedidoViewModel>().actualizar(id);
    Navigator.of(context)
        .pushNamed(AppRoutes.pedido, arguments: ArgumentosPedido(id));
  }

  @override
  Widget build(BuildContext context) {
    final pestana = context.watch<NavegacionViewModel>().actual;
    final enCarrito = context.select<CarritoViewModel, int>(
      (vm) => vm.unidades,
    );
    final noLeidas = context.select<NotificacionViewModel, int>(
      (vm) => vm.noLeidas,
    );

    return Scaffold(
      //IndexedStack mantiene vivas las pestañas; HeroMode deja
      //activas solo las animaciones Hero de la pestaña visible
      body: IndexedStack(
        index: pestana.index,
        children: [
          for (final (i, vista) in const [
            InicioView(),
            CatalogoView(),
            CarritoView(),
            PedidosView(),
            NotificacionesView(),
          ].indexed)
            HeroMode(enabled: i == pestana.index, child: vista),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: pestana.index,
        onDestinationSelected: (i) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          context.read<NavegacionViewModel>().ir(Pestana.values[i]);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          const NavigationDestination(
            icon: Icon(Icons.manage_search_outlined),
            selectedIcon: Icon(Icons.manage_search),
            label: 'Catálogo',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: enCarrito > 0,
              label: Text('$enCarrito'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: enCarrito > 0,
              label: Text('$enCarrito'),
              child: const Icon(Icons.shopping_bag),
            ),
            label: 'Carrito',
          ),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Pedidos',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: noLeidas > 0,
              label: Text('$noLeidas'),
              child: const Icon(Icons.notifications_none),
            ),
            selectedIcon: Badge(
              isLabelVisible: noLeidas > 0,
              label: Text('$noLeidas'),
              child: const Icon(Icons.notifications),
            ),
            label: 'Avisos',
          ),
        ],
      ),
    );
  }
}
