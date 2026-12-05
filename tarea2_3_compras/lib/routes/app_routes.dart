class AppRoutes {
  static const arranque = '/';
  static const login = '/login';
  static const principal = '/principal';
  //argumento: Producto
  static const producto = '/producto';
  //argumento: ArgumentosPedido
  static const pedido = '/pedido';
}

class ArgumentosPedido {
  final int id;
  //true cuando se abre justo despues de confirmar la compra
  final bool recienConfirmado;

  const ArgumentosPedido(this.id, {this.recienConfirmado = false});
}
