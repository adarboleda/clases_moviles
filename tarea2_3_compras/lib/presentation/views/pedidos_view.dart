import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/pedido.dart';
import '../theme/app_tema.dart';
import '../utils/formato.dart';
import '../viewmodels/navegacion_viewmodel.dart';
import '../viewmodels/pedido_viewmodel.dart';
import '../widgets/acciones_pedido.dart';
import '../widgets/comunes.dart';
import '../widgets/estado_pedido.dart';
import '../widgets/imagen_producto.dart';
import '../widgets/menu_contextual.dart';

class PedidosView extends StatelessWidget {
  const PedidosView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PedidoViewModel>();
    final texto = Theme.of(context).textTheme;

    Widget contenido;
    if (vm.cargando && vm.pedidos.isEmpty) {
      contenido = const Center(
        child: CircularProgressIndicator(color: Paleta.tinta),
      );
    } else if (vm.error.isNotEmpty && vm.pedidos.isEmpty) {
      contenido = EstadoVacio(
        icono: Icons.wifi_off_outlined,
        titulo: 'No se pudieron cargar tus pedidos',
        mensaje: vm.error,
        accion: 'Reintentar',
        alAccion: vm.cargar,
      );
    } else if (vm.pedidos.isEmpty) {
      contenido = EstadoVacio(
        icono: Icons.inventory_2_outlined,
        titulo: 'Aún no tienes pedidos',
        mensaje: 'Cuando confirmes una compra podrás seguirla desde aquí.',
        accion: 'Ver catálogo',
        alAccion: () =>
            context.read<NavegacionViewModel>().ir(Pestana.catalogo),
      );
    } else {
      contenido = RefreshIndicator(
        color: Paleta.tinta,
        onRefresh: vm.cargar,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            if (vm.enCurso.isNotEmpty) ...[
              Text('En curso', style: texto.titleMedium),
              const SizedBox(height: 12),
              for (final p in vm.enCurso) _TarjetaPedido(pedido: p),
            ],
            if (vm.entregados.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Entregados', style: texto.titleMedium),
              const SizedBox(height: 12),
              for (final p in vm.entregados) _TarjetaPedido(pedido: p),
            ],
            const SizedBox(height: 4),
            const Text(
              'Mantén presionado un pedido para ver más opciones.',
              style: TextStyle(fontSize: 12, color: Paleta.gris),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pedidos')),
      body: contenido,
    );
  }
}

class _TarjetaPedido extends StatelessWidget {
  final Pedido pedido;

  const _TarjetaPedido({required this.pedido});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MenuContextual<AccionPedido>(
        titulo: 'Pedido #${pedido.id}',
        opciones: opcionesPedido,
        alElegir: (a) => ejecutarAccionPedido(context, pedido, a),
        alTocar: () =>
            ejecutarAccionPedido(context, pedido, AccionPedido.verSeguimiento),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Paleta.niebla, width: 1.5),
            borderRadius: BorderRadius.circular(Radios.tarjeta),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pedido #${pedido.id}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    dinero(pedido.total),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  ChipEstado(pedido.estado),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${fechaCorta(pedido.fecha)}, ${unidades(pedido.unidades)}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: Paleta.gris),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final linea in pedido.items.take(4))
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: SizedBox(
                        width: 52,
                        height: 52,
                        child: ImagenProducto(
                          url: linea.imagen,
                          radio: 12,
                          relleno: const EdgeInsets.all(6),
                        ),
                      ),
                    ),
                  if (pedido.items.length > 4)
                    Text(
                      '+${pedido.items.length - 4}',
                      style: const TextStyle(color: Paleta.gris),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              PistaPedido(pedido: pedido, conEtiquetas: false),
            ],
          ),
        ),
      ),
    );
  }
}
