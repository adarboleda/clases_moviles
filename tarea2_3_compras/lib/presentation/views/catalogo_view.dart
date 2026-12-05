import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_tema.dart';
import '../utils/formato.dart';
import '../viewmodels/catalogo_viewmodel.dart';
import '../widgets/comunes.dart';
import '../widgets/menu_contextual.dart';
import '../widgets/tarjeta_producto.dart';

enum _OpcionCatalogo { favoritos, todos, limpiar }

class CatalogoView extends StatefulWidget {
  const CatalogoView({super.key});

  @override
  State<CatalogoView> createState() => _CatalogoViewState();
}

class _CatalogoViewState extends State<CatalogoView> {
  final _busqueda = TextEditingController();

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _elegir(CatalogoViewModel vm, _OpcionCatalogo opcion) {
    switch (opcion) {
      case _OpcionCatalogo.favoritos:
        vm.verSoloFavoritos(true);
      case _OpcionCatalogo.todos:
        vm.verSoloFavoritos(false);
      case _OpcionCatalogo.limpiar:
        _busqueda.clear();
        vm.limpiarFiltros();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatalogoViewModel>();
    //el filtro tambien puede cambiar desde otras pantallas
    if (_busqueda.text != vm.busqueda) _busqueda.text = vm.busqueda;
    final productos = vm.filtrados;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo'),
        actions: [
          BotonMasOpciones<_OpcionCatalogo>(
            opciones: [
              vm.soloFavoritos
                  ? const OpcionMenu(
                      valor: _OpcionCatalogo.todos,
                      texto: 'Ver todos los productos',
                      icono: Icons.grid_view_outlined,
                    )
                  : OpcionMenu(
                      valor: _OpcionCatalogo.favoritos,
                      texto: 'Ver solo favoritos (${vm.favoritos.length})',
                      icono: Icons.favorite_border,
                    ),
              const OpcionMenu(
                valor: _OpcionCatalogo.limpiar,
                texto: 'Quitar filtros',
                icono: Icons.filter_alt_off_outlined,
              ),
            ],
            alElegir: (o) => _elegir(vm, o),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: RefreshIndicator(
        color: Paleta.tinta,
        onRefresh: vm.cargar,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: TextField(
                  controller: _busqueda,
                  onChanged: vm.buscar,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre o marca',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: vm.busqueda.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Borrar búsqueda',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _busqueda.clear();
                              vm.buscar('');
                            },
                          ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _Filtro(
                      texto: 'Todo',
                      activo: vm.categoria == null,
                      alTocar: () => vm.elegirCategoria(null),
                    ),
                    for (final c in vm.categorias)
                      _Filtro(
                        texto: c.nombre,
                        activo: vm.categoria == c.id,
                        alTocar: () => vm.elegirCategoria(c.id),
                      ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                child: Text(
                  vm.soloFavoritos
                      ? 'Tus favoritos: ${unidades(productos.length)}'
                      : unidades(productos.length),
                  style: const TextStyle(fontSize: 13, color: Paleta.gris),
                ),
              ),
            ),
            if (vm.cargando && vm.productos.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(color: Paleta.tinta),
                ),
              )
            else if (vm.error.isNotEmpty && vm.productos.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EstadoVacio(
                  icono: Icons.wifi_off_outlined,
                  titulo: 'No se pudo cargar el catálogo',
                  mensaje: vm.error,
                  accion: 'Reintentar',
                  alAccion: vm.cargar,
                ),
              )
            else if (productos.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EstadoVacio(
                  icono: vm.soloFavoritos
                      ? Icons.favorite_border
                      : Icons.search_off_outlined,
                  titulo: vm.soloFavoritos
                      ? 'Aún no tienes favoritos'
                      : 'No encontramos productos',
                  mensaje: vm.soloFavoritos
                      ? 'Mantén presionado un producto y elige "Agregar a favoritos".'
                      : 'Prueba con otra palabra o quita los filtros.',
                  accion: 'Quitar filtros',
                  alAccion: () => _elegir(vm, _OpcionCatalogo.limpiar),
                ),
              )
            else ...[
              CuadriculaProductos(productos: productos),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Filtro extends StatelessWidget {
  final String texto;
  final bool activo;
  final VoidCallback alTocar;

  const _Filtro({
    required this.texto,
    required this.activo,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(texto),
        selected: activo,
        onSelected: (_) => alTocar(),
        showCheckmark: false,
        labelStyle: TextStyle(
          fontFamily: 'Onest',
          fontSize: 14,
          fontWeight: activo ? FontWeight.w600 : FontWeight.w500,
          color: Paleta.tinta,
        ),
        backgroundColor: Paleta.niebla,
        selectedColor: Paleta.lima,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 6),
      ),
    );
  }
}
