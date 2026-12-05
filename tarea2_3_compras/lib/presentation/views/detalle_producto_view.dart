import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/producto.dart';
import '../theme/app_tema.dart';
import '../utils/formato.dart';
import '../viewmodels/carrito_viewmodel.dart';
import '../viewmodels/catalogo_viewmodel.dart';
import '../widgets/acciones_producto.dart';
import '../widgets/comunes.dart';
import '../widgets/menu_contextual.dart';

//argumento de la ruta: Producto
class DetalleProductoView extends StatefulWidget {
  const DetalleProductoView({super.key});

  @override
  State<DetalleProductoView> createState() => _DetalleProductoViewState();
}

class _DetalleProductoViewState extends State<DetalleProductoView> {
  int _foto = 0;

  @override
  Widget build(BuildContext context) {
    final argumento = ModalRoute.of(context)!.settings.arguments as Producto;
    //se usa la version del catalogo por si el stock cambio
    final producto =
        context.select<CatalogoViewModel, Producto?>(
          (vm) => vm.porId(argumento.id),
        ) ??
        argumento;
    final favorito = context.select<CatalogoViewModel, bool>(
      (vm) => vm.esFavorito(producto.id),
    );
    final enCarrito = context.select<CarritoViewModel, int>(
      (vm) => vm.cantidadDe(producto.id),
    );
    final texto = Theme.of(context).textTheme;
    final entrega = DateTime.now().add(const Duration(days: 2));

    return Scaffold(
      backgroundColor: Paleta.niebla,
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: Row(
                            children: [
                              BotonCircular(
                                icono: Icons.arrow_back,
                                tooltip: 'Volver',
                                fondo: Paleta.papel,
                                alTocar: () => Navigator.pop(context),
                              ),
                              const Spacer(),
                              BotonCircular(
                                icono: favorito
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                tooltip: favorito
                                    ? 'Quitar de favoritos'
                                    : 'Agregar a favoritos',
                                fondo: Paleta.papel,
                                color: favorito ? Paleta.error : Paleta.tinta,
                                alTocar: () =>
                                    alternarFavorito(context, producto),
                              ),
                              const SizedBox(width: 10),
                              _MenuProducto(producto: producto),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 300,
                          child: PageView.builder(
                            itemCount: producto.imagenes.length,
                            onPageChanged: (i) => setState(() => _foto = i),
                            itemBuilder: (_, i) {
                              final imagen = Padding(
                                padding: const EdgeInsets.all(28),
                                child: Image.network(
                                  producto.imagenes[i],
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.devices_other_outlined,
                                    size: 64,
                                    color: Paleta.gris,
                                  ),
                                ),
                              );
                              return i == 0
                                  ? Hero(
                                      tag: 'producto-${producto.id}',
                                      child: imagen,
                                    )
                                  : imagen;
                            },
                          ),
                        ),
                        if (producto.imagenes.length > 1)
                          _Puntos(
                            total: producto.imagenes.length,
                            actual: _foto,
                          ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Paleta.papel,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(Radios.hoja),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(producto.nombre, style: texto.headlineSmall),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _Dato(
                              icono: Icons.star_rounded,
                              colorIcono: Paleta.limaProfunda,
                              texto: producto.calificacion.toStringAsFixed(1),
                              detalle: '${producto.resenas} reseñas',
                            ),
                            _Dato(
                              icono: producto.agotado
                                  ? Icons.remove_shopping_cart_outlined
                                  : Icons.inventory_2_outlined,
                              texto: producto.agotado
                                  ? 'Agotado'
                                  : '${producto.stock} disponibles',
                            ),
                            _Dato(
                              icono: Icons.sell_outlined,
                              texto: producto.marca,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Paleta.niebla,
                            borderRadius: BorderRadius.circular(Radios.mosaico),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                dinero(producto.precio),
                                style: texto.titleLarge,
                              ),
                              const SizedBox(width: 10),
                              if (producto.tieneDescuento)
                                Text(
                                  'antes ${dinero(producto.precioAnterior!)}',
                                  style: texto.bodyMedium?.copyWith(
                                    color: Paleta.gris,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              const Spacer(),
                              if (producto.tieneDescuento)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Paleta.lima,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '−${producto.porcentajeDescuento}%',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          producto.descripcion,
                          style: texto.bodyLarge?.copyWith(color: Paleta.gris),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: Paleta.papel,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(
                    onPressed: producto.agotado
                        ? null
                        : () => agregarAlCarrito(context, producto),
                    child: Text(
                      producto.agotado
                          ? 'Producto agotado'
                          : 'Agregar al carrito',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    enCarrito > 0
                        ? 'Tienes $enCarrito en el carrito. Entrega el ${fechaLarga(entrega)}'
                        : 'Entrega el ${fechaLarga(entrega)}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//"···" con las mismas acciones del menu contextual, menos "Ver detalle"
class _MenuProducto extends StatelessWidget {
  final Producto producto;

  const _MenuProducto({required this.producto});

  @override
  Widget build(BuildContext context) {
    return BotonMasOpciones<AccionProducto>(
      fondo: Paleta.papel,
      opciones: opcionesProducto(context, producto, incluirDetalle: false),
      alElegir: (accion) => ejecutarAccionProducto(context, producto, accion),
    );
  }
}

class _Puntos extends StatelessWidget {
  final int total;
  final int actual;

  const _Puntos({required this.total, required this.actual});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < total; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == actual ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == actual ? Paleta.tinta : Paleta.nieblaOscura,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}

class _Dato extends StatelessWidget {
  final IconData icono;
  final String texto;
  final String? detalle;
  final Color colorIcono;

  const _Dato({
    required this.icono,
    required this.texto,
    this.detalle,
    this.colorIcono = Paleta.tinta,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Paleta.nieblaOscura, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 18, color: colorIcono),
          const SizedBox(width: 6),
          Text(texto, style: const TextStyle(fontWeight: FontWeight.w600)),
          if (detalle != null) ...[
            const SizedBox(width: 6),
            Text(
              detalle!,
              style: const TextStyle(fontSize: 12, color: Paleta.gris),
            ),
          ],
        ],
      ),
    );
  }
}
