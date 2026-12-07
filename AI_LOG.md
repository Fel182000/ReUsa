Uso de IA.

- Corrección y guianza de definición de problema: Al haber decidido el problema
que se iba a tratar en el proyecto y los atributos que se iban a manejar,
se les dió a ChatGPT para que checara que no hubieran incongruencias con el
proyecto que se quería realizar. Lo que resultó fue un texto parecido al
documento de definición que se entregó, ya que todavía se revisó y realizaron
correcciones para que fuera más apto al problema.

- Repartición de trabajo: Se hizo uso de ChatGPT para dividir el trabajo de cada
integrante del equipo, ya que cada miembro tenía que aportar en el código con
un commit en el repositorio de github. Lo que resultó fueron las siguientes
tareas para cada integrante:

    Integrante 1 - Splash y catálogo funcional

    Responsable de la pantalla principal y navegación.
    - Crear Splash Screen.
    - Crear pantalla principal con catálogo de productos.
    - Mostrar productos con datos locales (lista fija).
    - Implementar búsqueda por nombre.
    - Implementar filtro por categoría.
    - Configurar navegación entre pantallas.
    - Crear el tema global de la aplicación.
    Entregable: Splash + catálogo funcional.

    Integrante 2 – Publicaciones y detalles
    Programación

    Responsable de la información de los productos.
    - Crear modelo Producto.
    - Crear ProductoRepository con datos locales.
    - Crear pantalla de detalles del producto.
    - Recibir el producto mediante argumentos de navegación.
    - Crear formulario para registrar productos.
    - Agregar validaciones básicas.
    Entregable: Detalles y formulario funcionales.

    Integrante 3 – Favoritos y sección ambiental
    Programación

    Responsable del estado compartido y contenido ambiental.
    - Crear FavoritosProvider.
    - Implementar agregar y quitar favoritos.
    - Crear pantalla de favoritos.
    - Crear sección de consejos de reutilización y reciclaje.
    - Crear un componente reutilizable para botones.
    - Preparar encuesta para validación con usuarios.
    Entregable: Favoritos y consejos funcionales.


    Integrante 3: Creacion de carrito, guardar favoritos,
    compartir articulo

    - Favoritos por usuario en Firestore: FavoritosRepository, cambios en
      FavoritosProvider (guarda y quita en usuarios/{uid}/favoritos, deshace el
      cambio si falla) y reglas de seguridad nuevas en firestore.rules.
    - Carrito de compras: ItemCarrito, CarritoProvider, CarritoBadge y
      CarritoScreen, con el botón para agregar o quitar en el detalle.
    - Compartir artículo con el paquete share_plus.
    - Filtros por precio y estado en el catálogo (filtros_catalogo.dart).
    - Pruebas automáticas actualizadas en test/widget_test.dart.

    Verificación (completar): ejecutar flutter pub get y flutter test, y probar
    en el emulador o navegador cada función. Lo generado por la IA se revisa y se
    corrige antes de subirlo al repositorio.
