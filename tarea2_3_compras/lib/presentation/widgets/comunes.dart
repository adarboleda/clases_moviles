import 'package:flutter/material.dart';

import '../theme/app_tema.dart';

//mensaje corto en la parte inferior, con una accion opcional
void avisar(
  BuildContext context,
  String mensaje, {
  String? accion,
  VoidCallback? alAccion,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(mensaje),
      duration: const Duration(seconds: 3),
      //con accion Flutter lo deja fijo; aqui se cierra solo para no tapar botones
      persist: false,
      action: accion == null
          ? null
          : SnackBarAction(label: accion, onPressed: alAccion ?? () {}),
    ),
  );
}

//boton redondo sobre fondo claro (volver, favorito, campana)
class BotonCircular extends StatelessWidget {
  final IconData icono;
  final VoidCallback? alTocar;
  final String tooltip;
  final Color fondo;
  final Color color;
  final double tamano;

  const BotonCircular({
    super.key,
    required this.icono,
    required this.tooltip,
    this.alTocar,
    this.fondo = Paleta.niebla,
    this.color = Paleta.tinta,
    this.tamano = 44,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: fondo,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: alTocar,
          child: SizedBox(
            width: tamano,
            height: tamano,
            child: Icon(icono, color: color, size: tamano * 0.48),
          ),
        ),
      ),
    );
  }
}

//pantalla vacia o de error: explica que pasa y que hacer
class EstadoVacio extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String mensaje;
  final String? accion;
  final VoidCallback? alAccion;

  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    required this.mensaje,
    this.accion,
    this.alAccion,
  });

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: Paleta.niebla,
                shape: BoxShape.circle,
              ),
              child: Icon(icono, size: 36, color: Paleta.tinta),
            ),
            const SizedBox(height: 20),
            Text(titulo, style: texto.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              mensaje,
              style: texto.bodyLarge?.copyWith(color: Paleta.gris),
              textAlign: TextAlign.center,
            ),
            if (accion != null) ...[
              const SizedBox(height: 24),
              SizedBox(
                width: 220,
                child: FilledButton(onPressed: alAccion, child: Text(accion!)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

//selector − 1 + del carrito
class SelectorCantidad extends StatelessWidget {
  final int cantidad;
  final VoidCallback? alRestar;
  final VoidCallback? alSumar;

  const SelectorCantidad({
    super.key,
    required this.cantidad,
    this.alRestar,
    this.alSumar,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BotonCircular(
          icono: Icons.remove,
          tooltip: 'Quitar uno',
          tamano: 30,
          alTocar: alRestar,
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$cantidad',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
        BotonCircular(
          icono: Icons.add,
          tooltip: 'Agregar uno',
          tamano: 30,
          alTocar: alSumar,
          color: alSumar == null ? Paleta.gris : Paleta.tinta,
        ),
      ],
    );
  }
}
