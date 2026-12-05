import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/pedido.dart';
import '../../routes/app_routes.dart';
import '../theme/app_tema.dart';
import '../utils/sesion.dart';
import '../viewmodels/catalogo_viewmodel.dart';
import '../viewmodels/navegacion_viewmodel.dart';
import '../viewmodels/notificacion_viewmodel.dart';
import '../viewmodels/pedido_viewmodel.dart';
import '../viewmodels/sesion_viewmodel.dart';
import '../widgets/comunes.dart';
import '../widgets/estado_pedido.dart';
import '../widgets/imagen_producto.dart';
import '../widgets/menu_contextual.dart';
import '../widgets/tarjeta_producto.dart';

IconData iconoCategoria(String id) => switch (id) {
  'telefonos' => Icons.smartphone_outlined,
  'laptops' => Icons.laptop_mac_outlined,
  'tablets' => Icons.tablet_mac_outlined,
  'audio' => Icons.headphones_outlined,
  _ => Icons.watch_outlined,
};

class InicioView extends StatelessWidget {
  const InicioView({super.key});

  void _irACatalogo(BuildContext context, {String? categoria}) {
    final catalogo = context.read<CatalogoViewModel>();
    catalogo.limpiarFiltros();
    catalogo.elegirCategoria(categoria);
    context.read<NavegacionViewModel>().ir(Pestana.catalogo);
  }

  @override
  Widget build(BuildContext context) {
    final catalogo = context.watch<CatalogoViewModel>();
    final enCurso = context.select<PedidoViewModel, List<Pedido>>(
      (vm) => vm.enCurso,
    );
    final texto = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: Paleta.tinta,
        onRefresh: () => Future.wait([
          catalogo.cargar(),
          context.read<PedidoViewModel>().cargar(),
        ]),
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: _Encabezado()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _BuscadorFalso(alTocar: () => _irACatalogo(context)),
              ),
            ),
            const SliverToBoxAdapter(child: _AvisoPush()),
            if (enCurso.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: _PedidoEnCurso(pedido: enCurso.first),
                ),
              ),
            SliverToBoxAdapter(
              child: _Titulo(
                texto: 'Categorías',
                accion: 'Ver todo',
                alAccion: () => _irACatalogo(context),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: catalogo.categorias.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (_, i) {
                    final c = catalogo.categorias[i];
                    return _Categoria(
                      nombre: c.nombre,
                      icono: iconoCategoria(c.id),
                      alTocar: () => _irACatalogo(context, categoria: c.id),
                    );
                  },
                ),
              ),
            ),
            if (catalogo.cargando && catalogo.productos.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(
                    child: CircularProgressIndicator(color: Paleta.tinta),
                  ),
                ),
              )
            else if (catalogo.error.isNotEmpty && catalogo.productos.isEmpty)
              SliverToBoxAdapter(
                child: EstadoVacio(
                  icono: Icons.wifi_off_outlined,
                  titulo: 'No se pudo cargar la tienda',
                  mensaje: catalogo.error,
                  accion: 'Reintentar',
                  alAccion: catalogo.cargar,
                ),
              )
            else ...[
              if (catalogo.ofertas.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _Titulo(
                    texto: 'Ofertas de la semana',
                    accion: 'Ver todo',
                    alAccion: () => _irACatalogo(context),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 252,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: catalogo.ofertas.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 14),
                      itemBuilder: (_, i) => SizedBox(
                        width: 156,
                        //sin Hero: el mismo producto puede estar en la cuadricula
                        child: TarjetaProducto(
                          producto: catalogo.ofertas[i],
                          conHero: false,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                  child: Text('Los más comprados', style: texto.titleLarge),
                ),
              ),
              CuadriculaProductos(productos: catalogo.masValorados),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado();

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<SesionViewModel>().usuario;
    final noLeidas = context.select<NotificacionViewModel, int>(
      (vm) => vm.noLeidas,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          Tooltip(
            message: 'Tu cuenta',
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _mostrarPerfil(context),
              child: CircleAvatar(
                radius: 24,
                backgroundColor: Paleta.lima,
                child: Text(
                  usuario?.iniciales ?? '',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Paleta.tinta,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hola, ${usuario?.primerNombre ?? ''}',
                  style: const TextStyle(fontSize: 13, color: Paleta.gris),
                ),
                Text(
                  usuario?.direccion ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Badge(
            isLabelVisible: noLeidas > 0,
            label: Text('$noLeidas'),
            offset: const Offset(-2, 2),
            child: BotonCircular(
              icono: Icons.notifications_none,
              tooltip: 'Avisos',
              alTocar: () =>
                  context.read<NavegacionViewModel>().ir(Pestana.avisos),
            ),
          ),
        ],
      ),
    );
  }
}

class _BuscadorFalso extends StatelessWidget {
  final VoidCallback alTocar;

  const _BuscadorFalso({required this.alTocar});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Paleta.niebla,
      borderRadius: BorderRadius.circular(Radios.control),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radios.control),
        onTap: alTocar,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Icon(Icons.search, color: Paleta.gris),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Buscar en toda la tienda',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, color: Paleta.gris),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//solo aparece si las notificaciones no estan activas
class _AvisoPush extends StatelessWidget {
  const _AvisoPush();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotificacionViewModel>();
    if (vm.estadoPush == EstadoPush.activo ||
        vm.estadoPush == EstadoPush.inactivo) {
      return const SizedBox.shrink();
    }
    final activando = vm.estadoPush == EstadoPush.activando;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        decoration: BoxDecoration(
          color: activando ? Paleta.niebla : const Color(0xFFFDF3DA),
          borderRadius: BorderRadius.circular(Radios.mosaico),
        ),
        child: Row(
          children: [
            Icon(
              activando
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                activando
                    ? 'Activando los avisos de tus pedidos'
                    : vm.mensajePush,
                style: const TextStyle(fontSize: 13),
              ),
            ),
            if (!activando)
              TextButton(
                onPressed: vm.activar,
                child: const Text('Reintentar'),
              ),
          ],
        ),
      ),
    );
  }
}

