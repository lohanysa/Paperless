// lib/core/metadata/metadata_extractor.dart
import '../../models/booksModels/books.dart';

/// Contrato que deben implementar todos los extractores de metadatos.
/// Al programar contra esta interfaz, el repositorio no necesita saber
/// si está leyendo un PDF o un EPUB — simplemente llama a extract().
abstract class MetadataExtractor {
  /// Recibe la ruta al archivo y devuelve el modelo Book con metadatos.
  /// Lanza [MetadataExtractionException] si el archivo está corrupto.
  Future<Book> extract(String filePath);

  /// Indica si este extractor puede manejar la extensión dada.
  /// Ejemplo: PdfMetadataExtractor.supports('pdf') → true
  bool supports(String extension);
}

/// Excepción tipada para errores de extracción.
/// El BLoC la captura para emitir un estado de error diferenciado.
class MetadataExtractionException implements Exception {
  final String message;
  final String filePath;
  const MetadataExtractionException(this.message, this.filePath);

  @override
  String toString() => 'MetadataExtractionException: $message ($filePath)';
}