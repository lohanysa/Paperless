import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Entities/Capitulo.dart';

/// Acceso al CONTENIDO legible de un libro (no a sus metadatos).
abstract class ContenidoRepository {
  /// Ruta de un archivo local que los visores pueden abrir directamente.
  /// Si el libro está en una carpeta del selector del sistema, se copia a
  /// una caché pequeña (se reutiliza mientras el archivo no cambie).
  Future<String> archivoParaLeer(Book libro);

  /// Capítulos de un EPUB (texto e imágenes), en orden de lectura.
  Future<List<Capitulo>> capitulosEpub(Book libro);
}
