import 'package:flutter/material.dart';

import '../../domain/entities/estado_conexion.dart';
import '../utils/estado_conexion_estilo.dart';

class EstadoConexionCard extends StatelessWidget {
  const EstadoConexionCard({super.key, required this.estado});

  final EstadoConexion estado;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      color: estado.color.withValues(alpha: 0.15),
      child: ListTile(
        leading: Icon(estado.icono, color: estado.color, size: 32),
        title: Text(
          estado.mensaje,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
