import '../../domain/entities/producto.dart';

class ProductoModel {
  static Categoria categoriaDesdeJson(Map<String, dynamic> json) =>
      Categoria(id: json['id'] as String, nombre: json['nombre'] as String);

  //urlCompleta convierte las rutas de las imagenes en URLs de la API
  static Producto desdeJson(
    Map<String, dynamic> json,
    String Function(String) urlCompleta,
  ) => Producto(
    id: (json['id'] as num).toInt(),
    nombre: json['nombre'] as String,
    marca: json['marca'] as String? ?? '',
    categoria: json['categoria'] as String,
    precio: (json['precio'] as num).toDouble(),
    precioAnterior: (json['precioAnterior'] as num?)?.toDouble(),
    stock: (json['stock'] as num).toInt(),
    calificacion: (json['calificacion'] as num? ?? 0).toDouble(),
    resenas: (json['resenas'] as num? ?? 0).toInt(),
    descripcion: json['descripcion'] as String? ?? '',
    imagenes: [
      for (final ruta in json['imagenes'] as List? ?? const [])
        urlCompleta(ruta as String),
    ],
  );
}
