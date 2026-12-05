import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/producto.dart';
import '../theme/app_tema.dart';
import '../utils/formato.dart';
import '../viewmodels/catalogo_viewmodel.dart';
import 'acciones_producto.dart';
import 'imagen_producto.dart';
import 'menu_contextual.dart';

//producto en la cuadricula. Mantener presionado abre su menu contextual
class TarjetaProducto extends StatelessWidget {
  final Producto producto;
  //la foto vuela al detalle; se apaga si el producto se repite en la pantalla
  final bool conHero;

  const TarjetaProducto({
    super.key,
    required this.producto,
    this.conHero = true,
  });

  @override
  Widget build(BuildContext context) {
    final favorito = context.select<CatalogoViewModel, bool>(
      (vm) => vm.esFavorito(producto.id),
    );
    final texto = Theme.of(context).textTheme;

    return MenuContextual<AccionProducto>(
      titulo: producto.nombre,
      opciones: () => opcionesProducto(context, producto),
      alElegir: (accion) => ejecutarAccionProducto(context, producto, accion),
      alTocar: () =>
          ejecutarAccionProducto(context, producto, AccionProducto.verDetalle),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              children: [
                Positioned.fill(
                  child: HeroMode(
                    enabled: conHero,
                    child: Hero(
                      tag: 'producto-${producto.id}',
                      child: ImagenProducto(
                        url: producto.imagenPrincipal,
                        apagada: producto.agotado,
                      ),
                    ),
                  ),
                ),
                if (producto.tieneDescuento)
                  Positioned(
                    left: 10,
                    top: 10,
                    child: _Etiqueta(
                      texto: '−${producto.porcentajeDescuento}%',
                      fondo: Paleta.lima,
                    ),
                  ),
                if (producto.agotado)
                  const Positioned(
                    left: 10,
                    top: 10,
                    child: _Etiqueta(texto: 'Agotado', fondo: Paleta.papel),
                  ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: _BotonFavorito(
                    activo: favorito,
                    alTocar: () => alternarFavorito(context, producto),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            producto.nombre,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: texto.titleSmall?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                dinero(producto.precio),
                style: texto.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (producto.tieneDescuento) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    dinero(producto.precioAnterior!),
                    overflow: TextOverflow.ellipsis,
                    style: texto.bodySmall?.copyWith(
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  final String texto;
  final Color fondo;

  const _Etiqueta({required this.texto, required this.fondo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _BotonFavorito extends StatelessWidget {
  final bool activo;
  final VoidCallback alTocar;

  const _BotonFavorito({required this.activo, required this.alTocar});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: activo ? 'Quitar de favoritos' : 'Agregar a favoritos',
      child: Material(
        color: Paleta.papel,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: alTocar,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(
              activo ? Icons.favorite : Icons.favorite_border,
              size: 18,
              color: activo ? Paleta.error : Paleta.tinta,
            ),
          ),
        ),
      ),
    );
  }
}

//cuadricula de dos columnas que se usa en inicio y en el catalogo
class CuadriculaProductos extends StatelessWidget {
  final List<Producto> productos;

  const CuadriculaProductos({super.key, required this.productos});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid.builder(
        itemCount: productos.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 22,
          crossAxisSpacing: 14,
          childAspectRatio: 0.66,
        ),
        itemBuilder: (_, i) => TarjetaProducto(producto: productos[i]),
      ),
    );
  }
}
