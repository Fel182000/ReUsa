import 'package:firebase_auth/firebase_auth.dart';

/// Error de autenticacion con un mensaje ya listo para mostrar al usuario.
class AuthError implements Exception {
  final String mensaje;

  const AuthError(this.mensaje);

  @override
  String toString() => mensaje;
}

/// Registrar, iniciar y cerrar sesion con Firebase Auth.
class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Emite el usuario cuando hay sesion y null cuando no la hay.
  Stream<User?> get cambiosSesion => _auth.authStateChanges();

  User? get usuarioActual => _auth.currentUser;

  Future<void> registrar({
    required String correo,
    required String contrasena,
  }) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: correo.trim(),
        password: contrasena,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthError(_traducir(e.code));
    }
  }

  Future<void> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: correo.trim(),
        password: contrasena,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthError(_traducir(e.code));
    }
  }

  Future<void> cerrarSesion() => _auth.signOut();

  // Convierte el codigo de Firebase en un mensaje en espanol
  String _traducir(String codigo) {
    switch (codigo) {
      case 'invalid-email':
        return 'El correo no es válido';
      case 'user-disabled':
        return 'Esta cuenta está deshabilitada';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos';
      case 'email-already-in-use':
        return 'Ya existe una cuenta con ese correo';
      case 'weak-password':
        return 'La contraseña es muy débil (mínimo 6 caracteres)';
      case 'operation-not-allowed':
        return 'El inicio de sesión con correo no está habilitado';
      case 'network-request-failed':
        return 'Sin conexión. Revisa tu internet';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta más tarde';
      default:
        return 'Ocurrió un error. Intenta de nuevo';
    }
  }
}