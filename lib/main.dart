import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'carrito_provider.dart';
import 'carrito_screen.dart';
import 'catalogo_screen.dart';
import 'consejos_screen.dart';
import 'core_theme.dart';
import 'detalle_producto_screen.dart';
import 'favoritos_provider.dart';
import 'favoritos_repository.dart';
import 'favoritos_screen.dart';
import 'firebase_options.dart';
import 'formulario_producto_screen.dart';
import 'login_screen.dart';
import 'splash_screen.dart';

Future<void> main() async {
  // Necesario antes de usar Firebase
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        // Los favoritos se guardan por usuario en Firestore
        ChangeNotifierProvider(
          create: (context) =>
              FavoritosProvider(repositorio: FavoritosRepository()),
        ),
        // El carrito vive en memoria mientras la app esta abierta
        ChangeNotifierProvider(create: (context) => CarritoProvider()),
      ],
      child: const ReusaApp(),
    ),
  );
}

class ReusaApp extends StatelessWidget {
  const ReusaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReUsa Tolcayuca',
      debugShowCheckedModeBanner: false,
      theme: buildReusaTheme(),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/catalogo': (context) => const CatalogoScreen(),
        '/detalle': (context) => const DetalleProductoScreen(),
        '/nuevo': (context) => const FormularioProductoScreen(),
        '/favoritos': (context) => const FavoritosScreen(),
        '/carrito': (context) => const CarritoScreen(),
        '/consejos': (context) => const ConsejosScreen(),
      },
    );
  }
}