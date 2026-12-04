import 'package:flutter/material.dart';

class Producto {
  // En Firestore cada documento tiene un id de texto (ej. "aB3xK9pQ"),
  // por eso ya no es int.
  final String id;
  // uid del usuario que publico el producto (sirve para saber quien
  // puede editarlo o eliminarlo).
  final String ownerId;
  final String nombre;
  final double precio;
  final String categoria;
  final String estado;
  final String descripcion;
  final String zona;
  final String contacto;
  final String rutaImagen;

  const Producto({
    required this.id,
    required this.ownerId,
    required this.nombre,
    required this.precio,
    required this.categoria,
    required this.estado,
    required this.descripcion,
    required this.zona,
    required this.contacto,
    required this.rutaImagen,
  });

  String get precioTexto => '\$${precio.toStringAsFixed(2)}';

  /// Convierte el producto en un Map para guardarlo en Firestore.
  /// El id NO va adentro: es el nombre del documento.
  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'nombre': nombre,
      'precio': precio,
      'categoria': categoria,
      'estado': estado,
      'descripcion': descripcion,
      'zona': zona,
      'contacto': contacto,
      'rutaImagen': rutaImagen,
    };
  }

  /// Crea un producto a partir de un documento de Firestore.
  /// Si falta algun campo se usa un valor por defecto para que la app no truene.
  factory Producto.fromMap(String id, Map<String, dynamic> map) {
    return Producto(
      id: id,
      ownerId: map['ownerId'] as String? ?? '',
      nombre: map['nombre'] as String? ?? '',
      // Firestore puede regresar 180 (int) o 180.5 (double); num acepta ambos
      precio: (map['precio'] as num?)?.toDouble() ?? 0,
      categoria: map['categoria'] as String? ?? '',
      estado: map['estado'] as String? ?? '',
      descripcion: map['descripcion'] as String? ?? '',
      zona: map['zona'] as String? ?? '',
      contacto: map['contacto'] as String? ?? '',
      rutaImagen: map['rutaImagen'] as String? ?? '',
    );
  }
}

const List<String> categorias = [
  'Todas',
  'Ropa',
  'Muebles',
  'Decoración',
  'Hogar',
];

const List<String> estados = ['Como nuevo', 'Buen estado', 'Usado'];

IconData iconoDeCategoria(String categoria) {
  switch (categoria) {
    case 'Ropa':
      return Icons.checkroom;
    case 'Muebles':
      return Icons.chair_alt;
    case 'Decoración':
      return Icons.palette_outlined;
    case 'Hogar':
      return Icons.kitchen_outlined;
    default:
      return Icons.recycling;
  }
}
