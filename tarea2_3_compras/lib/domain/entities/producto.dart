class Categoria {
  final String id;
  final String nombre;

  const Categoria({required this.id, required this.nombre});
}

class Producto {
  final int id;
  final String nombre;
  final String marca;
  final String categoria;
  final double precio;
  final double? precioAnterior;
  final int stock;
  final double calificacion;
  final int resenas;
  final String descripcion;
  //URLs completas de las imagenes
  final List<String> imagenes;

  const Producto({
    required this.id,
    required this.nombre,
    required this.marca,
    required this.categoria,
    required this.precio,
    this.precioAnterior,
    required this.stock,
    required this.calificacion,
    required this.resenas,
    required this.descripcion,
    required this.imagenes,
  });

  bool get agotado => stock <= 0;

  String get imagenPrincipal => imagenes.isEmpty ? '' : imagenes.first;

  bool get tieneDescuento => precioAnterior != null && precioAnterior! > precio;

  int get porcentajeDescuento =>
      tieneDescuento ? ((1 - precio / precioAnterior!) * 100).round() : 0;
}
