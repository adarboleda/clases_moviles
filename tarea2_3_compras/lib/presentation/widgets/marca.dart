import 'package:flutter/material.dart';

import '../theme/app_tema.dart';

//circulo lima con el rayo de Voltio
class MarcaVoltio extends StatelessWidget {
  final double tamano;

  const MarcaVoltio({super.key, this.tamano = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: const BoxDecoration(
        color: Paleta.lima,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.bolt, size: tamano * 0.56, color: Paleta.tinta),
    );
  }
}
