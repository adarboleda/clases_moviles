import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_tema.dart';

//una opcion de un menu contextual o de un menu "Más opciones"
class OpcionMenu<T> {
  final T valor;
  final String texto;
  final IconData icono;
  final bool destructiva;
  final bool habilitada;

  const OpcionMenu({
    required this.valor,
    required this.texto,
    required this.icono,
    this.destructiva = false,
    this.habilitada = true,
  });
}

List<PopupMenuEntry<T>> _entradas<T>(
  List<OpcionMenu<T>> opciones, {
  String? titulo,
}) {
  return [
    //el titulo recuerda sobre que elemento se abrio el menu
    if (titulo != null) ...[
      PopupMenuItem<T>(
        enabled: false,
        height: 36,
        child: Text(
          titulo,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Onest',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Paleta.gris,
          ),
        ),
      ),
      const PopupMenuDivider(height: 8),
    ],
    for (final opcion in opciones)
      PopupMenuItem<T>(
        value: opcion.valor,
        enabled: opcion.habilitada,
        height: 48,
        child: Row(
          children: [
            Icon(
              opcion.icono,
              size: 20,
              color: !opcion.habilitada
                  ? Paleta.nieblaOscura
                  : opcion.destructiva
                  ? Paleta.error
                  : Paleta.tinta,
            ),
            const SizedBox(width: 14),
            Flexible(
              child: Text(
                opcion.texto,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Onest',
                  fontSize: 15,
                  color: !opcion.habilitada
                      ? Paleta.gris
                      : opcion.destructiva
                      ? Paleta.error
                      : Paleta.tinta,
                ),
              ),
            ),
          ],
        ),
      ),
  ];
}

//abre el menu contextual en la posicion donde el usuario mantuvo presionado
Future<T?> mostrarMenuContextual<T>(
  BuildContext context, {
  required Offset posicion,
  required List<OpcionMenu<T>> opciones,
  String? titulo,
}) {
  final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
  HapticFeedback.mediumImpact();
  return showMenu<T>(
    context: context,
    position: RelativeRect.fromRect(
      posicion & const Size(1, 1),
      Offset.zero & overlay.size,
    ),
    items: _entradas(opciones, titulo: titulo),
  );
}

//envuelve un elemento para que tenga menu contextual:
//mantener presionado en el celular o clic derecho en la PC
class MenuContextual<T> extends StatefulWidget {
  final Widget child;
  final String? titulo;
  //se arma al abrir el menu, asi las opciones reflejan el estado actual
  final List<OpcionMenu<T>> Function() opciones;
  final void Function(T valor) alElegir;
  final VoidCallback? alTocar;

  const MenuContextual({
    super.key,
    required this.child,
    required this.opciones,
    required this.alElegir,
    this.titulo,
    this.alTocar,
  });

  @override
  State<MenuContextual<T>> createState() => _MenuContextualState<T>();
}

class _MenuContextualState<T> extends State<MenuContextual<T>> {
  bool _presionado = false;

  void _presionar(bool valor) {
    if (_presionado != valor) setState(() => _presionado = valor);
  }

  Future<void> _abrir(Offset posicion) async {
    _presionar(false);
    final valor = await mostrarMenuContextual<T>(
      context,
      posicion: posicion,
      opciones: widget.opciones(),
      titulo: widget.titulo,
    );
    if (valor != null && mounted) widget.alElegir(valor);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.alTocar,
      onLongPressDown: (_) => _presionar(true),
      onLongPressCancel: () => _presionar(false),
      onLongPressStart: (d) => _abrir(d.globalPosition),
      onSecondaryTapDown: (d) => _abrir(d.globalPosition),
      //el elemento se hunde un poco para indicar que se abrira el menu
      child: AnimatedScale(
        scale: _presionado ? 0.97 : 1,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

//boton circular "···" con un menu de opciones de la pantalla
class BotonMasOpciones<T> extends StatelessWidget {
  final List<OpcionMenu<T>> opciones;
  final void Function(T valor) alElegir;
  final String tooltip;
  final Color fondo;

  const BotonMasOpciones({
    super.key,
    required this.opciones,
    required this.alElegir,
    this.tooltip = 'Más opciones',
    this.fondo = Paleta.niebla,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      tooltip: tooltip,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 8),
      onSelected: alElegir,
      itemBuilder: (_) => _entradas(opciones),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(color: fondo, shape: BoxShape.circle),
        child: const Icon(Icons.more_horiz, color: Paleta.tinta),
      ),
    );
  }
}
