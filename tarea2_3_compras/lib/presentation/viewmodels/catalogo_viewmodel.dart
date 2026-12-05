import 'package:flutter/material.dart';

import '../../domain/entities/producto.dart';
import '../../domain/errores/tienda_exception.dart';
import '../../domain/usecases/obtener_catalogo.dart';

class CatalogoViewModel extends ChangeNotifier {
  final ObtenerCatalogo obtener;

  CatalogoViewModel(this.obtener);

  List<Categoria> categorias = [];
  List<Producto> productos = [];
  bool cargando = false;
  String error = '';

  //filtros del catalogo
  String? categoria;
  String busqueda = '';
  bool soloFavoritos = false;
  final Set<int> favoritos = {};

  Future<void> cargar() async {
    cargando = true;
    notifyListeners();
    try {
      final catalogo = await obtener.ejecutar();
      categorias = catalogo.categorias;
      productos = catalogo.productos;
      error = '';
    } on TiendaException catch (e) {
      error = e.mensaje;
    } catch (_) {
      error = 'No se pudo cargar el catálogo';
    }
    cargando = false;
    notifyListeners();
  }

  List<Producto> get filtrados {
    final texto = busqueda.trim().toLowerCase();
    return productos.where((p) {
      if (categoria != null && p.categoria != categoria) return false;
      if (soloFavoritos && !favoritos.contains(p.id)) return false;
      if (texto.isNotEmpty &&
          !'${p.nombre} ${p.marca}'.toLowerCase().contains(texto)) {
        return false;
      }
      return true;
    }).toList();
  }

  //productos con descuento y stock, para la pantalla de inicio
  List<Producto> get ofertas =>
      productos.where((p) => p.tieneDescuento && !p.agotado).toList();

  List<Producto> get masValorados {
    final lista = productos.where((p) => !p.agotado).toList()
      ..sort((a, b) => b.resenas.compareTo(a.resenas));
    return lista.take(6).toList();
  }

  Producto? porId(int id) {
    for (final p in productos) {
      if (p.id == id) return p;
    }
    return null;
  }

  String nombreCategoria(String id) {
    for (final c in categorias) {
      if (c.id == id) return c.nombre;
    }
    return id;
  }

  bool esFavorito(int id) => favoritos.contains(id);

  //devuelve true si quedo como favorito
  bool alternarFavorito(int id) {
    final agregado = favoritos.add(id);
    if (!agregado) favoritos.remove(id);
    notifyListeners();
    return agregado;
  }

  void elegirCategoria(String? id) {
    categoria = id;
    notifyListeners();
  }

  void buscar(String texto) {
    busqueda = texto;
    notifyListeners();
  }

  void verSoloFavoritos(bool valor) {
    soloFavoritos = valor;
    notifyListeners();
  }

  void limpiarFiltros() {
    categoria = null;
    busqueda = '';
    soloFavoritos = false;
    notifyListeners();
  }
}
