# ReUsa Tolcayuca

Proyecto de Venta-Compra de artículos de segunda mano que llamamos "ReUsa", en el
que un usuario puede checar el catálogo de los artículos que la gente ha
publicado, checar los detalles, y si el artículo es de su agrado puede seleccionar
como favorito, agregarlo al carrito o compartirlo.

Integrantes del proyecto:
- Bautista Navarrete Rodrigo Rafael
- Cruz Robles Joaquín Ángel
- Ramos Gómez Felipe

## Problema que atiende

Mucha gente tira ropa, muebles y objetos del hogar que todavía sirven porque no
conoce una forma local de ofrecerlos, mientras que otras personas buscan esos
mismos productos a precios accesibles. ReUsa busca que los habitantes de
Tolcayuca compren y vendan artículos de segunda mano y que consulten consejos
para reutilizar y reciclar, fomentando el consumo responsable.

Usuarios: personas mayores de edad que quieren comprar o vender artículos de
segunda mano, o que buscan ideas para reutilizar y reciclar.

## Funcionalidades

Terminadas:

- **Cuentas:** registro, inicio y cierre de sesión con Firebase Authentication.
  En el registro hay que confirmar que se es mayor de edad.
- **Catálogo:** artículos guardados en Firestore, con búsqueda por nombre y
  filtros por categoría, precio y estado. Muestra indicador de carga, mensaje de
  error con botón "Reintentar" y mensaje cuando no hay resultados.
- **Publicar, editar y eliminar** artículos (CRUD completo). Solo el dueño de un
  artículo puede editarlo o eliminarlo. Las fotos se suben a Cloudinary.
- **Detalle del artículo:** recibe el producto como argumento de la ruta, muestra
  sus datos y el contacto del vendedor.
- **Favoritos por usuario:** se guardan en Firestore, así que siguen ahí al
  cerrar la app o iniciar sesión en otro dispositivo.
- **Carrito:** junta los artículos de interés y muestra el total y el contacto de
  cada vendedor. Cada artículo es único, por lo que solo puede estar una vez.
- **Compartir artículo:** envía por WhatsApp, mensajes u otra app el nombre, el
  precio, la zona y el contacto del artículo.
- **Consejos de reutilización y reciclaje.**

Pendiente:

- **APK de la versión final:** falta agregar el permiso `INTERNET` al
  `AndroidManifest.xml` principal (hoy solo está en el de debug), generar el APK
  con `flutter build apk --release` e instalarlo en un teléfono Android.

No incluye pago en línea: el pago y la entrega se acuerdan directamente con cada
vendedor.

## Tecnologías

- Flutter / Dart (Material 3)
- Firebase Authentication y Cloud Firestore
- Cloudinary para las fotos (se usa en lugar de Firebase Storage, que exige el
  plan de pago Blaze)
- Paquetes: `provider` (estado compartido), `image_picker`, `http`, `share_plus`

## Datos y arquitectura

Colecciones de Firestore:

| Colección | Contenido |
|---|---|
| `productos/{id}` | `ownerId`, `nombre`, `precio`, `categoria`, `estado`, `descripcion`, `zona`, `contacto`, `rutaImagen` |
| `usuarios/{uid}/favoritos/{productoId}` | `productoId`, `fecha` (un documento por favorito de cada usuario) |

Las reglas de seguridad están en `firestore.rules`: cualquier usuario con sesión
ve los productos, solo el dueño los edita o elimina, y cada usuario lee y modifica
únicamente sus propios favoritos.

Organización del código (`lib/`):

| Archivos | Responsabilidad |
|---|---|
| `main.dart` | Arranque, inicio de Firebase, proveedores de estado y rutas |
| `splash_screen.dart`, `login_screen.dart`, `auth_repository.dart` | Inicio de la app y autenticación |
| `catalogo_screen.dart`, `filtros_catalogo.dart` | Catálogo, búsqueda y filtros |
| `producto_model.dart`, `producto_repository.dart` | Modelo `Producto` y acceso a Firestore |
| `producto_card.dart`, `articulo_image.dart` | Tarjeta de producto y foto con respaldo |
| `detalle_producto_screen.dart`, `compartir_articulo.dart` | Detalle y compartir |
| `formulario_producto_screen.dart`, `imagen_service.dart` | Crear/editar productos y subir fotos |
| `favoritos_provider.dart`, `favoritos_repository.dart`, `favoritos_screen.dart` | Favoritos |
| `carrito_provider.dart`, `item_carrito.dart`, `carrito_screen.dart`, `carrito_badge.dart` | Carrito |
| `consejos_screen.dart` | Consejos de reciclaje |
| `custom_button.dart`, `core_theme.dart` | Botón reutilizable y tema global |

Las pantallas no hablan directo con Firebase: usan repositorios
(`ProductoRepository`, `FavoritosRepository`, `AuthRepository`) y proveedores
(`FavoritosProvider`, `CarritoProvider`) con `provider`.

## Instalación y uso

Requisitos: Flutter con un SDK compatible con el `pubspec.yaml` (Dart ^3.13.2), y
para compilar en Android, Java 17 (lo pide `share_plus`).

```bash
git clone https://github.com/Fel182000/ReUsa.git
cd ReUsa
flutter pub get
flutter run -d chrome      # o el dispositivo Android que tengas conectado
```

Firebase ya viene configurado en `lib/firebase_options.dart`. Para que los
favoritos funcionen hay que publicar las reglas de `firestore.rules` en la
consola de Firebase (Firestore Database → Reglas → Publicar). Para probar, crea
una cuenta desde la pantalla de registro con un correo de prueba.

Pruebas automáticas:

```bash
flutter test
```

## Limitaciones conocidas

- El carrito vive en memoria: se vacía al cerrar la app.
- Si el dueño elimina un artículo que alguien tenía en favoritos, el contador de
  favoritos puede incluirlo hasta que el usuario lo quite.
- El contacto del vendedor lo ven todos los usuarios con sesión iniciada.
