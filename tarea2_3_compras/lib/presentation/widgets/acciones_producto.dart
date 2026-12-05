import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/producto.dart';
import '../../routes/app_routes.dart';
import '../viewmodels/carrito_viewmodel.dart';
import '../viewmodels/catalogo_viewmodel.dart';
import '../viewmodels/navegacion_viewmodel.dart';
import 'comunes.dart';
import 'menu_contextual.dart';

enum AccionProducto { verDetalle, agregarCarrito, favorito, verCategoria }

//opciones del menu contextual de un producto
List<OpcionMenu<AccionProducto>> opcionesProducto(
  BuildContext context,
  Producto producto, {
  bool incluirDetalle = true,
}) {
  final catalogo = context.read<CatalogoViewModel>();
  final favorito = catalogo.esFavorito(producto.id);
  return [
    if (incluirDetalle)
      const OpcionMenu(
        valor: AccionProducto.verDetalle,
        texto: 'Ver detalle',
        icono: Icons.visibility_outlined,
      ),
    OpcionMenu(
      valor: AccionProducto.agregarCarrito,
      texto: producto.agotado ? 'Agotado' : 'Agregar al carrito',
      icono: Icons.add_shopping_cart_outlined,
      habilitada: !producto.agotado,
    ),
    OpcionMenu(
      valor: AccionProducto.favorito,
      texto: favorito ? 'Quitar de favoritos' : 'Agregar a favoritos',
      icono: favorito ? Icons.favorite : Icons.favorite_border,
    ),
    OpcionMenu(
      valor: AccionProducto.verCategoria,
      texto: 'Más de ${catalogo.nombreCategoria(producto.categoria)}',
      icono: Icons.grid_view_outlined,
    ),
  ];
}

void agregarAlCarrito(BuildContext context, Producto producto) {
  final motivo = context.read<CarritoViewModel>().agregar(producto);
  if (motivo != null) {
    avisar(context, motivo);
    return;
  }
  avisar(
    context,
    'Agregaste ${producto.nombre} al carrito',
    accion: 'Ver carrito',
    alAccion: () {
      Navigator.of(context)
          .popUntil((r) => r.settings.name == AppRoutes.principal || r.isFirst);
      context.read<NavegacionViewModel>().ir(Pestana.carrito);
    },
  );
}

void alternarFavorito(BuildContext context, Producto producto) {
  final agregado = context.read<CatalogoViewModel>().alternarFavorito(
    producto.id,
  );
  avisar(context, agregado ? 'Guardado en favoritos' : 'Quitado de favoritos');
}

void ejecutarAccionProducto(
  BuildContext context,
  Producto producto,
  AccionProducto accion,
) {
  switch (accion) {
    case AccionProducto.verDetalle:
      Navigator.pushNamed(context, AppRoutes.producto, arguments: producto);
    case AccionProducto.agregarCarrito:
      agregarAlCarrito(context, producto);
    case AccionProducto.favorito:
      alternarFavorito(context, producto);
    case AccionProducto.verCategoria:
      final catalogo = context.read<CatalogoViewModel>();
      catalogo.limpiarFiltros();
      catalogo.elegirCategoria(producto.categoria);
      Navigator.of(context)
          .popUntil((r) => r.settings.name == AppRoutes.principal || r.isFirst);
      context.read<NavegacionViewModel>().ir(Pestana.catalogo);
  }
}
