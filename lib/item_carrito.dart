import 'producto_model.dart';

/// Un renglon del carrito.
///
/// En ReUsa cada articulo de segunda mano es unico (solo hay uno), por eso
/// no existe "cantidad": un producto esta en el carrito o no esta.
class ItemCarrito {
  final Producto producto;

  const ItemCarrito(this.producto);

  double get subtotal => producto.precio;
}