//el pedido mas reciente que todavia no se entrega, con su pista
class _PedidoEnCurso extends StatelessWidget {
  final Pedido pedido;

  const _PedidoEnCurso({required this.pedido});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Paleta.niebla,
      borderRadius: BorderRadius.circular(Radios.tarjeta),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radios.tarjeta),
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.pedido,
          arguments: ArgumentosPedido(pedido.id),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: ImagenProducto(
                      url: pedido.items.first.imagen,
                      radio: 12,
                      relleno: const EdgeInsets.all(6),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pedido #${pedido.id}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Paleta.gris,
                          ),
                        ),
                        Text(
                          pedido.estado.descripcion,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Paleta.gris),
                ],
              ),
              const SizedBox(height: 16),
              PistaPedido(pedido: pedido, conEtiquetas: false),
            ],
          ),
        ),
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  final String texto;
  final String accion;
  final VoidCallback alAccion;

  const _Titulo({
    required this.texto,
    required this.accion,
    required this.alAccion,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(texto, style: Theme.of(context).textTheme.titleLarge),
          ),
          TextButton(onPressed: alAccion, child: Text(accion)),
        ],
      ),
    );
  }
}

class _Categoria extends StatelessWidget {
  final String nombre;
  final IconData icono;
  final VoidCallback alTocar;

  const _Categoria({
    required this.nombre,
    required this.icono,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(Radios.control),
      onTap: alTocar,
      child: SizedBox(
        width: 68,
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Paleta.niebla,
                shape: BoxShape.circle,
              ),
              child: Icon(icono, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              nombre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

enum _AccionPerfil { reactivar }

void _mostrarPerfil(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (hoja) {
      final usuario = hoja.watch<SesionViewModel>().usuario;
      final push = hoja.watch<NotificacionViewModel>();
      if (usuario == null) return const SizedBox.shrink();

      final (titulo, detalle) = switch (push.estadoPush) {
        EstadoPush.activo => (
          'Avisos activados',
          'Dispositivo ${push.fid!.substring(0, push.fid!.length.clamp(0, 12))}…',
        ),
        EstadoPush.activando => ('Activando avisos', 'Conectando con Firebase'),
        EstadoPush.inactivo => ('Avisos desactivados', ''),
        _ => ('Avisos sin activar', push.mensajePush),
      };

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Paleta.lima,
                    child: Text(
                      usuario.iniciales,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Paleta.tinta,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          usuario.nombre,
                          style: Theme.of(hoja).textTheme.titleLarge,
                        ),
                        Text(
                          usuario.correo,
                          style: const TextStyle(color: Paleta.gris),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _FilaPerfil(
                icono: Icons.location_on_outlined,
                titulo: 'Dirección de entrega',
                detalle: usuario.direccion,
              ),
              _FilaPerfil(
                icono: push.estadoPush == EstadoPush.activo
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
                titulo: titulo,
                detalle: detalle,
                final_: push.estadoPush == EstadoPush.activo
                    ? null
                    : BotonMasOpciones<_AccionPerfil>(
                        opciones: const [
                          OpcionMenu(
                            valor: _AccionPerfil.reactivar,
                            texto: 'Volver a activar',
                            icono: Icons.refresh,
                          ),
                        ],
                        alElegir: (_) => push.activar(),
                      ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () async {
                  final confirmar = await showDialog<bool>(
                    context: hoja,
                    builder: (d) => AlertDialog(
                      title: const Text('¿Cerrar sesión?'),
                      content: const Text(
                        'Este teléfono dejará de recibir los avisos de tus pedidos.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(d, false),
                          child: const Text('Cancelar'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(d, true),
                          child: const Text('Cerrar sesión'),
                        ),
                      ],
                    ),
                  );
                  if (confirmar == true && hoja.mounted) {
                    Navigator.pop(hoja);
                    if (context.mounted) await cerrarSesion(context);
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar sesión'),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _FilaPerfil extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String detalle;
  final Widget? final_;

  const _FilaPerfil({
    required this.icono,
    required this.titulo,
    required this.detalle,
    this.final_,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Paleta.niebla,
              borderRadius: BorderRadius.circular(Radios.control),
            ),
            child: Icon(icono, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (detalle.isNotEmpty)
                  Text(
                    detalle,
                    style: const TextStyle(fontSize: 13, color: Paleta.gris),
                  ),
              ],
            ),
          ),
          ?final_,
        ],
      ),
    );
  }
}
