import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/item_carrito.dart';
import '../../domain/errores/tienda_exception.dart';
import '../../domain/reglas/reglas_compra.dart';
import '../../routes/app_routes.dart';
import '../theme/app_tema.dart';
import '../utils/formato.dart';
import '../viewmodels/carrito_viewmodel.dart';
import '../viewmodels/catalogo_viewmodel.dart';
import '../viewmodels/navegacion_viewmodel.dart';
import '../viewmodels/pedido_viewmodel.dart';
import '../widgets/comunes.dart';
import '../widgets/imagen_producto.dart';
import '../widgets/menu_contextual.dart';

enum _OpcionCarrito {
  seleccionarTodo,
  quitarSeleccion,
  quitarSeleccionados,
  vaciar,
}

enum _AccionItem { verProducto, sumar, restar, quitar }

class CarritoView extends StatelessWidget {
  const CarritoView({super.key});

  Future<void> _elegirOpcion(
    BuildContext context,
    CarritoViewModel vm,
    _OpcionCarrito opcion,
  ) async {
    switch (opcion) {
      case _OpcionCarrito.seleccionarTodo:
        vm.seleccionarTodos(true);
      case _OpcionCarrito.quitarSeleccion:
        vm.seleccionarTodos(false);
      case _OpcionCarrito.quitarSeleccionados:
        vm.quitarSeleccionados();
      case _OpcionCarrito.vaciar:
        final ok = await showDialog<bool>(
          context: context,
          builder: (d) => AlertDialog(
            title: const Text('¿Vaciar el carrito?'),
            content: Text('Se quitarán ${unidades(vm.unidades)}.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(d, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(d, true),
                child: const Text('Vaciar carrito'),
              ),
            ],
          ),
        );
        if (ok == true) vm.vaciar();
    }
  }

  Future<void> _editarDireccion(
    BuildContext context,
    CarritoViewModel vm,
  ) async {
    final controlador = TextEditingController(text: vm.direccion);
    final nueva = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Dirección de entrega'),
        content: TextField(
          controller: controlador,
          autofocus: true,
          maxLines: 2,
          decoration: const InputDecoration(hintText: 'Calle, número y ciudad'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(d, controlador.text),
            child: const Text('Guardar dirección'),
          ),
        ],
      ),
    );
    controlador.dispose();
    if (nueva != null && nueva.trim().isNotEmpty) vm.cambiarDireccion(nueva);
  }

  Future<void> _confirmar(BuildContext context, CarritoViewModel vm) async {
    final motivo = ReglasCompra.validarCompra(vm.seleccionados);
    if (motivo != null) {
      avisar(context, motivo);
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('¿Confirmar la compra?'),
        content: Text(
          'Pagarás ${dinero(vm.total)} por ${unidades(vm.unidadesSeleccionadas)}. '
          'Lo entregamos en ${vm.direccion}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Seguir revisando'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Confirmar compra'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final pedidos = context.read<PedidoViewModel>();
    final catalogo = context.read<CatalogoViewModel>();
    try {
      final pedido = await vm.confirmarCompra();
      pedidos.agregar(pedido);
      //el stock cambio en la API
      catalogo.cargar();
      if (!context.mounted) return;
      context.read<NavegacionViewModel>().ir(Pestana.pedidos);
      Navigator.pushNamed(
        context,
        AppRoutes.pedido,
        arguments: ArgumentosPedido(pedido.id, recienConfirmado: true),
      );
    } on TiendaException catch (e) {
      if (context.mounted) avisar(context, e.mensaje);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CarritoViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito'),
        actions: [
          if (vm.items.isNotEmpty)
            BotonMasOpciones<_OpcionCarrito>(
              opciones: [
                vm.todosSeleccionados
                    ? const OpcionMenu(
                        valor: _OpcionCarrito.quitarSeleccion,
                        texto: 'Quitar selección',
                        icono: Icons.check_box_outline_blank,
                      )
                    : const OpcionMenu(
                        valor: _OpcionCarrito.seleccionarTodo,
                        texto: 'Seleccionar todo',
                        icono: Icons.check_box_outlined,
                      ),
                OpcionMenu(
                  valor: _OpcionCarrito.quitarSeleccionados,
                  texto: 'Quitar seleccionados',
                  icono: Icons.remove_circle_outline,
                  habilitada: vm.seleccionados.isNotEmpty,
                ),
                const OpcionMenu(
                  valor: _OpcionCarrito.vaciar,
                  texto: 'Vaciar carrito',
                  icono: Icons.delete_outline,
                  destructiva: true,
                ),
              ],
              alElegir: (o) => _elegirOpcion(context, vm, o),
            ),
          const SizedBox(width: 16),
        ],
      ),
      body: vm.items.isEmpty
          ? EstadoVacio(
              icono: Icons.shopping_bag_outlined,
              titulo: 'Tu carrito está vacío',
              mensaje:
                  'Agrega productos desde el catálogo para comprarlos aquí.',
              accion: 'Ver catálogo',
              alAccion: () =>
                  context.read<NavegacionViewModel>().ir(Pestana.catalogo),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    children: [
                      _Direccion(
                        direccion: vm.direccion,
                        alTocar: () => _editarDireccion(context, vm),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Checkbox(
                            value: vm.todosSeleccionados,
                            onChanged: (v) => vm.seleccionarTodos(v ?? false),
                          ),
                          const Expanded(
                            child: Text(
                              'Seleccionar todo',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            unidades(vm.unidades),
                            style: const TextStyle(
                              fontSize: 13,
                              color: Paleta.gris,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      for (final item in vm.items) ...[
                        _FilaItem(item: item),
                        if (item != vm.items.last) const Divider(),
                      ],
                      const SizedBox(height: 12),
                      const Text(
                        'Mantén presionado un producto para ver más opciones.',
                        style: TextStyle(fontSize: 12, color: Paleta.gris),
                      ),
                    ],
                  ),
                ),
                _Resumen(alConfirmar: () => _confirmar(context, vm)),
              ],
            ),
    );
  }
}

class _Direccion extends StatelessWidget {
  final String direccion;
  final VoidCallback alTocar;

  const _Direccion({required this.direccion, required this.alTocar});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Paleta.niebla,
      borderRadius: BorderRadius.circular(Radios.control),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radios.control),
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  direccion.isEmpty
                      ? 'Agrega una dirección de entrega'
                      : direccion,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              const Icon(Icons.chevron_right, color: Paleta.gris),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilaItem extends StatelessWidget {
  final ItemCarrito item;

  const _FilaItem({required this.item});

  void _elegir(BuildContext context, _AccionItem accion) {
    final vm = context.read<CarritoViewModel>();
    final producto = item.producto;
    switch (accion) {
      case _AccionItem.verProducto:
        Navigator.pushNamed(context, AppRoutes.producto, arguments: producto);
      case _AccionItem.sumar:
        final motivo = vm.cambiarCantidad(producto.id, item.cantidad + 1);
        if (motivo != null) avisar(context, motivo);
      case _AccionItem.restar:
        vm.cambiarCantidad(producto.id, item.cantidad - 1);
      case _AccionItem.quitar:
        final quitado = vm.quitar(producto.id);
        if (quitado == null) return;
        avisar(
          context,
          'Quitaste ${producto.nombre}',
          accion: 'Deshacer',
          alAccion: () => vm.restaurar(quitado),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<CarritoViewModel>();
    final producto = item.producto;
    final puedeSumar = item.cantidad < ReglasCompra.cantidadMaxima(producto);

    return MenuContextual<_AccionItem>(
      titulo: producto.nombre,
      opciones: () => [
        const OpcionMenu(
          valor: _AccionItem.verProducto,
          texto: 'Ver producto',
          icono: Icons.visibility_outlined,
        ),
        OpcionMenu(
          valor: _AccionItem.sumar,
          texto: 'Agregar uno más',
          icono: Icons.add,
          habilitada: puedeSumar,
        ),
        OpcionMenu(
          valor: _AccionItem.restar,
          texto: item.cantidad == 1 ? 'Quitar el último' : 'Quitar uno',
          icono: Icons.remove,
        ),
        const OpcionMenu(
          valor: _AccionItem.quitar,
          texto: 'Quitar del carrito',
          icono: Icons.delete_outline,
          destructiva: true,
        ),
      ],
      alElegir: (a) => _elegir(context, a),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Checkbox(
              value: item.seleccionado,
              onChanged: (_) => vm.alternarSeleccion(producto.id),
            ),
            SizedBox(
              width: 78,
              height: 78,
              child: ImagenProducto(
                url: producto.imagenPrincipal,
                radio: Radios.control,
                relleno: const EdgeInsets.all(8),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          dinero(producto.precio),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SelectorCantidad(
                        cantidad: item.cantidad,
                        alRestar: () => _elegir(context, _AccionItem.restar),
                        alSumar: puedeSumar
                            ? () => _elegir(context, _AccionItem.sumar)
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Resumen extends StatelessWidget {
  final VoidCallback alConfirmar;

  const _Resumen({required this.alConfirmar});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CarritoViewModel>();
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: const BoxDecoration(
        color: Paleta.papel,
        border: Border(top: BorderSide(color: Paleta.niebla, width: 1.5)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total, ${unidades(vm.unidadesSeleccionadas)}',
                  style: const TextStyle(color: Paleta.gris),
                ),
              ),
              Text(
                dinero(vm.total),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Row(
            children: [
              Text('Envío', style: TextStyle(color: Paleta.gris)),
              Spacer(),
              Text('Gratis', style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: vm.confirmando || vm.seleccionados.isEmpty
                ? null
                : alConfirmar,
            child: vm.confirmando
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Paleta.tinta,
                    ),
                  )
                : const Text('Confirmar compra'),
          ),
        ],
      ),
    );
  }
}
