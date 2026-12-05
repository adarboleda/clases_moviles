import 'package:flutter/material.dart';

import '../../domain/entities/pedido.dart';
import '../theme/app_tema.dart';
import '../utils/formato.dart';

//pastilla con el estado del pedido
class ChipEstado extends StatelessWidget {
  final EstadoPedido estado;

  const ChipEstado(this.estado, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Paleta.deEstado(estado),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        estado.etiqueta,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Paleta.tinta,
        ),
      ),
    );
  }
}

//pista de seguimiento: cuatro tramos que se llenan de lima
//a medida que el pedido avanza. Si llega una notificacion con
//la pantalla abierta, el tramo nuevo se llena con una animacion
class PistaPedido extends StatelessWidget {
  final Pedido pedido;
  final bool conEtiquetas;

  const PistaPedido({
    super.key,
    required this.pedido,
    this.conEtiquetas = true,
  });

  @override
  Widget build(BuildContext context) {
    final actual = pedido.estado.index;
    return Semantics(
      label:
          'Estado del pedido: ${pedido.estado.etiqueta}, paso ${actual + 1} de 4',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final estado in EstadoPedido.values) ...[
            if (estado.index > 0) const SizedBox(width: 6),
            Expanded(
              child: _Tramo(
                estado: estado,
                alcanzado: estado.index <= actual,
                fecha: pedido.fechaDe(estado),
                conEtiqueta: conEtiquetas,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Tramo extends StatelessWidget {
  final EstadoPedido estado;
  final bool alcanzado;
  final DateTime? fecha;
  final bool conEtiqueta;

  const _Tramo({
    required this.estado,
    required this.alcanzado,
    required this.fecha,
    required this.conEtiqueta,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Container(
            height: conEtiqueta ? 8 : 5,
            //se distingue tanto sobre blanco como sobre las tarjetas grises
            color: Paleta.nieblaOscura,
            alignment: Alignment.centerLeft,
            child: AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              widthFactor: alcanzado ? 1 : 0,
              heightFactor: 1,
              child: const ColoredBox(color: Paleta.lima),
            ),
          ),
        ),
        if (conEtiqueta) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Text(
              estado.etiqueta,
              style: TextStyle(
                fontSize: 12,
                height: 1.2,
                fontWeight: alcanzado ? FontWeight.w600 : FontWeight.w400,
                color: alcanzado ? Paleta.tinta : Paleta.gris,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            fecha == null ? '' : hora(fecha!),
            style: const TextStyle(fontSize: 12, color: Paleta.gris),
          ),
        ],
      ],
    );
  }
}
