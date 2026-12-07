import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reusa/carrito_badge.dart';
import 'package:reusa/carrito_provider.dart';
import 'package:reusa/compartir_articulo.dart';
import 'package:reusa/custom_button.dart';
import 'package:reusa/favoritos_provider.dart';
import 'package:reusa/favoritos_repository.dart';
import 'package:reusa/filtros_catalogo.dart';
import 'package:reusa/producto_model.dart';

/// Crea un producto de prueba (los ids de Firestore son texto).
Producto _producto({
  String id = 'p1',
  double precio = 250,
  String estado = 'Usado',
}) {
  return Producto(
    id: id,
    ownerId: 'u1',
    nombre: 'Silla de madera',
    precio: precio,
    categoria: 'Muebles',
    estado: estado,
    descripcion: 'Silla firme de madera maciza.',
    zona: 'Centro',
    contacto: '7791234503',
    rutaImagen: '',
  );
}

/// Repositorio falso: guarda los favoritos en un Set en lugar de Firestore
/// y puede simular que se cae el internet con [fallar].
class _FavoritosFalso implements FavoritosRepository {
  _FavoritosFalso([Set<String> iniciales = const {}])
    : guardados = {...iniciales};

  final Set<String> guardados;
  bool fallar = false;

  void _revisar() {
    if (fallar) throw Exception('sin conexión');
  }

  @override
  Future<Set<String>> obtenerIds() async {
    _revisar();
    return {...guardados};
  }

  @override
  Future<void> agregar(String productoId) async {
    _revisar();
    guardados.add(productoId);
  }

  @override
  Future<void> quitar(String productoId) async {
    _revisar();
    guardados.remove(productoId);
  }
}

void main() {
  group('FavoritosProvider sin repositorio (solo memoria)', () {
    test('agrega y quita favoritos', () async {
      final provider = FavoritosProvider();
      expect(provider.cantidad, 0);

      expect(await provider.alternar('a'), true);
      expect(provider.esFavorito('a'), true);
      expect(provider.cantidad, 1);

      expect(await provider.alternar('a'), true);
      expect(provider.esFavorito('a'), false);
      expect(provider.cantidad, 0);
    });
  });

  group('FavoritosProvider con repositorio (Firestore simulado)', () {
    test('guarda y quita en el repositorio', () async {
      final repo = _FavoritosFalso();
      final provider = FavoritosProvider(repositorio: repo);

      expect(await provider.alternar('a'), true);
      expect(repo.guardados, {'a'});

      expect(await provider.alternar('a'), true);
      expect(repo.guardados, isEmpty);
    });

    test('cargar trae los favoritos guardados del usuario', () async {
      final repo = _FavoritosFalso({'a', 'b'});
      final provider = FavoritosProvider(repositorio: repo);

      await provider.cargar();

      expect(provider.cantidad, 2);
      expect(provider.esFavorito('a'), true);
      expect(provider.cargando, false);
      expect(provider.errorAlCargar, false);
    });

    test('si falla cargar, marca el error y deja de cargar', () async {
      final repo = _FavoritosFalso()..fallar = true;
      final provider = FavoritosProvider(repositorio: repo);

      await provider.cargar();

      expect(provider.errorAlCargar, true);
      expect(provider.cargando, false);
    });

    test('si falla guardar, regresa al estado anterior', () async {
      final repo = _FavoritosFalso()..fallar = true;
      final provider = FavoritosProvider(repositorio: repo);

      expect(await provider.alternar('a'), false);
      expect(provider.esFavorito('a'), false);
      expect(provider.cantidad, 0);
    });

    test('si falla quitar, el favorito se conserva', () async {
      final repo = _FavoritosFalso({'a'});
      final provider = FavoritosProvider(repositorio: repo);
      await provider.cargar();

      repo.fallar = true;
      expect(await provider.alternar('a'), false);
      expect(provider.esFavorito('a'), true);
    });

    test('limpiar vacia la lista local sin tocar el repositorio', () async {
      final repo = _FavoritosFalso({'a'});
      final provider = FavoritosProvider(repositorio: repo);
      await provider.cargar();

      provider.limpiar();

      expect(provider.cantidad, 0);
      expect(repo.guardados, {'a'});
    });
  });

  group('CarritoProvider', () {
    test('agrega, no repite artículos y suma el total', () {
      final carrito = CarritoProvider();
      expect(carrito.estaVacio, true);

      expect(carrito.agregar(_producto(id: 'p1', precio: 250)), true);
      expect(carrito.agregar(_producto(id: 'p1', precio: 250)), false);
      expect(carrito.agregar(_producto(id: 'p2', precio: 400)), true);

      expect(carrito.cantidad, 2);
      expect(carrito.total, 650);
      expect(carrito.contiene('p1'), true);
    });

    test('quita un artículo y vacía el carrito', () {
      final carrito = CarritoProvider();
      carrito.agregar(_producto(id: 'p1', precio: 100));
      carrito.agregar(_producto(id: 'p2', precio: 200));

      carrito.quitar('p1');
      expect(carrito.cantidad, 1);
      expect(carrito.total, 200);
      expect(carrito.contiene('p1'), false);

      carrito.vaciar();
      expect(carrito.estaVacio, true);
      expect(carrito.total, 0);
    });
  });

  group('FiltrosCatalogo', () {
    test('sin filtros deja pasar todos los productos', () {
      const filtros = FiltrosCatalogo();
      expect(filtros.activo, false);
      expect(filtros.aplica(_producto()), true);
    });

    test('filtra por rango de precio', () {
      const filtros = FiltrosCatalogo(precioMin: 100, precioMax: 300);
      expect(filtros.activo, true);
      expect(filtros.aplica(_producto(precio: 250)), true);
      expect(filtros.aplica(_producto(precio: 50)), false);
      expect(filtros.aplica(_producto(precio: 400)), false);
    });

    test('filtra por estado', () {
      const filtros = FiltrosCatalogo(estado: 'Como nuevo');
      expect(filtros.aplica(_producto(estado: 'Como nuevo')), true);
      expect(filtros.aplica(_producto(estado: 'Usado')), false);
    });

    test('calcula el precio máximo del control deslizante', () {
      expect(calcularPrecioTope([]), 500);
      expect(calcularPrecioTope([_producto(precio: 400)]), 400);
      expect(calcularPrecioTope([_producto(precio: 451)]), 500);
      expect(calcularPrecioTope([_producto(precio: 30)]), 100);
    });
  });

  test('textoParaCompartir incluye nombre, precio, zona y contacto', () {
    final texto = textoParaCompartir(_producto());

    expect(texto, contains('Silla de madera'));
    expect(texto, contains('\$250.00'));
    expect(texto, contains('Centro'));
    expect(texto, contains('7791234503'));
  });

  testWidgets('CarritoBadge muestra cuántos artículos hay', (tester) async {
    final carrito = CarritoProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: carrito,
        child: const MaterialApp(home: Scaffold(body: CarritoBadge())),
      ),
    );
    expect(find.text('1'), findsNothing);

    carrito.agregar(_producto());
    await tester.pump();

    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('CustomButton responde al toque', (tester) async {
    var toques = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomButton(
            texto: 'Guardar',
            icono: Icons.favorite,
            onPressed: () => toques++,
          ),
        ),
      ),
    );

    expect(find.text('Guardar'), findsOneWidget);

    await tester.tap(find.text('Guardar'));
    expect(toques, 1);
  });
}
