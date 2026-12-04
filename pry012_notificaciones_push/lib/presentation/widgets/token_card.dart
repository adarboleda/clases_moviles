import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Muestra el token FCM y permite copiarlo para enviar pruebas
/// desde Firebase Console > Messaging > "Enviar mensaje de prueba".
class TokenCard extends StatelessWidget {
  const TokenCard({super.key, required this.token});

  final String? token;

  @override
  Widget build(BuildContext context) {
    final valor = token;
    return ListTile(
      leading: const Icon(Icons.key),
      title: const Text('Token FCM'),
      subtitle: Text(
        valor ?? 'Obteniendo token...',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.copy),
        tooltip: 'Copiar token',
        onPressed: valor == null ? null : () => _copiar(context, valor),
      ),
    );
  }

  Future<void> _copiar(BuildContext context, String valor) async {
    await Clipboard.setData(ClipboardData(text: valor));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Token copiado')),
    );
  }
}
