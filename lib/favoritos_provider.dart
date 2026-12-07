import 'package:flutter/material.dart';

import 'favoritos_repository.dart';

/// Estado compartido de los favoritos.
///
/// Si recibe un [FavoritosRepository], los favoritos se guardan por usuario
/// en Firestore y sobreviven al cerrar la app. Sin repositorio solo viven en
/// memoria (asi se usa en las pruebas).
class FavoritosProvider extends ChangeNotifier {
  FavoritosProvider({FavoritosRepository? repositorio})
    : _repositorio = repositorio;

  final FavoritosRepository? _repositorio;
  final Set<String> _ids = {};

  bool _cargando = false;
  bool _errorAlCargar = false;

  int get cantidad => _ids.length;

  /// true mientras se descargan los favoritos de Firestore.
  bool get cargando => _cargando;

  /// true si la ultima descarga fallo (sin internet, permisos...).
  bool get errorAlCargar => _errorAlCargar;

  bool esFavorito(String id) => _ids.contains(id);

  /// Trae de Firestore los favoritos del usuario con sesion iniciada.
  Future<void> cargar() async {
    final repositorio = _repositorio;
    if (repositorio == null) return;

    _cargando = true;
    _errorAlCargar = false;
    notifyListeners();

    try {
      final ids = await repositorio.obtenerIds();
      _ids
        ..clear()
        ..addAll(ids);
    } catch (e) {
      debugPrint('Error al cargar los favoritos: $e');
      _errorAlCargar = true;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  /// Marca o desmarca un favorito.
  ///
  /// Primero cambia en pantalla (se siente inmediato) y despues guarda en
  /// Firestore. Si guardar falla, regresa todo a como estaba y devuelve false
  /// para que la pantalla avise al usuario.
  Future<bool> alternar(String id) async {
    final eraFavorito = _ids.contains(id);
    if (eraFavorito) {
      _ids.remove(id);
    } else {
      _ids.add(id);
    }
    notifyListeners();

    final repositorio = _repositorio;
    if (repositorio == null) return true; // solo memoria

    try {
      if (eraFavorito) {
        await repositorio.quitar(id);
      } else {
        await repositorio.agregar(id);
      }
      return true;
    } catch (e) {
      debugPrint('Error al guardar el favorito: $e');
      // Se deshace el cambio para que la pantalla no mienta
      if (eraFavorito) {
        _ids.add(id);
      } else {
        _ids.remove(id);
      }
      notifyListeners();
      return false;
    }
  }

  /// Vacia la lista local (se usa al cerrar sesion).
  /// No borra nada de Firestore: los favoritos siguen guardados.
  void limpiar() {
    _ids.clear();
    _errorAlCargar = false;
    notifyListeners();
  }
}
