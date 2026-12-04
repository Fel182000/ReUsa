import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'producto_model.dart';

/// Lee y escribe los productos en la coleccion "productos" de Firestore.
/// Antes usaba una lista static en memoria que se borraba al cerrar la app.
class ProductoRepository {
  // Referencia a la coleccion "productos" (es como una tabla)
  final CollectionReference<Map<String, dynamic>> _coleccion =
      FirebaseFirestore.instance.collection('productos');

  // Los 8 productos de ejemplo. Se suben a Firestore UNA sola vez
  // (cuando la coleccion esta vacia). Sus ids son "inicial_1", "inicial_2"...
  static const List<Producto> _productosIniciales = [
    Producto(
      id: 'inicial_1',
      ownerId: '',
      nombre: 'Chamarra de mezclilla',
      precio: 180,
      categoria: 'Ropa',
      estado: 'Buen estado',
      descripcion:
          'Chamarra unisex talla M, sin roturas y con todos sus botones.',
      zona: 'Centro',
      contacto: '7791234501',
      rutaImagen: 'img/productos/chamarra.jpg',
    ),
    Producto(
      id: 'inicial_2',
      ownerId: '',
      nombre: 'Vestido floral',
      precio: 120,
      categoria: 'Ropa',
      estado: 'Como nuevo',
      descripcion: 'Vestido talla CH usado un par de veces. Tela ligera.',
      zona: 'San Antonio',
      contacto: '7791234502',
      rutaImagen: 'img/productos/vestido.jpg',
    ),
    Producto(
      id: 'inicial_3',
      ownerId: '',
      nombre: 'Silla de madera',
      precio: 250,
      categoria: 'Muebles',
      estado: 'Usado',
      descripcion:
          'Silla firme de madera maciza. Ideal para restaurar o barnizar.',
      zona: 'Centro',
      contacto: '7791234503',
      rutaImagen: 'img/productos/silla.jpg',
    ),
    Producto(
      id: 'inicial_4',
      ownerId: '',
      nombre: 'Mesa de centro',
      precio: 400,
      categoria: 'Muebles',
      estado: 'Buen estado',
      descripcion:
          'Mesa de centro de 90 x 50 cm con un pequeño detalle en una esquina.',
      zona: 'La Loma',
      contacto: '7791234504',
      rutaImagen: 'img/productos/mesa.jpg',
    ),
    Producto(
      id: 'inicial_5',
      ownerId: '',
      nombre: 'Espejo con marco',
      precio: 150,
      categoria: 'Decoración',
      estado: 'Como nuevo',
      descripcion: 'Espejo redondo con marco dorado, listo para colgar.',
      zona: 'Centro',
      contacto: '7791234505',
      rutaImagen: 'img/productos/espejo.jpg',
    ),
    Producto(
      id: 'inicial_6',
      ownerId: '',
      nombre: 'Maceta de barro',
      precio: 60,
      categoria: 'Decoración',
      estado: 'Usado',
      descripcion: 'Maceta grande de barro, perfecta para plantas de exterior.',
      zona: 'San Antonio',
      contacto: '7791234506',
      rutaImagen: 'img/productos/maceta.jpg',
    ),
    Producto(
      id: 'inicial_7',
      ownerId: '',
      nombre: 'Juego de vasos',
      precio: 90,
      categoria: 'Hogar',
      estado: 'Buen estado',
      descripcion: 'Seis vasos de vidrio sin despostillar.',
      zona: 'La Loma',
      contacto: '7791234507',
      rutaImagen: 'img/productos/vasos.jpg',
    ),
    Producto(
      id: 'inicial_8',
      ownerId: '',
      nombre: 'Licuadora',
      precio: 200,
      categoria: 'Hogar',
      estado: 'Usado',
      descripcion: 'Licuadora de 10 velocidades que funciona correctamente.',
      zona: 'Centro',
      contacto: '7791234508',
      rutaImagen: 'img/productos/licuadora.jpg',
    ),
  ];

  /// Obtiene todos los productos. Si la coleccion esta vacia,
  /// primero sube los 8 productos iniciales.
  Future<List<Producto>> obtenerProductos() async {
    var resultado = await _coleccion.get();

    if (resultado.docs.isEmpty) {
      await _subirProductosIniciales();
      resultado = await _coleccion.get();
    }

    return resultado.docs
        .map((doc) => Producto.fromMap(doc.id, doc.data()))
        .toList();
  }

  /// Guarda un producto nuevo. Firestore inventa el id solito.
  Future<void> crear(Producto producto) async {
    await _coleccion.add(producto.toMap());
  }

  /// Cambia los datos de un producto que ya existe (se busca por su id).
  Future<void> actualizar(Producto producto) async {
    await _coleccion.doc(producto.id).update(producto.toMap());
  }

  /// Borra un producto por su id.
  Future<void> eliminar(String id) async {
    await _coleccion.doc(id).delete();
  }

  // Sube los 8 productos de ejemplo de un jalon (batch = todos o ninguno).
  // El dueño es el usuario que tenga la sesion abierta en ese momento,
  // asi las reglas de seguridad lo permiten y ese usuario puede editarlos.
  Future<void> _subirProductosIniciales() async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final lote = FirebaseFirestore.instance.batch();

    for (final p in _productosIniciales) {
      final datos = p.toMap();
      datos['ownerId'] = uid;
      lote.set(_coleccion.doc(p.id), datos);
    }

    await lote.commit();
  }
}
