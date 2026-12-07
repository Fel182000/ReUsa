import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'producto_model.dart';

/// Arma el texto que se envia al compartir un articulo.
String textoParaCompartir(Producto producto) {
  return 'Mira este artículo en ReUsa Tolcayuca:\n'
      '${producto.nombre} - ${producto.precioTexto}\n'
      '${producto.categoria} · ${producto.estado}\n'
      'Zona: ${producto.zona}\n'
      'Contacto: ${producto.contacto}';
}

/// Abre el menu de compartir del telefono (WhatsApp, mensajes, etc.).
/// Si el dispositivo no puede abrirlo, copia el texto al portapapeles
/// para que el usuario lo pegue donde quiera.
Future<void> compartirArticulo(BuildContext context, Producto producto) async {
  // Se guarda antes del await para no usar el context despues de esperar
  final messenger = ScaffoldMessenger.of(context);
  final texto = textoParaCompartir(producto);

  try {
    await SharePlus.instance.share(
      ShareParams(text: texto, subject: producto.nombre),
    );
  } catch (e) {
    debugPrint('Error al compartir: $e');
    await Clipboard.setData(ClipboardData(text: texto));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo abrir el menú de compartir. '
            'El texto se copió al portapapeles.',
          ),
        ),
      );
  }
}
