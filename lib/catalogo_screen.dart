import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_repository.dart';
import 'carrito_badge.dart';
import 'carrito_provider.dart';
import 'core_theme.dart';
import 'favoritos_provider.dart';
import 'filtros_catalogo.dart';
import 'producto_card.dart';
import 'producto_model.dart';
import 'producto_repository.dart';

/// Pantalla principal: catalogo con busqueda por nombre y filtros por
/// categoria, precio y estado.
class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final ProductoRepository _repo = ProductoRepository();
  String _busqueda = '';
  String _categoria = 'Todas';

  // Filtros de precio y estado (hoja que se abre con el boton de filtros)
  FiltrosCatalogo _filtros = const FiltrosCatalogo();
  double _precioTope = 500; // maximo del control deslizante de precio

  // La "promesa" de los productos que vienen de Firestore
  late Future<List<Producto>> _futuroProductos;

  @override
  void initState() {
    super.initState();
    _futuroProductos = _cargarProductos();
    // Los favoritos del usuario se piden a Firestore al entrar al catalogo.
    // Se hace despues del primer dibujado para no avisar a los widgets
    // mientras se estan construyendo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FavoritosProvider>().cargar();
    });
  }

  // Descarga los productos y calcula el precio maximo para el filtro
  Future<List<Producto>> _cargarProductos() async {
    final lista = await _repo.obtenerProductos();
    _precioTope = calcularPrecioTope(lista);
    return lista;
  }

  // Pide (otra vez) los productos a Firestore
  void _cargar() {
    setState(() {
      _futuroProductos = _cargarProductos();
    });
  }

  List<Producto> _filtrar(List<Producto> todos) {
    return todos
        .where(
          (p) =>
              p.nombre.toLowerCase().contains(_busqueda.toLowerCase().trim()),
        )
        .where((p) => _categoria == 'Todas' || p.categoria == _categoria)
        .where(_filtros.aplica)
        .toList();
  }

  // Abre la hoja de filtros y guarda lo que el usuario elija
  Future<void> _abrirFiltros() async {
    final nuevos = await mostrarFiltrosCatalogo(
      context,
      filtros: _filtros,
      precioTope: _precioTope,
    );
    if (nuevos == null || !mounted) return;
    setState(() => _filtros = nuevos);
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
    // Lo de este usuario no debe verlo quien entre despues
    context.read<FavoritosProvider>().limpiar();
    context.read<CarritoProvider>().vaciar();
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
          const CarritoBadge(),
          Badge(
            isLabelVisible: favoritos > 0,
            label: Text('$favoritos'),
            child: IconButton(
              tooltip: 'Favoritos',
              icon: const Icon(Icons.favorite_border),
              onPressed: () => Navigator.pushNamed(context, '/favoritos'),
            ),
          ),
          // "Consejos" y "Cerrar sesión" pasaron a este menú para que
          // la barra no quede saturada con el carrito
          PopupMenuButton<String>(
            tooltip: 'Más opciones',
            onSelected: (opcion) {
              if (opcion == 'consejos') {
                Navigator.pushNamed(context, '/consejos');
              } else if (opcion == 'salir') {
                _cerrarSesion();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'consejos',
                child: Row(
                  children: [
                    Icon(Icons.eco_outlined),
                    SizedBox(width: AppSpacing.sm),
                    Text('Consejos de reciclaje'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'salir',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: AppSpacing.sm),
                    Text('Cerrar sesión'),
                  ],
                ),
              ),
            ],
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
          // Barra de busqueda + boton de filtros (precio y estado)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (valor) => setState(() => _busqueda = valor),
                    decoration: const InputDecoration(
                      hintText: 'Buscar artículo...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                // El puntito avisa que hay filtros puestos
                Badge(
                  isLabelVisible: _filtros.activo,
                  child: IconButton.filledTonal(
                    tooltip: 'Filtrar por precio y estado',
                    icon: const Icon(Icons.tune),
                    onPressed: _abrirFiltros,
                  ),
                ),
              ],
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
                    'Prueba con otra palabra, categoría o filtro.',
                    accion: _filtros.activo
                        ? TextButton.icon(
                            onPressed: () => setState(
                              () => _filtros = const FiltrosCatalogo(),
                            ),
                            icon: const Icon(Icons.filter_alt_off_outlined),
                            label: const Text('Quitar filtros'),
                          )
                        : null,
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

  Widget _mensajeVacio(
    IconData icono,
    String titulo,
    String detalle, {
    Widget? accion,
  }) {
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
            if (accion != null) ...[
              const SizedBox(height: AppSpacing.md),
              accion,
            ],
          ],
        ),
      ),
    );
  }
}
