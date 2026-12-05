import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/pedido.dart';
import '../../routes/app_routes.dart';
import '../viewmodels/carrito_viewmodel.dart';
import '../viewmodels/catalogo_viewmodel.dart';
import '../viewmodels/navegacion_viewmodel.dart';
import '../viewmodels/pedido_viewmodel.dart';
import 'comunes.dart';
import 'menu_contextual.dart';

enum AccionPedido { verSeguimiento, volverAComprar, copiarNumero, actualizar }

List<OpcionMenu<AccionPedido>> opcionesPedido({
  bool incluirSeguimiento = true,
}) => [
  if (incluirSeguimiento)
    const OpcionMenu(
      valor: AccionPedido.verSeguimiento,
      texto: 'Ver seguimiento',
      icono: Icons.timeline,
    ),
  const OpcionMenu(
    valor: AccionPedido.volverAComprar,
    texto: 'Volver a comprar',
    icono: Icons.replay,
  ),
  const OpcionMenu(
    valor: AccionPedido.copiarNumero,
    texto: 'Copiar número de pedido',
    icono: Icons.copy_outlined,
  ),
  const OpcionMenu(
    valor: AccionPedido.actualizar,
    texto: 'Actualizar estado',
    icono: Icons.refresh,
  ),
];

//agrega al carrito los productos del pedido que siguen disponibles
void _volverAComprar(BuildContext context, Pedido pedido) {
  final catalogo = context.read<CatalogoViewModel>();
  final carrito = context.read<CarritoViewModel>();
  var agregados = 0;
  String? motivo;
  for (final linea in pedido.items) {
    final producto = catalogo.porId(linea.productoId);
    if (producto == null) continue;
    final error = carrito.agregar(producto, cantidad: linea.cantidad);
    if (error == null) {
      agregados++;
    } else {
      motivo ??= error;
    }
  }
  if (agregados == 0) {
    avisar(context, motivo ?? 'Estos productos ya no están disponibles');
    return;
  }
  avisar(
    context,
    agregados == pedido.items.length
        ? 'Agregamos el pedido #${pedido.id} al carrito'
        : 'Agregamos $agregados de ${pedido.items.length} productos. $motivo',
    accion: 'Ver carrito',
    alAccion: () {
      Navigator.of(context)
          .popUntil((r) => r.settings.name == AppRoutes.principal || r.isFirst);
      context.read<NavegacionViewModel>().ir(Pestana.carrito);
    },
  );
}

Future<void> ejecutarAccionPedido(
  BuildContext context,
  Pedido pedido,
  AccionPedido accion,
) async {
  switch (accion) {
    case AccionPedido.verSeguimiento:
      Navigator.pushNamed(
        context,
        AppRoutes.pedido,
        arguments: ArgumentosPedido(pedido.id),
      );
    case AccionPedido.volverAComprar:
      _volverAComprar(context, pedido);
    case AccionPedido.copiarNumero:
      await Clipboard.setData(ClipboardData(text: '${pedido.id}'));
      if (context.mounted) avisar(context, 'Número de pedido copiado');
    case AccionPedido.actualizar:
      await context.read<PedidoViewModel>().actualizar(pedido.id);
      if (context.mounted) avisar(context, 'Estado actualizado');
  }
}
