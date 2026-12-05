import 'package:flutter/material.dart';

enum Pestana { inicio, catalogo, carrito, pedidos, avisos }

//pestaña activa de la barra inferior; otras vistas pueden cambiarla
class NavegacionViewModel extends ChangeNotifier {
  Pestana actual = Pestana.inicio;

  void ir(Pestana pestana) {
    if (actual == pestana) return;
    actual = pestana;
    notifyListeners();
  }
}
