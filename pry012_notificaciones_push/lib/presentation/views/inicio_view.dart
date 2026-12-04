import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/estado_conexion.dart';
import '../utils/estado_conexion_estilo.dart';
import '../viewmodels/notificacion_viewmodel.dart';
import '../widgets/estado_conexion_card.dart';
import '../widgets/notificacion_lista.dart';
import '../widgets/token_card.dart';

class InicioView extends StatefulWidget {
  const InicioView({super.key});

  @override
  State<InicioView> createState() => _InicioViewState();
}

class _InicioViewState extends State<InicioView> {
  late final NotificacionViewModel _viewModel;
  late EstadoConexion _estadoAnterior;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<NotificacionViewModel>();
    _estadoAnterior = _viewModel.estado;
    _viewModel.addListener(_avisarCambioDeEstado);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_avisarCambioDeEstado);
    super.dispose();
  }

  /// El ViewModel también avisa cuando llegan notificaciones: el SnackBar
  /// solo se muestra cuando cambia el estado de la conexión.
  void _avisarCambioDeEstado() {
    final estado = _viewModel.estado;
    if (estado == _estadoAnterior) return;
    _estadoAnterior = estado;
    if (estado == EstadoConexion.conectando) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(estado.mensaje), backgroundColor: estado.color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<NotificacionViewModel>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Notificaciones Push'),
      ),
      body: Column(
        children: [
          EstadoConexionCard(estado: viewModel.estado),
          TokenCard(token: viewModel.token),
          const Divider(),
          Expanded(
            child: NotificacionLista(notificaciones: viewModel.notificaciones),
          ),
        ],
      ),
    );
  }
}
