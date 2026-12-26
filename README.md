# Conejo Lector

App Flutter para organizar y leer libros **PDF** y **EPUB** en Android. Busca los libros en las carpetas que elijas, guarda sus datos en el teléfono y recuerda por dónde vas en cada uno.

## Funciones

### Biblioteca
- Eliges carpetas, o archivos sueltos, con el selector de Android.
- El escaneo muestra los libros a medida que aparecen y omite los que no han cambiado.
- Al volver a escanear se conservan el progreso, el estado de lectura, la colección y los favoritos.
- Los libros cuyo archivo ya no existe se quitan de la biblioteca.

### Menú lateral
Se abre con el botón ☰ o deslizando desde el borde izquierdo de la pantalla principal.

| Opción | Qué muestra |
|---|---|
| Continuar leyendo | Libros empezados, el más reciente primero |
| Finalizados | Libros terminados, el más reciente primero |
| Autores | Lista de autores y los libros de cada uno |
| Colecciones | Lista de colecciones y los libros de cada una |
| Favoritos | Libros marcados con el corazón en sus detalles |
| Formato | Libros separados por PDF y EPUB |
| *(línea divisoria)* | |
| Ajustes | Acceso a las carpetas de la biblioteca |

### Lectura
- **EPUB:** se pagina según la pantalla y el tamaño de letra, y conserva la posición al cambiarlos.
- **PDF:** se muestra página a página.
- En ambos se guarda la posición y el estado: sin leer, leyendo o completado.

## Arquitectura

```
lib/
├── main.dart    Arranque: crea las implementaciones y las inyecta
├── Domain/      Entidades y contratos, sin Flutter ni Isar
├── Data/        Isar (isar_community), extractores PDF/EPUB, portadas y canal con Android
├── Bloc/        Estado: BooksBloc, CarpetasCubit, ProgresoLecturaCubit
└── Feature/     Pantallas: inicio, menú, secciones, detalle, carpetas,
                 ajustes y lectores
```

La interfaz y los BLoC solo conocen los contratos de `Domain`. Las portadas se guardan como archivos y en la base de datos solo va su ruta, para no cargar las imágenes en RAM.

Archivos principales del menú:
- [SeccionBiblioteca.dart](lib/Domain/Entities/SeccionBiblioteca.dart): opciones del menú y cómo filtran, ordenan y agrupan.
- [MenuLateral.dart](lib/Feature/Menu/MenuLateral.dart): el menú.
- [SeccionPage.dart](lib/Feature/Biblioteca/SeccionPage.dart): la pantalla de cada sección.
- [AjustesPage.dart](lib/Feature/Ajustes/AjustesPage.dart): los ajustes.

## Desarrollo

Instalar dependencias y ejecutar (usa la versión `completo`):

```sh
flutter pub get
flutter run
```

### Versiones de Android

| Versión | Uso | Acceso a archivos |
|---|---|---|
| `completo` | Distribución fuera de Google Play | Puede pedir "Acceso a todos los archivos" para leer Descargas, WhatsApp y Telegram |
| `play` | Google Play | Solo las carpetas y archivos que elija el usuario |

```sh
flutter build apk --flavor completo
flutter build appbundle --flavor play
```

### Cambios en la base de datos
Después de modificar una clase de `lib/Data/Models`, regenera el código de Isar y formatéalo:

```sh
dart run build_runner build --force-jit
dart format lib/Data/Models
```

`--force-jit` es necesario: sin esa opción, el generador falla al compilarse.

Se usa `isar_community` en lugar de `isar`, que no es compatible con las páginas de memoria de 16 KB que exige Google Play. El formato de la base de datos es compatible con el anterior.

### Análisis y pruebas

```sh
flutter analyze
flutter test test/books_bloc_test.dart test/epub_capitulos_test.dart test/paginador_epub_test.dart test/menu_test.dart
```

`flutter test` sin argumentos falla porque `test/widget_test.dart` está completamente comentado.

## Limitaciones y pendientes
- [ ] Crear colecciones y asignarles libros: hoy todos se guardan en "libros".
- [ ] Un EPUB terminado puede mostrar 99 % o menos, porque sus páginas se cuentan desde 0.
- [ ] Reemplazar o eliminar `test/widget_test.dart`.
- [ ] Soporte MOBI (`Mobi.dart` está vacío).
- [ ] El modelo `Usuario` existe pero no se usa.
- [ ] Antes de publicar: cambiar el identificador `com.example.paperless3`, el nombre visible "paperless3" y la firma de depuración de la versión release.

La selección de carpetas solo funciona en Android.

## Notas iniciales del proyecto

### Principal construir la base de datos 
debe ser una base de datos pequeña creo que solo necesitare una tabla para que almacene capos principales y la ubicacion del archvo dentro del celular para poder abrirlo . y evitar que se carge todo en la ram.

![alt text](image-2.png)

### visual los wigeth 
debo apender como los wigeth obtinen los datos del usuario y como puedo llamarlo a una clase donde se procesaran los datos y debolverlo al wigwth. debo ver tutoriales. 

### nombre de la app
Conejo lector : hase referancia a un conejo de un cuento de fantasia (como alicia en el pais de las maravillas)
salto de letra : hace referencias al salto de un conejo y la accion de pasar paginas
Madriguera: lugar seguro para leer

por ahora va ganando Conejo lector 