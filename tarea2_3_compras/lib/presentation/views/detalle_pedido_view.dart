import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/pedido.dart';
import '../../routes/app_routes.dart';
import '../theme/app_tema.dart';
import '../utils/formato.dart';
import '../viewmodels/pedido_viewmodel.dart';
import '../widgets/acciones_pedido.dart';
import '../widgets/comunes.dart';
import '../widgets/estado_pedido.dart';
import '../widgets/imagen_producto.dart';
import '../widgets/menu_contextual.dart';

//argumento de la ruta: ArgumentosPedido.
//Escucha al PedidoViewModel: si llega una notificacion de este pedido,
//la pista avanza sola
class DetallePedidoView extends StatefulWidget {
  const DetallePedidoView({super.key});

  @override
  State<DetallePedidoView> createState() => _DetallePedidoViewState();
}

class _DetallePedidoViewState extends State<DetallePedidoView> {
  bool _pedido = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_pedido) return;
    _pedido = true;
    final args = ModalRoute.of(context)!.settings.arguments as ArgumentosPedido;
    final vm = context.read<PedidoViewModel>();
    //abierto desde una notificacion antes de cargar la lista
    if (vm.porId(args.id) == null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => vm.actualizar(args.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as ArgumentosPedido;
    final pedido = context.select<PedidoViewModel, Pedido?>(
      (vm) => vm.porId(args.id),
    );
    final texto = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: BotonCircular(
              icono: Icons.arrow_back,
              tooltip: 'Volver',
              alTocar: () => Navigator.pop(context),
            ),
          ),
        ),
        leadingWidth: 60,
        title: Text('Pedido #${args.id}', style: texto.titleLarge),
        actions: [
          if (pedido != null)
            BotonMasOpciones<AccionPedido>(
              opciones: opcionesPedido(incluirSeguimiento: false),
              alElegir: (a) => ejecutarAccionPedido(context, pedido, a),
            ),
          const SizedBox(width: 16),
        ],
      ),
      body: pedido == null
          ? const Center(child: CircularProgressIndicator(color: Paleta.tinta))
          : RefreshIndicator(
              color: Paleta.tinta,
              onRefresh: () =>
                  context.read<PedidoViewModel>().actualizar(pedido.id),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  if (args.recienConfirmado) ...[
                    _CompraConfirmada(pedido: pedido),
                    const SizedBox(height: 24),
                  ],
                  //la pieza principal: estado en grande y la pista
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    layoutBuilder: (actual, anteriores) => Stack(
                      alignment: Alignment.topLeft,
                      children: [...anteriores, ?actual],
                    ),
                    child: Column(
                      key: ValueKey(pedido.estado),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(pedido.estado.etiqueta, style: texto.displaySmall),
                        const SizedBox(height: 6),
                        Text(
                          pedido.estado.descripcion,
                          style: texto.bodyLarge?.copyWith(color: Paleta.gris),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  PistaPedido(pedido: pedido),
                  if (pedido.enCurso) ...[
                    const SizedBox(height: 18),
                    const Row(
                      children: [
                        Icon(
                          Icons.notifications_active_outlined,
                          size: 18,
                          color: Paleta.gris,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Te avisaremos en este teléfono cuando el pedido cambie de estado.',
                            style: TextStyle(fontSize: 13, color: Paleta.gris),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 28),
                  Text('Productos', style: texto.titleMedium),
                  const SizedBox(height: 8),
                  for (final linea in pedido.items) _Linea(linea: linea),
                  const Divider(height: 24),
                  _Fila(etiqueta: 'Envío', valor: 'Gratis'),
                  _Fila(
                    etiqueta: 'Total',
                    valor: dinero(pedido.total),
                    destacado: true,
                  ),
                  const SizedBox(height: 24),
                  Text('Entrega', style: texto.titleMedium),
                  const SizedBox(height: 8),
                  _Fila(etiqueta: 'Dirección', valor: pedido.direccion),
                  _Fila(etiqueta: 'Compra', valor: fechaCorta(pedido.fecha)),
                ],
              ),
            ),
    );
  }
}

//banner tras confirmar: dice si la notificacion push salio
class _CompraConfirmada extends StatelessWidget {
  final Pedido pedido;

  const _CompraConfirmada({required this.pedido});

  @override
  Widget build(BuildContext context) {
    final envio = pedido.envio;
    final String detalle;
    if (envio == null) {
      detalle = 'Registramos tu pedido.';
    } else if (envio.exitoso) {
      detalle = 'Te enviamos una notificación con el resumen.';
    } else if (envio.modo == 'simulado') {
      detalle =
          'La API está en modo simulado y no envió la notificación. '
          'Falta la clave de Firebase en el servidor.';
    } else if (envio.dispositivos == 0) {
      detalle =
          'Este teléfono no está registrado para recibir avisos. '
          'Revisa el estado de los avisos en tu cuenta.';
    } else {
      detalle = 'No pudimos enviar la notificación a este teléfono.';
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Paleta.lima,
        borderRadius: BorderRadius.circular(Radios.tarjeta),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Compra confirmada',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(detalle, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Linea extends StatelessWidget {
  final LineaPedido linea;

  const _Linea({required this.linea});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: ImagenProducto(
              url: linea.imagen,
              radio: Radios.control,
              relleno: const EdgeInsets.all(6),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(linea.nombre, style: const TextStyle(fontSize: 15)),
                Text(
                  '${linea.cantidad} × ${dinero(linea.precio)}',
                  style: const TextStyle(fontSize: 13, color: Paleta.gris),
                ),
              ],
            ),
          ),
          Text(
            dinero(linea.subtotal),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  final String etiqueta;
  final String valor;
  final bool destacado;

  const _Fila({
    required this.etiqueta,
    required this.valor,
    this.destacado = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(etiqueta, style: const TextStyle(color: Paleta.gris)),
          ),
          Expanded(
            child: Text(
              valor,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: destacado ? 20 : 15,
                fontWeight: destacado ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
