import 'package:flutter/material.dart';

import 'auth_repository.dart';
import 'core_theme.dart';
import 'producto_model.dart';
import 'producto_repository.dart';

class FormularioProductoScreen extends StatefulWidget {
  const FormularioProductoScreen({super.key});

  @override
  State<FormularioProductoScreen> createState() =>
      _FormularioProductoScreenState();
}

class _FormularioProductoScreenState extends State<FormularioProductoScreen> {
  final ProductoRepository _repo = ProductoRepository();
  final TextEditingController _nombreCtrl = TextEditingController();
  final TextEditingController _precioCtrl = TextEditingController();
  final TextEditingController _descripcionCtrl = TextEditingController();
  final TextEditingController _zonaCtrl = TextEditingController();
  final TextEditingController _contactoCtrl = TextEditingController();

  String? _categoria;
  String? _estado;
  String? error;
  bool _guardando = false; // true mientras se sube a Firestore

  // Si llega un producto por argumentos, estamos EDITANDO; si no, CREANDO
  Producto? _original;
  bool _yaLeiArgumentos = false;

  bool get _esEdicion => _original != null;

  // Se ejecuta antes del primer build: aqui si se pueden leer los argumentos
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_yaLeiArgumentos) return;
    _yaLeiArgumentos = true;

    final argumento = ModalRoute.of(context)?.settings.arguments;
    if (argumento is Producto) {
      _original = argumento;
      // Prellenar los campos con los datos actuales
      _nombreCtrl.text = argumento.nombre;
      _precioCtrl.text = argumento.precio.toStringAsFixed(2);
      _descripcionCtrl.text = argumento.descripcion;
      _zonaCtrl.text = argumento.zona;
      _contactoCtrl.text = argumento.contacto;
      _categoria = argumento.categoria;
      _estado = argumento.estado;
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _precioCtrl.dispose();
    _descripcionCtrl.dispose();
    _zonaCtrl.dispose();
    _contactoCtrl.dispose();
    super.dispose();
  }

  String? _validar() {
    final nombre = _nombreCtrl.text.trim();
    final descripcion = _descripcionCtrl.text.trim();
    final zona = _zonaCtrl.text.trim();
    final contacto = _contactoCtrl.text.trim();

    if (nombre.isEmpty || descripcion.isEmpty || zona.isEmpty) {
      return 'Escribe nombre, descripción y zona';
    }

    final precio = double.tryParse(_precioCtrl.text.trim());
    if (precio == null) {
      return 'El precio debe ser un número';
    }
    if (precio <= 0) {
      return 'El precio debe ser mayor que 0';
    }

    if (_categoria == null) {
      return 'Elige una categoría';
    }
    if (_estado == null) {
      return 'Elige el estado del artículo';
    }

    final esTelefono = RegExp(r'^\d{10}$').hasMatch(contacto);
    final esCorreo = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(contacto);
    if (!esTelefono && !esCorreo) {
      return 'Usa un teléfono de 10 dígitos o un correo válido';
    }

    return null;
  }

  Future<void> _guardar() async {
    final mensaje = _validar();
    if (mensaje != null) {
      setState(() => error = mensaje);
      return;
    }

    final producto = Producto(
      // Editando: se conserva el id. Creando: vacio y Firestore pone uno
      id: _original?.id ?? '',
      // Editando: se conserva el dueño. Creando: el usuario con sesion
      ownerId: _original?.ownerId ?? AuthRepository().usuarioActual?.uid ?? '',
      nombre: _nombreCtrl.text.trim(),
      precio: double.parse(_precioCtrl.text.trim()),
      categoria: _categoria!,
      estado: _estado!,
      descripcion: _descripcionCtrl.text.trim(),
      zona: _zonaCtrl.text.trim(),
      contacto: _contactoCtrl.text.trim(),
      rutaImagen: _original?.rutaImagen ?? '',
    );

    setState(() {
      _guardando = true;
      error = null;
    });

    try {
      if (_esEdicion) {
        await _repo.actualizar(producto);
      } else {
        await _repo.crear(producto);
      }
    } catch (e) {
      // Sin internet o sin permiso: se avisa y se queda en el formulario
      if (!mounted) return;
      setState(() {
        _guardando = false;
        error = 'No se pudo guardar. Revisa tu conexión e intenta de nuevo.';
      });
      return;
    }

    if (!mounted) return;
    final texto = _esEdicion ? 'actualizado' : 'registrado';
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('${producto.nombre} $texto')));
    // Se regresa "true" para avisar que si se guardo algo
    Navigator.pop(context, true);
  }

  Widget _chipOpcion(
    String texto,
    String? elegida,
    void Function(String) alElegir,
  ) {
    final seleccionado = elegida == texto;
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
      onSelected: (_) => setState(() {
        alElegir(texto);
        error = null;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriasReales = categorias.where((c) => c != 'Todas').toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar artículo' : 'Registrar artículo'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _precioCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Precio',
                  prefixText: '\$ ',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Categoría',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textoPrincipal,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: categoriasReales
                    .map(
                      (c) => _chipOpcion(c, _categoria, (v) => _categoria = v),
                    )
                    .toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Estado',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textoPrincipal,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: estados
                    .map((e) => _chipOpcion(e, _estado, (v) => _estado = v))
                    .toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _descripcionCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _zonaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Zona de Tolcayuca',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _contactoCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Contacto (teléfono o correo)',
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton.icon(
                // Se desactiva mientras guarda para no subirlo dos veces
                onPressed: _guardando ? null : _guardar,
                icon: _guardando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  _guardando
                      ? 'Guardando...'
                      : (_esEdicion ? 'Guardar cambios' : 'Guardar artículo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
