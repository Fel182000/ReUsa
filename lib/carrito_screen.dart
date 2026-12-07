import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'articulo_image.dart';
import 'carrito_provider.dart';
import 'core_theme.dart';
import 'custom_button.dart';
import 'item_carrito.dart';

/// Carrito de compras: lista los articulos elegidos y muestra el total.
/// No cobra nada: el pago y la entrega se acuerdan con cada vendedor.
class CarritoScreen extends StatelessWidget {
  const CarritoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: la pantalla se actualiza sola al quitar un articulo
    final carrito = context.watch<CarritoProvider>();
    final items = carrito.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi carrito'),
        actions: [
          if (!carrito.estaVacio)
            IconButton(
              tooltip: 'Vaciar carrito',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () => _confirmarVaciar(context),
            ),
        ],
      ),
      body: carrito.estaVacio
          ? _vacio(context)
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) =>
                        _item(context, items[index]),
                  ),
                ),
                _resumen(context, carrito),
              ],
            ),
    );
  }

  Widget _item(BuildContext context, ItemCarrito item) {
    final producto = item.producto;

    return Card(
      color: AppColors.tarjeta,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppSpacing.sm),
        isThreeLine: true,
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
        // Se muestra el contacto para poder comunicarse con el vendedor
        subtitle: Text(
          '${producto.estado} · ${producto.zona}\n'
          'Contacto: ${producto.contacto}',
        ),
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
              tooltip: 'Quitar del carrito',
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () =>
                  context.read<CarritoProvider>().quitar(producto.id),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resumen(BuildContext context, CarritoProvider carrito) {
    final palabra = carrito.cantidad == 1 ? 'artículo' : 'artículos';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total (${carrito.cantidad} $palabra)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '\$${carrito.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primario,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'El pago y la entrega se acuerdan directamente con cada vendedor.',
              style: TextStyle(fontSize: 13, color: AppColors.textoSecundario),
            ),
            const SizedBox(height: AppSpacing.md),
            CustomButton(
              secundario: true,
              texto: 'Seguir viendo artículos',
              icono: Icons.storefront_outlined,
              onPressed: () => Navigator.pop(context),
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
              Icons.shopping_cart_outlined,
              size: 72,
              color: AppColors.primarioClaro,
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Tu carrito está vacío',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Agrega artículos desde su pantalla de detalle.',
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

  // Pregunta antes de vaciar para no perder el carrito por error
  Future<void> _confirmarVaciar(BuildContext context) async {
    final confirmo = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Vaciar carrito'),
        content: const Text('¿Quitar todos los artículos del carrito?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Vaciar'),
          ),
        ],
      ),
    );

    if (confirmo != true || !context.mounted) return;
    context.read<CarritoProvider>().vaciar();
  }
}
