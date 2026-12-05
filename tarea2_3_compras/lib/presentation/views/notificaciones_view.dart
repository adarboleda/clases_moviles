import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/notificacion.dart';
import '../../domain/entities/pedido.dart';
import '../../routes/app_routes.dart';
import '../theme/app_tema.dart';
import '../utils/formato.dart';
import '../viewmodels/notificacion_viewmodel.dart';
import '../widgets/comunes.dart';
import '../widgets/menu_contextual.dart';

enum _OpcionBandeja { marcarTodas, borrarTodas }

enum _AccionAviso { verPedido, marcarLeida, marcarNoLeida, eliminar }

//notificaciones push recibidas en este telefono
class NotificacionesView extends StatelessWidget {
  const NotificacionesView({super.key});

  Future<void> _elegirOpcion(
    BuildContext context,
    NotificacionViewModel vm,
    _OpcionBandeja opcion,
  ) async {
    switch (opcion) {
      case _OpcionBandeja.marcarTodas:
        await vm.marcarTodasLeidas();
      case _OpcionBandeja.borrarTodas:
        final ok = await showDialog<bool>(
          context: context,
          builder: (d) => AlertDialog(
            title: const Text('¿Borrar todos los avisos?'),
            content: const Text(
              'Se borran de este teléfono. Tus pedidos no cambian.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(d, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(d, true),
                child: const Text('Borrar avisos'),
              ),
            ],
          ),
        );
        if (ok == true) await vm.eliminarTodas();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotificacionViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Avisos'),
        actions: [
          if (vm.lista.isNotEmpty)
            BotonMasOpciones<_OpcionBandeja>(
              opciones: [
                OpcionMenu(
                  valor: _OpcionBandeja.marcarTodas,
                  texto: 'Marcar todos como leídos',
                  icono: Icons.done_all,
                  habilitada: vm.noLeidas > 0,
                ),
                const OpcionMenu(
                  valor: _OpcionBandeja.borrarTodas,
                  texto: 'Borrar todos',
                  icono: Icons.delete_sweep_outlined,
                  destructiva: true,
                ),
              ],
              alElegir: (o) => _elegirOpcion(context, vm, o),
            ),
          const SizedBox(width: 16),
        ],
      ),
      body: RefreshIndicator(
        color: Paleta.tinta,
        onRefresh: vm.cargar,
        child: vm.lista.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 60),
                  EstadoVacio(
                    icono: Icons.notifications_none,
                    titulo: 'Aún no tienes avisos',
                    mensaje:
                        'Cuando confirmes una compra o tu pedido cambie de '
                        'estado, el aviso aparecerá aquí.',
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 28),
                itemCount: vm.lista.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (_, i) {
                  if (i == vm.lista.length) {
                    return const Padding(
                      padding: EdgeInsets.fromLTRB(8, 12, 8, 0),
                      child: Text(
                        'Mantén presionado un aviso para ver más opciones.',
                        style: TextStyle(fontSize: 12, color: Paleta.gris),
                      ),
                    );
                  }
                  return _FilaAviso(notificacion: vm.lista[i]);
                },
              ),
      ),
    );
  }
}

class _FilaAviso extends StatelessWidget {
  final Notificacion notificacion;

  const _FilaAviso({required this.notificacion});

  void _abrir(BuildContext context) {
    final vm = context.read<NotificacionViewModel>();
    if (!notificacion.leida) vm.marcarLeida(notificacion);
    if (notificacion.pedidoId != null) {
      Navigator.pushNamed(
        context,
        AppRoutes.pedido,
        arguments: ArgumentosPedido(notificacion.pedidoId!),
      );
    }
  }

  Future<void> _elegir(BuildContext context, _AccionAviso accion) async {
    final vm = context.read<NotificacionViewModel>();
    switch (accion) {
      case _AccionAviso.verPedido:
        _abrir(context);
      case _AccionAviso.marcarLeida:
        await vm.marcarLeida(notificacion);
      case _AccionAviso.marcarNoLeida:
        await vm.marcarLeida(notificacion, leida: false);
      case _AccionAviso.eliminar:
        await vm.eliminar(notificacion);
        if (!context.mounted) return;
        avisar(
          context,
          'Aviso eliminado',
          accion: 'Deshacer',
          alAccion: () => vm.restaurar(notificacion),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = notificacion;
    return MenuContextual<_AccionAviso>(
      titulo: n.titulo,
      opciones: () => [
        if (n.esDePedido)
          const OpcionMenu(
            valor: _AccionAviso.verPedido,
            texto: 'Ver pedido',
            icono: Icons.inventory_2_outlined,
          ),
        n.leida
            ? const OpcionMenu(
                valor: _AccionAviso.marcarNoLeida,
                texto: 'Marcar como no leído',
                icono: Icons.mark_email_unread_outlined,
              )
            : const OpcionMenu(
                valor: _AccionAviso.marcarLeida,
                texto: 'Marcar como leído',
                icono: Icons.mark_email_read_outlined,
              ),
        const OpcionMenu(
          valor: _AccionAviso.eliminar,
          texto: 'Eliminar aviso',
          icono: Icons.delete_outline,
          destructiva: true,
        ),
      ],
      alElegir: (a) => _elegir(context, a),
      alTocar: () => _abrir(context),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
        decoration: BoxDecoration(
          color: n.leida ? Paleta.papel : Paleta.niebla,
          borderRadius: BorderRadius.circular(Radios.mosaico),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: n.estado == null
                    ? Paleta.menta
                    : Paleta.deEstado(n.estado!),
                shape: BoxShape.circle,
              ),
              child: Icon(_icono(n.estado), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          n.titulo,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: n.leida
                                ? FontWeight.w500
                                : FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        haceCuanto(n.fecha, DateTime.now()),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Paleta.gris,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    n.cuerpo,
                    style: const TextStyle(fontSize: 13, color: Paleta.gris),
                  ),
                ],
              ),
            ),
            if (!n.leida)
              Semantics(
                label: 'No leído',
                child: Container(
                  margin: const EdgeInsets.only(left: 8, top: 6),
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Paleta.tinta,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _icono(EstadoPedido? estado) => switch (estado) {
    EstadoPedido.registrado => Icons.receipt_long_outlined,
    EstadoPedido.enPreparacion => Icons.inventory_2_outlined,
    EstadoPedido.listo => Icons.local_shipping_outlined,
    EstadoPedido.entregado => Icons.check,
    null => Icons.campaign_outlined,
  };
}
