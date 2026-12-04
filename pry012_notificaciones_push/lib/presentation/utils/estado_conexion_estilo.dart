import 'package:flutter/material.dart';

import '../../domain/entities/estado_conexion.dart';

/// Texto, color e icono con que se muestra cada estado de conexión.
/// Vive en presentación para que el dominio no dependa de Flutter.
extension EstadoConexionEstilo on EstadoConexion {
  String get mensaje => switch (this) {
    EstadoConexion.conectando => 'Conectando a Firebase...',
    EstadoConexion.conectado => 'Conexión exitosa a Firebase',
    EstadoConexion.error =>
      'No se pudo conectar a Firebase. Revisa tu internet y reinicia la app.',
  };

  Color get color => switch (this) {
    EstadoConexion.conectando => Colors.orange,
    EstadoConexion.conectado => Colors.green,
    EstadoConexion.error => Colors.red,
  };

  IconData get icono => switch (this) {
    EstadoConexion.conectando => Icons.sync,
    EstadoConexion.conectado => Icons.check_circle,
    EstadoConexion.error => Icons.error,
  };
}
