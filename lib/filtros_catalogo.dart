import 'package:flutter/material.dart';

import 'core_theme.dart';
import 'custom_button.dart';
import 'producto_model.dart';

/// Filtros extra del catalogo: rango de precio y estado del articulo.
/// Un valor null significa "sin limite" (no filtra por ese dato).
class FiltrosCatalogo {
  final double? precioMin;
  final double? precioMax;
  final String? estado;

  const FiltrosCatalogo({this.precioMin, this.precioMax, this.estado});

  /// true si hay al menos un filtro puesto.
  bool get activo => precioMin != null || precioMax != null || estado != null;

  /// true si el producto cumple todos los filtros.
  bool aplica(Producto producto) {
    final min = precioMin;
    final max = precioMax;
    if (min != null && producto.precio < min) return false;
    if (max != null && producto.precio > max) return false;
    if (estado != null && producto.estado != estado) return false;
    return true;
  }
}

/// Precio maximo que muestra el control deslizante: el articulo mas caro,
/// redondeado hacia arriba a multiplos de 50 (minimo 100).
double calcularPrecioTope(List<Producto> productos) {
  if (productos.isEmpty) return 500;
  final mayor = productos.map((p) => p.precio).reduce((a, b) => a > b ? a : b);
  final redondeado = (mayor / 50).ceil() * 50.0;
  return redondeado < 100 ? 100 : redondeado;
}

/// Abre la hoja de filtros. Regresa los filtros elegidos, o null si el
/// usuario la cerro sin aplicar nada.
Future<FiltrosCatalogo?> mostrarFiltrosCatalogo(
  BuildContext context, {
  required FiltrosCatalogo filtros,
  required double precioTope,
}) {
  return showModalBottomSheet<FiltrosCatalogo>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) =>
        _HojaFiltros(filtros: filtros, precioTope: precioTope),
  );
}

class _HojaFiltros extends StatefulWidget {
  final FiltrosCatalogo filtros;
  final double precioTope;

  const _HojaFiltros({required this.filtros, required this.precioTope});

  @override
  State<_HojaFiltros> createState() => _HojaFiltrosState();
}

class _HojaFiltrosState extends State<_HojaFiltros> {
  late RangeValues _rango;
  String? _estado;

  @override
  void initState() {
    super.initState();
    final tope = widget.precioTope;
    final minimo = (widget.filtros.precioMin ?? 0).clamp(0, tope).toDouble();
    final maximo = (widget.filtros.precioMax ?? tope).clamp(0, tope).toDouble();
    _rango = RangeValues(minimo, maximo < minimo ? minimo : maximo);
    _estado = widget.filtros.estado;
  }

  Widget _chip(String texto, bool seleccionado, VoidCallback alElegir) {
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
      onSelected: (_) => alElegir(),
    );
  }

  void _aplicar() {
    final tope = widget.precioTope;
    Navigator.pop(
      context,
      FiltrosCatalogo(
        // Si el control esta en el extremo, se considera "sin limite"
        precioMin: _rango.start <= 0 ? null : _rango.start,
        precioMax: _rango.end >= tope ? null : _rango.end,
        estado: _estado,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tope = widget.precioTope;
    final desde = '\$${_rango.start.round()}';
    final hasta = '\$${_rango.end.round()}';
    final sufijo = _rango.end >= tope ? ' o más' : '';

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filtrar artículos',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Precio', style: TextStyle(fontWeight: FontWeight.w600)),
            RangeSlider(
              values: _rango,
              min: 0,
              max: tope,
              divisions: (tope / 10).round(),
              labels: RangeLabels(desde, hasta),
              onChanged: (valores) => setState(() => _rango = valores),
            ),
            Text('De $desde a $hasta$sufijo'),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Estado del artículo',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                _chip('Todos', _estado == null, () {
                  setState(() => _estado = null);
                }),
                for (final estado in estados)
                  _chip(estado, _estado == estado, () {
                    setState(() => _estado = estado);
                  }),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    secundario: true,
                    texto: 'Limpiar',
                    icono: Icons.filter_alt_off_outlined,
                    // Sin filtros: regresa un objeto vacio
                    onPressed: () =>
                        Navigator.pop(context, const FiltrosCatalogo()),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: CustomButton(
                    texto: 'Aplicar',
                    icono: Icons.check,
                    onPressed: _aplicar,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
