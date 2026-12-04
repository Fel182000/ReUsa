import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_repository.dart';
import 'core_theme.dart';
import 'favoritos_provider.dart';
import 'producto_card.dart';
import 'producto_model.dart';
import 'producto_repository.dart';

/// Pantalla principal: catalogo con busqueda por nombre y filtro por categoria.
class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final ProductoRepository _repo = ProductoRepository();
  String _busqueda = '';
  String _categoria = 'Todas';

  // La "promesa" de los productos que vienen de Firestore
  late Future<List<Producto>> _futuroProductos;

  @override
  void initState() {
    super.initState();
    _futuroProductos = _repo.obtenerProductos();
  }

  // Pide (otra vez) los productos a Firestore
  void _cargar() {
    setState(() {
      _futuroProductos = _repo.obtenerProductos();
    });
  }

  List<Producto> _filtrar(List<Producto> todos) {
    return todos
        .where(
          (p) =>
              p.nombre.toLowerCase().contains(_busqueda.toLowerCase().trim()),
        )
        .where((p) => _categoria == 'Todas' || p.categoria == _categoria)
        .toList();
  }

  Widget _chipCategoria(String texto) {
    final seleccionado = _categoria == texto;
    return ChoiceChip(
      label: Text(texto),
      selected: seleccionado,
      showCheckmark: false,
      selectedColor: AppColors.primario,
      backgroundColor: Colors.white,
      side: const BorderSide(color: AppColors.primarioClaro),
      labelStyle: TextStyle(
        color: seleccionado ? Colors.white : AppColors.textoPrincipal,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => setState(() => _categoria = texto),
    );
  }

  // Abre el formulario y, al volver, refresca la lista para ver el nuevo
  Future<void> _abrirFormulario() async {
    await Navigator.pushNamed(context, '/nuevo');
    if (!mounted) return;
    _cargar();
  }

  // Cierra la sesion y regresa al login sin poder volver atras
  Future<void> _cerrarSesion() async {
    await AuthRepository().cerrarSesion();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final favoritos = context.watch<FavoritosProvider>().cantidad;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ReUsa Tolcayuca',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Consejos',
            icon: const Icon(Icons.eco_outlined),
            onPressed: () => Navigator.pushNamed(context, '/consejos'),
          ),
          Badge(
            isLabelVisible: favoritos > 0,
            label: Text('$favoritos'),
            child: IconButton(
              tooltip: 'Favoritos',
              icon: const Icon(Icons.favorite_border),
              onPressed: () => Navigator.pushNamed(context, '/favoritos'),
            ),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormulario,
        backgroundColor: AppColors.acento,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Publicar'),
      ),
      body: Column(
        children: [
          // Barra de busqueda
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: (valor) => setState(() => _busqueda = valor),
              decoration: const InputDecoration(
                hintText: 'Buscar artículo...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          // Filtros de categoria (scroll horizontal)
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categorias.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) =>
                  _chipCategoria(categorias[index]),
            ),
          ),
          // Resultados: cargando, error, vacio o la cuadricula
          Expanded(
            child: FutureBuilder<List<Producto>>(
              future: _futuroProductos,
              builder: (context, snapshot) {
                // 1) Todavia no llegan los datos: ruedita de carga
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // 2) Algo fallo (sin internet, permisos...): mensaje + Reintentar
                if (snapshot.hasError) {
                  return _mensajeError();
                }

                final todos = snapshot.data ?? [];

                // 3) No hay ningun producto publicado
                if (todos.isEmpty) {
                  return _mensajeVacio(
                    Icons.inventory_2_outlined,
                    'Aún no hay artículos publicados',
                    'Toca "Publicar" para subir el primero.',
                  );
                }

                // 4) Hay productos, pero ninguno coincide con la busqueda
                final productos = _filtrar(todos);
                if (productos.isEmpty) {
                  return _mensajeVacio(
                    Icons.search_off,
                    'No se encontraron artículos',
                    'Prueba con otra palabra o categoría.',
                  );
                }

                return _cuadricula(productos);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _cuadricula(List<Producto> productos) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.7,
      ),
      itemCount: productos.length,
      itemBuilder: (context, index) {
        final producto = productos[index];
        return ProductoCard(
          producto: producto,
          onTap: () async {
            // Se manda el producto como argumento de la ruta
            await Navigator.pushNamed(
              context,
              '/detalle',
              arguments: producto,
            );
            // Al volver se recarga por si se edito o elimino
            if (!mounted) return;
            _cargar();
          },
        );
      },
    );
  }

  Widget _mensajeError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 72, color: Colors.redAccent),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'No se pudieron cargar los artículos',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Revisa tu conexión a internet e intenta de nuevo.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: _cargar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mensajeVacio(IconData icono, String titulo, String detalle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 72, color: AppColors.primarioClaro),
            const SizedBox(height: AppSpacing.md),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(detalle, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
