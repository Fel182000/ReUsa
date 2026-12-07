import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'carrito_provider.dart';

/// Icono del carrito con un numerito que dice cuantos articulos hay.
/// Se pone en la AppBar y abre la pantalla del carrito.
class CarritoBadge extends StatelessWidget {
  const CarritoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final cantidad = context.watch<CarritoProvider>().cantidad;

    return Badge(
      isLabelVisible: cantidad > 0,
      label: Text('$cantidad'),
      child: IconButton(
        tooltip: 'Carrito',
        icon: const Icon(Icons.shopping_cart_outlined),
        onPressed: () => Navigator.pushNamed(context, '/carrito'),
      ),
    );
  }
}
