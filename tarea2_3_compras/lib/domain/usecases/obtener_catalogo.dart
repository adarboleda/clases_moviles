import '../entities/producto.dart';
import '../repositories/producto_repository.dart';

class Catalogo {
  final List<Categoria> categorias;
  final List<Producto> productos;

  const Catalogo({required this.categorias, required this.productos});
}

class ObtenerCatalogo {
  final ProductoRepository repository;

  ObtenerCatalogo(this.repository);

  Future<Catalogo> ejecutar() async {
    final respuestas = await Future.wait([
      repository.obtenerCategorias(),
      repository.obtenerProductos(),
    ]);
    return Catalogo(
      categorias: respuestas[0] as List<Categoria>,
      productos: respuestas[1] as List<Producto>,
    );
  }
}
