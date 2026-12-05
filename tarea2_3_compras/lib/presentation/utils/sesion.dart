import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../routes/app_routes.dart';
import '../viewmodels/carrito_viewmodel.dart';
import '../viewmodels/catalogo_viewmodel.dart';
import '../viewmodels/navegacion_viewmodel.dart';
import '../viewmodels/notificacion_viewmodel.dart';
import '../viewmodels/pedido_viewmodel.dart';
import '../viewmodels/sesion_viewmodel.dart';

//despues de iniciar sesion: carga la tienda y registra el dispositivo en FCM
void prepararTienda(BuildContext context) {
  final usuario = context.read<SesionViewModel>().usuario;
  if (usuario == null) return;
  context.read<CarritoViewModel>().direccion = usuario.direccion;
  context.read<NavegacionViewModel>().ir(Pestana.inicio);
  context.read<CatalogoViewModel>().cargar();
  context.read<PedidoViewModel>().cargar();
  context.read<NotificacionViewModel>().activar();
}

Future<void> cerrarSesion(BuildContext context) async {
  final notificaciones = context.read<NotificacionViewModel>();
  final pedidos = context.read<PedidoViewModel>();
  final carrito = context.read<CarritoViewModel>();
  final navegador = Navigator.of(context);

  await context.read<SesionViewModel>().cerrarSesion(fid: notificaciones.fid);
  notificaciones.limpiar();
  pedidos.limpiar();
  carrito.vaciar();
  navegador.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
}
