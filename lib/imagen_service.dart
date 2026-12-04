import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Sube fotos a Cloudinary (gratis) en lugar de Firebase Storage,
/// porque Storage pide el plan Blaze (de pago).
///
/// ⚠️ Cambia estos dos valores por los de TU cuenta de Cloudinary.
class ImagenService {
  static const String _cloudName = 'bszyhpf1';
  static const String _uploadPreset = 'tmkgd943';

  /// Sube los bytes de la foto y regresa la URL publica (https://...).
  Future<String> subirImagen(Uint8List bytes, String nombreArchivo) async {
    final url = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
    );

    final peticion = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = _uploadPreset
      ..fields['folder'] = 'reusa'
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: nombreArchivo),
      );

    final respuesta = await peticion.send();
    final cuerpo = await respuesta.stream.bytesToString();

    if (respuesta.statusCode != 200) {
      throw Exception('Cloudinary respondio ${respuesta.statusCode}: $cuerpo');
    }

    final datos = jsonDecode(cuerpo) as Map<String, dynamic>;
    return datos['secure_url'] as String;
  }
}
