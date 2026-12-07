import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'articulo_image.dart';
import 'auth_repository.dart';
import 'carrito_badge.dart';
import 'carrito_provider.dart';
import 'compartir_articulo.dart';
import 'core_theme.dart';
import 'custom_button.dart';
import 'favoritos_provider.dart';
import 'producto_model.dart';
import 'producto_repository.dart';

class DetalleProductoScreen extends StatelessWidget {
  const DetalleProductoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final producto = ModalRoute.of(context)!.settings.arguments as Producto;
    final esFavorito = context.watch<FavoritosProvider>().esFavorito(
      producto.id,
    );
    final enCarrito = context.watch<CarritoProvider>().contiene(producto.id);
    // Solo el dueño (ownerId igual al uid de la sesion) puede editar/eliminar
    final uid = AuthRepository().usuarioActual?.uid;
    final esDueno = uid != null && uid == producto.ownerId;

    return Scaffold(
      appBar: AppBar(
        title: Text(producto.nombre),
        actions: [
          const CarritoBadge(),
          IconButton(
            tooltip: 'Compartir',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => compartirArticulo(context, producto),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: ArticuloImage(
                    ruta: producto.rutaImagen,
                    categoria: producto.categoria,
                    width: 220,
                    height: 220,
                    tamanoIcono: 72,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                producto.nombre,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                producto.precioTexto,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.acento,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.sm,
                children: [
                  Chip(label: Text(producto.categoria)),
                  Chip(label: Text(producto.estado)),
                  Chip(
                    avatar: const Icon(Icons.place_outlined, size: 18),
                    label: Text(producto.zona),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                producto.descripcion,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textoPrincipal,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.contact_phone_outlined,
                    size: 18,
                    color: AppColors.primario,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    producto.contacto,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primario,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              CustomButton(
                onPressed: () => _alternarFavorito(context, producto, esFavorito),
                icono: esFavorito ? Icons.favorite : Icons.favorite_border,
                texto: esFavorito ? 'En favoritos' : 'Guardar en favoritos',
              ),
              // El dueño no puede comprar su propio artículo
              if (!esDueno) ...[
                const SizedBox(height: AppSpacing.sm),
                CustomButton(
                  secundario: enCarrito,
                  onPressed: () =>
                      _alternarCarrito(context, producto, enCarrito),
                  icono: enCarrito
                      ? Icons.remove_shopping_cart_outlined
                      : Icons.add_shopping_cart,
                  texto: enCarrito ? 'Quitar del carrito' : 'Agregar al carrito',
                ),
              ],
              // Botones solo para el dueño del producto
              if (esDueno) ...[
                const SizedBox(height: AppSpacing.sm),
                CustomButton(
                  secundario: true,
                  onPressed: () => _editar(context, producto),
                  icono: Icons.edit_outlined,
                  texto: 'Editar',
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                  onPressed: () => _confirmarEliminar(context, producto),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Eliminar'),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              CustomButton(
                secundario: true,
                onPressed: () => Navigator.pop(context),
                icono: Icons.arrow_back,
                texto: 'Volver al catálogo',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Marca o desmarca el favorito. Si no se pudo guardar en Firestore,
  // el provider lo deshace y aqui se le avisa al usuario.
  Future<void> _alternarFavorito(
    BuildContext context,
    Producto producto,
    bool eraFavorito,
  ) async {
    final guardado = await context.read<FavoritosProvider>().alternar(
      producto.id,
    );
    if (!context.mounted) return;
    if (!guardado) {
      _aviso(context, 'No se pudo actualizar tus favoritos. Revisa tu conexión.');
      return;
    }
    _aviso(
      context,
      eraFavorito
          ? '${producto.nombre} quitado de favoritos'
          : '${producto.nombre} guardado en favoritos',
    );
  }

  // Agrega o quita el articulo del carrito
  void _alternarCarrito(
    BuildContext context,
    Producto producto,
    bool enCarrito,
  ) {
    final carrito = context.read<CarritoProvider>();
    if (enCarrito) {
      carrito.quitar(producto.id);
      _aviso(context, '${producto.nombre} quitado del carrito');
    } else {
      carrito.agregar(producto);
      _aviso(context, '${producto.nombre} agregado al carrito');
    }
  }

  // Abre el formulario con el producto para editarlo.
  // Si se guardo, regresa al catalogo (que se recarga solo).
  Future<void> _editar(BuildContext context, Producto producto) async {
    final guardo = await Navigator.pushNamed(
      context,
      '/nuevo',
      arguments: producto,
    );
    if (guardo == true && context.mounted) {
      Navigator.pop(context);
    }
  }

  // Pregunta "¿Seguro?" y, si dice que si, borra el producto
  Future<void> _confirmarEliminar(
    BuildContext context,
    Producto producto,
  ) async {
    final confirmo = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar artículo'),
        content: Text(
          '¿Seguro que quieres eliminar "${producto.nombre}"? '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    // Si cerro el dialogo o le dio Cancelar, no se hace nada
    if (confirmo != true || !context.mounted) return;

    try {
      await ProductoRepository().eliminar(producto.id);
    } catch (e) {
      if (!context.mounted) return;
      _aviso(context, 'No se pudo eliminar. Intenta de nuevo.');
      return;
    }

    if (!context.mounted) return;
    // Si estaba en favoritos, tambien se quita de ahi
    final favoritos = context.read<FavoritosProvider>();
    if (favoritos.esFavorito(producto.id)) {
      favoritos.alternar(producto.id);
    }
    // Y del carrito, si estaba ahi
    context.read<CarritoProvider>().quitar(producto.id);
    _aviso(context, '${producto.nombre} eliminado');
    Navigator.pop(context); // regresa al catalogo
  }

  void _aviso(BuildContext context, String mensaje) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(mensaje)));
  }
}