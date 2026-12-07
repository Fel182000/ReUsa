import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Guarda los favoritos de cada usuario en Firestore.
///
/// Estructura: usuarios/{uid}/favoritos/{idDelProducto}
/// Cada usuario tiene su propia "carpeta" de favoritos, asi que lo que
/// marca uno no lo ve ninguno de los demas.
class FavoritosRepository {
  FavoritosRepository({FirebaseFirestore? db, FirebaseAuth? auth})
    : _db = db ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  // Coleccion de favoritos del usuario que tiene la sesion abierta
  CollectionReference<Map<String, dynamic>> _coleccion() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('No hay una sesión iniciada');
    }
    return _db.collection('usuarios').doc(uid).collection('favoritos');
  }

  /// Regresa los ids de los productos marcados como favoritos.
  Future<Set<String>> obtenerIds() async {
    final resultado = await _coleccion().get();
    return resultado.docs.map((doc) => doc.id).toSet();
  }

  /// Marca un producto como favorito. El documento se llama igual que el
  /// id del producto, asi no se puede guardar dos veces el mismo.
  Future<void> agregar(String productoId) async {
    await _coleccion().doc(productoId).set({
      'productoId': productoId,
      'fecha': FieldValue.serverTimestamp(),
    });
  }

  /// Quita un producto de favoritos.
  Future<void> quitar(String productoId) async {
    await _coleccion().doc(productoId).delete();
  }
}
