import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'articulo_image.dart';
import 'core_theme.dart';
import 'custom_button.dart';
import 'favoritos_provider.dart';
import 'producto_model.dart';
import 'producto_repository.dart';

/// Lista los articulos marcados como favoritos por el usuario.
/// Los ids de favoritos vienen de Firestore (por usuario) y los datos de
/// cada articulo, de la coleccion de productos.
class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key});

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  // Los productos se piden a Firestore una vez al abrir la pantalla
  late Future<List<Producto>> _futuroProductos;

  @override
  void initState() {
    super.initState();
    _futuroProductos = ProductoRepository().obtenerProductos();
  }

  // Vuelve a pedir los productos (boton Reintentar)
  void _recargarProductos() {
    setState(() {
      _futuroProductos = ProductoRepository().obtenerProductos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final favoritos = context.watch<FavoritosProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mis favoritos')),
      body: _cuerpo(context, favoritos),
    );
  }

  Widget _cuerpo(BuildContext context, FavoritosProvider favoritos) {
    // 1) Todavia se estan descargando los favoritos del usuario
    if (favoritos.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2) No se pudieron descargar los favoritos
    if (favoritos.errorAlCargar) {
      return _error(
        'No se pudieron cargar tus favoritos',
        () => context.read<FavoritosProvider>().cargar(),
      );
    }

    // 3) Ya hay ids de favoritos: se buscan los productos correspondientes
    return FutureBuilder<List<Producto>>(
      future: _futuroProductos,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _error(
            'No se pudieron cargar los artículos',
            _recargarProductos,
          );
        }

        final productos = (snapshot.data ?? [])
            .where((p) => favoritos.esFavorito(p.id))
            .toList();

        if (productos.isEmpty) return _vacio(context);

        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: productos.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) => _item(context, productos[index]),
        );
      },
    );
  }

  Widget _item(BuildContext context, Producto producto) {
    return Card(
      color: AppColors.tarjeta,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppSpacing.sm),
        onTap: () =>
            Navigator.pushNamed(context, '/detalle', arguments: producto),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 56,
            height: 56,
            child: ArticuloImage(
              ruta: producto.rutaImagen,
              categoria: producto.categoria,
              tamanoIcono: 24,
            ),
          ),
        ),
        title: Text(
          producto.nombre,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('${producto.estado} · ${producto.zona}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              producto.precioTexto,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.acento,
              ),
            ),
            IconButton(
              tooltip: 'Quitar de favoritos',
              icon: const Icon(Icons.favorite, color: Colors.red),
              onPressed: () => _quitarFavorito(context, producto),
            ),
          ],
        ),
      ),
    );
  }

  // Quita el favorito; si no se pudo guardar, el provider lo deshace
  // y aqui se le avisa al usuario.
  Future<void> _quitarFavorito(BuildContext context, Producto producto) async {
    final guardado = await context.read<FavoritosProvider>().alternar(
      producto.id,
    );
    if (guardado || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('No se pudo quitar el favorito. Revisa tu conexión.'),
        ),
      );
  }

  Widget _error(String mensaje, VoidCallback alReintentar) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 72, color: Colors.redAccent),
            const SizedBox(height: AppSpacing.md),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Revisa tu conexión a internet e intenta de nuevo.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: alReintentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _vacio(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.favorite_border,
              size: 72,
              color: AppColors.primarioClaro,
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Aún no tienes favoritos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Toca el corazón de un artículo para guardarlo aquí.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            CustomButton(
              texto: 'Ver catálogo',
              icono: Icons.storefront_outlined,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
