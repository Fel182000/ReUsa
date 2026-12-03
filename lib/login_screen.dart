import 'package:flutter/material.dart';

import 'auth_repository.dart';
import 'core_theme.dart';
import 'custom_button.dart';

/// Pantalla de inicio de sesion y registro (el mismo formulario cambia de modo).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthRepository _auth = AuthRepository();
  final TextEditingController _correoCtrl = TextEditingController();
  final TextEditingController _contrasenaCtrl = TextEditingController();
  final TextEditingController _confirmarCtrl = TextEditingController();

  bool _modoRegistro = false;
  bool _mayorDeEdad = false;
  bool _ocultar = true;
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _correoCtrl.dispose();
    _contrasenaCtrl.dispose();
    _confirmarCtrl.dispose();
    super.dispose();
  }

  String? _validarCorreo(String? valor) {
    final correo = (valor ?? '').trim();
    if (correo.isEmpty) return 'Escribe tu correo';
    final valido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo);
    if (!valido) return 'Correo no válido';
    return null;
  }

  String? _validarContrasena(String? valor) {
    final contrasena = valor ?? '';
    if (contrasena.isEmpty) return 'Escribe tu contraseña';
    if (contrasena.length < 6) return 'Mínimo 6 caracteres';
    return null;
  }

  String? _validarConfirmacion(String? valor) {
    if ((valor ?? '').isEmpty) return 'Confirma tu contraseña';
    if (valor != _contrasenaCtrl.text) return 'Las contraseñas no coinciden';
    return null;
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;

    // En el registro es obligatorio confirmar la mayoria de edad
    if (_modoRegistro && !_mayorDeEdad) {
      setState(() => _error = 'Debes confirmar que eres mayor de edad');
      return;
    }

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      if (_modoRegistro) {
        await _auth.registrar(
          correo: _correoCtrl.text,
          contrasena: _contrasenaCtrl.text,
        );
      } else {
        await _auth.iniciarSesion(
          correo: _correoCtrl.text,
          contrasena: _contrasenaCtrl.text,
        );
      }
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/catalogo');
    } on AuthError catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.mensaje;
        _cargando = false;
      });
    }
  }

  void _cambiarModo() {
    setState(() {
      _modoRegistro = !_modoRegistro;
      _error = null;
      _mayorDeEdad = false;
      _confirmarCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.recycling,
                      size: 72,
                      color: AppColors.primario,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _modoRegistro ? 'Crear cuenta' : 'Iniciar sesión',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextFormField(
                      controller: _correoCtrl,
                      keyboardType: TextInputType.emailAddress,
                      enabled: !_cargando,
                      decoration: const InputDecoration(
                        labelText: 'Correo',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: _validarCorreo,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _contrasenaCtrl,
                      obscureText: _ocultar,
                      enabled: !_cargando,
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _ocultar ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: () => setState(() => _ocultar = !_ocultar),
                        ),
                      ),
                      validator: _validarContrasena,
                    ),
                    if (_modoRegistro) ...[
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _confirmarCtrl,
                        obscureText: _ocultar,
                        enabled: !_cargando,
                        decoration: const InputDecoration(
                          labelText: 'Confirmar contraseña',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        validator: _validarConfirmacion,
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: AppColors.primario,
                        value: _mayorDeEdad,
                        onChanged: _cargando
                            ? null
                            : (valor) => setState(() {
                                _mayorDeEdad = valor ?? false;
                                _error = null;
                              }),
                        title: const Text('Confirmo que soy mayor de edad'),
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    if (_cargando)
                      const Center(child: CircularProgressIndicator())
                    else
                      CustomButton(
                        texto: _modoRegistro ? 'Registrarme' : 'Entrar',
                        icono: _modoRegistro
                            ? Icons.person_add_alt
                            : Icons.login,
                        onPressed: _enviar,
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: _cargando ? null : _cambiarModo,
                      child: Text(
                        _modoRegistro
                            ? '¿Ya tienes cuenta? Inicia sesión'
                            : '¿No tienes cuenta? Regístrate',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}