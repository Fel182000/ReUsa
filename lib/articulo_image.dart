import 'package:flutter/material.dart';

import 'core_theme.dart';
import 'producto_model.dart';

/// Muestra la foto de un articulo.
/// - Si la ruta es una URL (http...), la descarga de internet (Cloudinary)
///   con una ruedita mientras carga.
/// - Si es una ruta local (img/productos/...), la toma de los assets.
/// - Si esta vacia o falla, muestra el icono de la categoria como respaldo.
class ArticuloImage extends StatelessWidget {
  final String ruta;
  final String categoria;
  final double? width;
  final double? height;
  final double tamanoIcono;

  const ArticuloImage({
    super.key,
    required this.ruta,
    required this.categoria,
    this.width,
    this.height,
    this.tamanoIcono = 48,
  });

  @override
  Widget build(BuildContext context) {
    if (ruta.isEmpty) return _respaldo();

    if (ruta.startsWith('http')) {
      return Image.network(
        ruta,
        width: width,
        height: height,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        // Mientras se descarga: ruedita
        loadingBuilder: (context, child, progreso) {
          if (progreso == null) return child; // ya termino
          return SizedBox(
            width: width,
            height: height,
            child: const ColoredBox(
              color: AppColors.primarioClaro,
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        },
        // Si falla (sin internet, URL rota): icono de respaldo
        errorBuilder: (context, error, stackTrace) => _respaldo(),
      );
    }

    return Image.asset(
      ruta,
      width: width,
      height: height,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) => _respaldo(),
    );
  }

  Widget _respaldo() {
    return SizedBox(
      width: width,
      height: height,
      child: ColoredBox(
        color: AppColors.primarioClaro,
        child: Center(
          child: Icon(
            iconoDeCategoria(categoria),
            size: tamanoIcono,
            color: AppColors.primario,
          ),
        ),
      ),
    );
  }
}
