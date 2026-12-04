import 'package:flutter/material.dart';

class FavoritosProvider extends ChangeNotifier {
  final Set<String> _ids = {};

  int get cantidad => _ids.length;

  bool esFavorito(String id) => _ids.contains(id);

  void alternar(String id) {
    if (!_ids.remove(id)) {
      _ids.add(id);
    }
    notifyListeners();
  }
}
