// lib/bloc/books/books_event.dart

/// Eventos que la UI puede despachar al BooksBloc.
abstract class BooksEvent {}

/// Solicita cargar los metadatos de UN libro por su ruta.
/// El BLoC verificará el cache antes de llamar al repositorio.
class LoadBookMetadata extends BooksEvent {
  final String filePath;
  LoadBookMetadata(this.filePath);
}

/// Solicita cargar TODOS los archivos de un directorio.
/// Usado al abrir la pantalla de inicio para poblar la lista.
class LoadAllBooks extends BooksEvent {
  final List<String> filePaths;
  LoadAllBooks(this.filePaths);
}

/// Actualiza la página actual del libro (progreso de lectura).
/// Solo actualiza en memoria — no hace extracción.
class UpdateReadingProgress extends BooksEvent {
  final String filePath;
  final int currentPage;
  UpdateReadingProgress(this.filePath, this.currentPage);
}

/// Limpia el cache completo. Útil para liberar memoria si la app
/// lleva mucho tiempo abierta (puedes llamarlo en AppLifecycleState.paused).
class ClearBooksCache extends BooksEvent {}