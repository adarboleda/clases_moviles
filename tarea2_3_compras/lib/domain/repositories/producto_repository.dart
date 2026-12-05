import '../entities/producto.dart';

abstract class ProductoRepository {
  Future<List<Categoria>> obtenerCategorias();

  Future<List<Producto>> obtenerProductos();
}
