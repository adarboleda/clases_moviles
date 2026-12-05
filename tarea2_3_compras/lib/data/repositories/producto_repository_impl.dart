import '../../domain/entities/producto.dart';
import '../../domain/repositories/producto_repository.dart';
import '../datasources/tienda_api.dart';

class ProductoRepositoryImpl implements ProductoRepository {
  final ProductoApi api;

  ProductoRepositoryImpl(this.api);

  @override
  Future<List<Categoria>> obtenerCategorias() => api.categorias();

  @override
  Future<List<Producto>> obtenerProductos() => api.productos();
}
