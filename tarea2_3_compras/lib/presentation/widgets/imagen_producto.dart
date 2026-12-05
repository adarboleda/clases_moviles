import 'package:flutter/material.dart';

import '../theme/app_tema.dart';

//foto del producto sobre el mosaico gris claro
class ImagenProducto extends StatelessWidget {
  final String url;
  final double radio;
  final EdgeInsets relleno;
  final bool apagada;

  const ImagenProducto({
    super.key,
    required this.url,
    this.radio = Radios.mosaico,
    this.relleno = const EdgeInsets.all(14),
    this.apagada = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radio),
      child: ColoredBox(
        color: Paleta.niebla,
        child: Padding(
          padding: relleno,
          child: Opacity(
            opacity: apagada ? 0.4 : 1,
            child: url.isEmpty
                ? const _SinImagen()
                : Image.network(
                    url,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const _SinImagen(),
                  ),
          ),
        ),
      ),
    );
  }
}

class _SinImagen extends StatelessWidget {
  const _SinImagen();

  @override
  Widget build(BuildContext context) => const Center(
    child: Icon(Icons.devices_other_outlined, color: Paleta.gris, size: 32),
  );
}
