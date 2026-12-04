import 'package:flutter/material.dart';

import '../../domain/entities/notificacion.dart';

class NotificacionLista extends StatelessWidget {
  const NotificacionLista({super.key, required this.notificaciones});

  final List<Notificacion> notificaciones;

  @override
  Widget build(BuildContext context) {
    if (notificaciones.isEmpty) {
      return const Center(child: Text('Aún no hay notificaciones'));
    }
    return ListView.builder(
      itemCount: notificaciones.length,
      itemBuilder: (context, index) {
        final notificacion = notificaciones[index];
        return ListTile(
          leading: const Icon(Icons.notifications),
          title: Text(notificacion.titulo),
          subtitle: Text(notificacion.cuerpo),
        );
      },
    );
  }
}
