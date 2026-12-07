import 'package:flutter/material.dart';

import 'item_carrito.dart';
import 'producto_model.dart';

/// Estado compartido del carrito de compras.
///
/// Vive en memoria mientras la app esta abierta. No hay pago en linea:
/// el carrito sirve para juntar los articulos de interes, ver el total y
/// tener a la mano los datos de contacto de cada vendedor.
class CarritoProvider extends ChangeNotifier {
  // La llave es el id del producto; asi no se puede repetir un articulo.
  final Map<String, ItemCarrito> _items = {};

  List<ItemCarrito> get items => _items.values.toList();

  /// Cuantos articulos hay en el carrito.
  int get cantidad => _items.length;

  double get total =>
      _items.values.fold(0.0, (suma, item) => suma + item.subtotal);

  bool get estaVacio => _items.isEmpty;

  bool contiene(String id) => _items.containsKey(id);

  /// Agrega el articulo. Regresa false si ya estaba en el carrito.
  bool agregar(Producto producto) {
    if (_items.containsKey(producto.id)) return false;
    _items[producto.id] = ItemCarrito(producto);
    notifyListeners();
    return true;
  }

  void quitar(String id) {
    if (_items.remove(id) != null) notifyListeners();
  }

  void vaciar() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
